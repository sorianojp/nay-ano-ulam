import 'dart:math';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../today/suggestions.dart';

/// Days shown in the week plan, starting today.
const daysInPlan = 7;

typedef MealSlot = ({DateTime day, Meal meal});

DateTime lastPlanDay(DateTime today) =>
    today.add(const Duration(days: daysInPlan - 1));

List<DateTime> planDays(DateTime today) => [
  for (var i = 0; i < daysInPlan; i++) today.add(Duration(days: i)),
];

/// Meals in the coming week with nothing picked or cooked. Meals that are
/// already over today are left out.
List<MealSlot> emptySlots({
  required Set<Meal> meals,
  required DateTime today,
  required Meal currentMeal,
  required List<MealPlan> plans,
  required List<MealLog> logs,
}) {
  final taken = {
    for (final plan in plans) (day: plan.day, meal: plan.meal),
    for (final log in logs) (day: log.day, meal: log.meal),
  };
  return [
    for (final day in planDays(today))
      for (final meal in Meal.values)
        if (meals.contains(meal) &&
            !(day == today && meal.index < currentMeal.index) &&
            !taken.contains((day: day, meal: meal)))
          (day: day, meal: meal),
  ];
}

/// Picks a dish for each slot. A slot stays empty when no dish fits.
List<MealPlan> fillSlots(
  List<MealSlot> slots, {
  required List<Dish> dishes,
  required List<MealLog> logs,
  required List<MealPlan> plans,
  required Random random,
  int daysBeforeRepeat = defaultDaysBeforeRepeat,
}) {
  final added = <MealPlan>[];
  for (final (:day, :meal) in slots) {
    final best = suggestDishes(
      dishes: dishes,
      logs: logs,
      plans: [...plans, ...added],
      meal: meal,
      day: day,
      random: random,
      daysBeforeRepeat: daysBeforeRepeat,
    ).firstOrNull;
    if (best != null) {
      added.add(MealPlan(day: day, meal: meal, dish: best.dish.id));
    }
  }
  return added;
}
