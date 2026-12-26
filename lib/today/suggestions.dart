import 'dart:math';

import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';

const suggestionCount = 3;

class Suggestion {
  const Suggestion(this.dish, this.daysSinceCooked);

  final Dish dish;

  /// Null when the dish was never saved as cooked.
  final int? daysSinceCooked;
}

/// Higher points mean a better choice for today.
int suggestionPoints({
  required bool favorite,
  required int? daysSinceCooked,
  required bool ingredientEatenLately,
  required bool plannedThisWeek,
}) =>
    (favorite ? 20 : 0) +
    (daysSinceCooked == null ? 15 : min<int>(daysSinceCooked, 30)) +
    (ingredientEatenLately ? 0 : 10) -
    (plannedThisWeek ? 25 : 0);

/// Days since each dish was last cooked. Leftovers do not count.
Map<int, int> daysSinceCooked(Iterable<MealLog> logs, DateTime today) {
  final result = <int, int>{};
  for (final log in logs) {
    if (log.leftover) continue;
    // A later day can be saved if the phone's date was wrong. Treat it as today.
    final days = max(0, daysBetween(log.day, today));
    result.update(log.dish, (old) => min(old, days), ifAbsent: () => days);
  }
  return result;
}

/// Picks up to three dishes for [meal] on [day].
///
/// [plans] are dishes picked but not eaten yet. The ones up to [day] count as
/// eaten, so a week does not repeat itself.
///
/// Dishes cooked in the last [daysBeforeRepeat] days are left out. When that
/// leaves too few, the limit is shortened one day at a time, but a dish cooked
/// today is never suggested. Dishes in [alreadyShown] are used only when there
/// is nothing new left to show.
List<Suggestion> suggestDishes({
  required List<Dish> dishes,
  required List<MealLog> logs,
  required Meal meal,
  required DateTime day,
  required Random random,
  List<MealPlan> plans = const [],
  DateTime? today,
  Set<int> alreadyShown = const {},
  int daysBeforeRepeat = defaultDaysBeforeRepeat,
}) {
  final eaten = [
    ...logs,
    for (final plan in plans)
      if (!plan.day.isAfter(day))
        MealLog(
          id: 0,
          dish: plan.dish,
          day: plan.day,
          meal: plan.meal,
          leftover: false,
        ),
  ];
  final lastEaten = daysSinceCooked(eaten, day);
  // The reason shown to the family is only about what was really cooked.
  final lastCooked = daysSinceCooked(logs, today ?? day);
  final plannedThisWeek = {
    for (final plan in plans)
      if (plan.day != day && daysBetween(plan.day, day).abs() < 7) plan.dish,
  };
  final candidates = [
    for (final dish in dishes)
      if (!dish.hidden && dish.meals.contains(meal)) dish,
  ];

  var limit = daysBeforeRepeat;
  List<Dish> allowed() => [
    for (final dish in candidates)
      if ((lastEaten[dish.id] ?? limit + 1) > limit) dish,
  ];
  while (limit > 0 && allowed().length < suggestionCount) {
    limit--;
  }

  final eatenLately = {
    for (final log in eaten)
      if (daysBetween(log.day, day) <= 2) log.dish,
  };
  final ingredientsLately = {
    for (final dish in dishes)
      if (eatenLately.contains(dish.id)) dish.mainIngredient,
  };

  final scores = {
    for (final dish in allowed())
      dish:
          suggestionPoints(
            favorite: dish.favorite,
            daysSinceCooked: lastEaten[dish.id],
            ingredientEatenLately: ingredientsLately.contains(
              dish.mainIngredient,
            ),
            plannedThisWeek: plannedThisWeek.contains(dish.id),
          ) +
          // A little luck, so the same three do not come up every time.
          random.nextDouble() * 10,
  };
  final best = scores.keys.toList()
    ..sort((a, b) => scores[b]!.compareTo(scores[a]!));

  final picked = <Dish>[];
  void pickFrom(Iterable<Dish> group) {
    final sameIngredient = <Dish>[];
    for (final dish in group) {
      if (picked.length == suggestionCount) return;
      final matches = picked
          .where((p) => p.mainIngredient == dish.mainIngredient)
          .length;
      // The third dish should not have the same main ingredient as both others.
      if (matches == suggestionCount - 1) {
        sameIngredient.add(dish);
      } else {
        picked.add(dish);
      }
    }
    picked.addAll(sameIngredient.take(suggestionCount - picked.length));
  }

  pickFrom(best.where((dish) => !alreadyShown.contains(dish.id)));
  pickFrom(best.where((dish) => alreadyShown.contains(dish.id)));
  return [for (final dish in picked) Suggestion(dish, lastCooked[dish.id])];
}
