import '../data/database.dart';
import '../data/day.dart';
import '../data/meal_times.dart';

/// One notification the phone shows later.
/// An [alarm] rings until someone stops it.
typedef Reminder = ({
  int id,
  DateTime time,
  String title,
  String? body,
  bool alarm,
});

/// Reminders are set this many days ahead. They stop when nobody opens the app
/// for that long, so they never nag a family that no longer uses it.
const reminderDays = 7;

/// Everything to remind the family about in the next [reminderDays] days.
/// [logs] and [plans] must cover yesterday until the day after the last one.
List<Reminder> buildReminders({
  required FamilySettings settings,
  required List<MealLog> logs,
  required List<PlannedDish> plans,
  required DateTime now,
}) {
  final FamilySettings(
    :listReminder,
    :mealTimes,
    :remindBefore,
    :mealReminders,
  ) = settings;
  final cooked = {for (final log in logs) (log.day, log.meal)};
  final planned = {
    for (final item in plans) (item.plan.day, item.plan.meal): item.dish.name,
  };

  final main = settings.mainMeals;
  final reminders = <Reminder>[];
  void add(
    int id,
    DateTime day,
    int minutes,
    (String, String?) text, {
    bool alarm = false,
  }) {
    final time = DateTime(day.year, day.month, day.day, 0, minutes);
    if (!time.isAfter(now)) return;
    reminders.add((
      id: id,
      time: time,
      title: text.$1,
      body: text.$2,
      alarm: alarm,
    ));
  }

  for (var i = 0; i < reminderDays; i++) {
    final day = dayOf(now).add(Duration(days: i));
    if (remindBefore != null) {
      for (final meal in settings.meals.intersection(mealReminders)) {
        if (cooked.contains((day, meal))) continue;
        final time = mealTimes[meal]!;
        final dish = planned[(day, meal)];
        // An early meal can have its reminder the night before.
        final when = time < remindBefore ? 'bukas' : 'mamaya';
        add(
          i * 10 + meal.index,
          day,
          time - remindBefore,
          dish == null
              ? (
                  'Ano ang ulam sa ${meal.label.toLowerCase()}?',
                  'Wala pang napili para sa ${clockLabel(time)}.',
                )
              : ('${meal.label} $when: $dish', 'Kainan: ${clockLabel(time)}.'),
          alarm: true,
        );
      }
    }
    if (listReminder != null) {
      // The last meal, which may be yesterday's.
      final earlier = main.where((m) => mealTimes[m]! <= listReminder);
      final isToday = earlier.isNotEmpty;
      final meal = isToday ? earlier.last : main.last;
      final slot = (
        isToday ? day : day.subtract(const Duration(days: 1)),
        meal,
      );
      if (!cooked.contains(slot)) {
        add(i * 10 + 9, day, listReminder, (
          'Ano ang niluto ninyo${isToday ? '' : ' kahapon'}?',
          'Ilista ang ${meal.label.toLowerCase()} para kasama sa Report.',
        ));
      }
    }
  }
  return reminders..sort((a, b) => a.time.compareTo(b.time));
}
