import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';
import '../today/tip.dart';
import '../words.dart';

/// A dish not cooked for more than this many days is listed as "not lately".
const notLatelyDays = 14;

bool _isIn(DateTime month, DateTime day) =>
    day.year == month.year && day.month == month.month;

typedef DishCount = ({Dish dish, int times});
typedef IngredientCount = ({MainIngredient ingredient, int times});
typedef DishAge = ({Dish dish, int days});

class CookingReport {
  const CookingReport({
    required this.timesCooked,
    required this.dishes,
    required this.ingredients,
  });

  final int timesCooked;

  /// Most cooked first.
  final List<DishCount> dishes;
  final List<IngredientCount> ingredients;
}

/// Counts what was cooked in [month]. Leftovers are left out completely.
CookingReport buildReport(List<LoggedDish> logs, {required DateTime month}) {
  final cooked = [
    for (final item in logs)
      if (!item.log.leftover && _isIn(month, item.log.day)) item,
  ];

  final dishes = <int, DishCount>{};
  final ingredients = <MainIngredient, int>{};
  for (final (log: _, :dish) in cooked) {
    dishes[dish.id] = (dish: dish, times: (dishes[dish.id]?.times ?? 0) + 1);
    ingredients.update(dish.mainIngredient, (n) => n + 1, ifAbsent: () => 1);
  }

  return CookingReport(
    timesCooked: cooked.length,
    dishes: dishes.values.toList()
      ..sort((a, b) {
        final byTimes = b.times.compareTo(a.times);
        return byTimes != 0
            ? byTimes
            : a.dish.nameKey.compareTo(b.dish.nameKey);
      }),
    ingredients:
        [
          for (final MapEntry(:key, :value) in ingredients.entries)
            (ingredient: key, times: value),
        ]..sort((a, b) {
          final byTimes = b.times.compareTo(a.times);
          return byTimes != 0
              ? byTimes
              : a.ingredient.index.compareTo(b.ingredient.index);
        }),
  );
}

/// What the pot says about a month.
Tip monthTip(CookingReport report) {
  final most = report.dishes.firstOrNull?.times ?? 0;
  final top = [
    for (final item in report.dishes)
      if (item.times == most) item.dish.name,
  ];
  return (
    title: report.timesCooked == 1
        ? tr('Isang beses kayong nagluto!', 'You cooked once!')
        : tr(
            '${report.timesCooked} beses kayong nagluto!',
            'You cooked ${report.timesCooked} times!',
          ),
    body: most > 1 && top.length <= 2
        ? tr(
            'Pinakamadalas: ${top.join(' at ')}, '
                '${top.length > 1 ? 'tig-' : ''}$most beses.',
            'Most often: ${top.join(' and ')}, $most times'
                '${top.length > 1 ? ' each' : ''}.',
          )
        : report.timesCooked > 2
        ? tr('Iba-iba ang ulam ninyo.', 'You cooked many different dishes.')
        : tr(
            'Nasa kalendaryo ang mga niluto ninyo.',
            'What you cooked is on the calendar.',
          ),
    happy: true,
  );
}

/// How many months before [today] the family first cooked something.
int monthsOfCooking(List<LoggedDish> logs, DateTime today) {
  var months = 0;
  for (final (:log, dish: _) in logs) {
    if (log.leftover) continue;
    final ago =
        (today.year * 12 + today.month) - (log.day.year * 12 + log.day.month);
    if (ago > months) months = ago;
  }
  return months;
}

/// The dishes cooked on each day of [month], the biggest meal first. Leftovers
/// are left out.
Map<DateTime, List<Dish>> dishesByDay(List<LoggedDish> logs, DateTime month) {
  final days = <DateTime, List<Dish>>{};
  for (final meal in biggestMealFirst) {
    for (final (:log, :dish) in logs) {
      if (log.meal == meal && !log.leftover && _isIn(month, log.day)) {
        days.putIfAbsent(log.day, () => []).add(dish);
      }
    }
  }
  return days;
}

/// Dishes the family cooked before but not in the last [notLatelyDays] days,
/// longest ago first. Hidden dishes are left out.
List<DishAge> dishesNotCookedLately(List<LoggedDish> logs, DateTime today) {
  final latest = <int, DishAge>{};
  for (final (:log, :dish) in logs) {
    if (log.leftover || dish.hidden) continue;
    final days = daysBetween(log.day, today);
    final known = latest[dish.id];
    if (known == null || days < known.days) {
      latest[dish.id] = (dish: dish, days: days);
    }
  }
  return [
    for (final item in latest.values)
      if (item.days > notLatelyDays) item,
  ]..sort((a, b) {
    final byDays = b.days.compareTo(a.days);
    return byDays != 0 ? byDays : a.dish.nameKey.compareTo(b.dish.nameKey);
  });
}
