import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';
import '../words.dart';

/// How many days back the pot looks, today included.
const tipDays = 7;

typedef Tip = ({String title, String body, bool happy});

/// What the pot says about the [meal] for this time of day. It only says things
/// that the family's own list shows.
Tip tipFor({
  required Meal meal,
  required Dish? plan,
  required bool hasVote,
  required List<LoggedDish> logs,
  required DateTime today,
}) {
  final name = meal.label.toLowerCase();
  if (logs.any((item) => item.log.day == today && item.log.meal == meal)) {
    return (
      title: tr('Luto na ang $name!', '${meal.label} is cooked!'),
      body: tr('Kain na kayo.', 'Time to eat.'),
      happy: true,
    );
  }
  if (plan != null) {
    return (
      title: tr('May ulam na para sa $name', '${meal.label} is planned'),
      body: tr(
        'Pindutin ang "Luto na" kapag tapos nang lutuin.',
        'Tap "Cooked" when it is done.',
      ),
      happy: false,
    );
  }
  if (hasVote) {
    return (
      title: tr('Bumoboto pa ang pamilya', 'The family is still voting'),
      body: tr(
        'Ilagay ang boto kapag may sagot na sila.',
        'Enter the votes when they answer.',
      ),
      happy: false,
    );
  }
  return (
    title: tr('Ano ang ulam ngayon?', 'What is the ulam today?'),
    body:
        _variety(logs, today) ??
        tr('Kayo ba ang pipili, o ako?', 'Will you choose, or shall I?'),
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
    return tr(
      '${most.key.label}: ${most.value} beses na nitong $tipDays araw. '
          'Iba naman?',
      '${most.key.label}: ${most.value} times in the last $tipDays days. '
          'Try something else?',
    );
  }
  if (cooked >= 4 && !times.containsKey(MainIngredient.gulay)) {
    return tr(
      'Wala pang ulam na gulay nitong $tipDays araw. Gulay naman?',
      'No vegetable dish in the last $tipDays days. How about one?',
    );
  }
  return null;
}
