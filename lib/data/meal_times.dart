import 'dart:math' as math;

import 'database.dart';
import 'dish_types.dart';
import '../words.dart';

/// A meal is over this many minutes after its time. Then the app is about the
/// next one.
const _mealLength = 60;

const _endOfDay = 24 * 60 - 1;

extension MealTimes on FamilySettings {
  /// Meals the family is asked to list, in order. Merienda is only one of them
  /// when the family plans nothing else.
  List<Meal> get mainMeals {
    final main = meals.difference({Meal.merienda});
    return [
      for (final meal in Meal.values)
        if ((main.isEmpty ? meals : main).contains(meal)) meal,
    ];
  }

  /// Two hours after the last meal.
  int get firstListTime =>
      math.min(mealTimes[mainMeals.last]! + 2 * 60, _endOfDay);

  /// A new time for the reminder to list, when the last meal would otherwise
  /// come after it with these [times]. The reminder stays as long after the
  /// meal as before.
  int? listTimeAfter(Map<Meal, int> times) {
    final before = mealTimes[mainMeals.last]!;
    final after = times[mainMeals.last]!;
    final time = listReminder;
    if (time == null || time < before || time > after) return null;
    return math.min(time + after - before, _endOfDay);
  }

  /// The planned meal a family is most likely thinking about at [time].
  Meal mealAt(DateTime time) {
    final now = time.hour * 60 + time.minute;
    final planned = [
      for (final meal in Meal.values)
        if (meals.contains(meal)) meal,
    ];
    for (final (i, meal) in planned.indexed.take(planned.length - 1)) {
      final next = mealTimes[planned[i + 1]]!;
      final end = mealTimes[meal]! + _mealLength;
      if (now < (end < next ? end : next)) return meal;
    }
    return planned.last;
  }

  /// A planned meal that would be in the wrong order when [meal] moves to
  /// [minutes], such as a tanghalian after hapunan.
  Meal? clashAt(Meal meal, int minutes) {
    for (final other in Meal.values) {
      if (other == meal || !meals.contains(other)) continue;
      final time = mealTimes[other]!;
      if (other.index < meal.index ? time >= minutes : time <= minutes) {
        return other;
      }
    }
    return null;
  }

  /// All times after [meal] moves to [minutes], where nothing clashes. Meals
  /// the family does not plan make room, since nobody sees their times.
  Map<Meal, int> withMealAt(Meal meal, int minutes) {
    final times = {...mealTimes, meal: minutes};
    var before = 0;
    for (final (i, item) in Meal.values.indexed) {
      if (item != meal && !meals.contains(item)) {
        final after = Meal.values
            .skip(i + 1)
            .where((later) => later == meal || meals.contains(later))
            .map((later) => times[later]!)
            .firstOrNull;
        final latest = after ?? _endOfDay;
        final time = times[item]!;
        if (time < before || time > latest) {
          times[item] = (before + latest) ~/ 2;
        }
      }
      before = times[item]!;
    }
    return times;
  }
}

/// Such as "3:00 PM". Minutes before midnight count back from the end of the
/// day.
String clockLabel(int minutes) {
  // Below 0 is the night before.
  final hour = minutes % (24 * 60) ~/ 60;
  final minute = '${minutes % 60}'.padLeft(2, '0');
  return '${hour % 12 == 0 ? 12 : hour % 12}:$minute ${hour < 12 ? 'AM' : 'PM'}';
}

/// Such as "2 oras" or "30 minuto".
String lengthLabel(int minutes) => minutes % 60 == 0
    ? tr('${minutes ~/ 60} oras', amount(minutes ~/ 60, 'hour', 'hours'))
    : tr('$minutes minuto', '$minutes minutes');
