import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';

/// How many days back the pot looks, today included.
const tipDays = 7;

typedef Tip = ({String title, String body, bool happy});

/// What the pot says about the [meal] for this time of day. It only says things
/// that the family's own list shows.
Tip tipFor({
  required Meal meal,
  required bool isPlannedAtHome,
  required Dish? plan,
  required bool hasVote,
  required List<LoggedDish> logs,
  required DateTime today,
}) {
  final name = meal.label.toLowerCase();
  if (logs.any((item) => item.log.day == today && item.log.meal == meal)) {
    return (title: 'Luto na ang $name!', body: 'Kain na kayo.', happy: true);
  }
  if (plan != null) {
    return (
      title: 'May ulam na para sa $name',
      body: 'Pindutin ang "Luto na" kapag tapos nang lutuin.',
      happy: false,
    );
  }
  if (hasVote) {
    return (
      title: 'Bumoboto pa ang pamilya',
      body: 'Ilagay ang boto kapag may sagot na sila.',
      happy: false,
    );
  }
  return (
    title: 'Ano ang ulam ngayon?',
    body:
        _variety(logs, today) ??
        (isPlannedAtHome
            ? 'Kayo ba ang pipili, o ako?'
            : 'Nasa ibaba ang mga kainan ninyo.'),
    happy: false,
  );
}

/// Points out what the family has a lot of, or none of, lately.
String? _variety(List<LoggedDish> logs, DateTime today) {
  final times = <MainIngredient, int>{};
  for (final (:log, :dish) in logs) {
    if (!log.leftover && daysBetween(log.day, today) < tipDays) {
      times.update(dish.mainIngredient, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final cooked = times.values.fold(0, (sum, n) => sum + n);
  final most =
      (times.entries.where((e) => e.key != MainIngredient.iba).toList()
            ..sort((a, b) => b.value.compareTo(a.value)))
          .firstOrNull;
  if (most != null && most.value >= 3) {
    return '${most.key.label}: ${most.value} beses na nitong $tipDays araw. '
        'Iba naman?';
  }
  if (cooked >= 4 && !times.containsKey(MainIngredient.gulay)) {
    return 'Wala pang ulam na gulay nitong $tipDays araw. Gulay naman?';
  }
  return null;
}
