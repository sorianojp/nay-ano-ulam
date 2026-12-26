import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/data/ingredients.dart';
import 'package:nay_ano_ulam/data/starter_dishes.dart';
import 'package:nay_ano_ulam/plan/week.dart';

final today = DateTime.utc(2026, 12, 28);
DateTime inDays(int days) => today.add(Duration(days: days));

final dishes = [
  for (final (i, d) in starterDishes.indexed)
    Dish(
      id: i + 1,
      name: d.name,
      nameKey: d.name.toLowerCase(),
      meals: d.meals,
      mainIngredient: d.mainIngredient,
      style: d.style,
      favorite: i.isEven,
      hidden: false,
      ingredients: starterIngredients[d.key]!,
    ),
];
Dish named(String name) => dishes.singleWhere((d) => d.name == name);

PlannedDish plan(String name, int days, [Meal meal = Meal.hapunan]) => (
  plan: MealPlan(day: inDays(days), meal: meal, dish: named(name).id),
  dish: named(name),
);

void main() {
  group('empty meals', () {
    List<MealSlot> slots({
      List<MealPlan> plans = const [],
      List<MealLog> logs = const [],
    }) => emptySlots(
      meals: {Meal.tanghalian, Meal.hapunan},
      today: today,
      currentMeal: Meal.merienda,
      plans: plans,
      logs: logs,
    );

    test('skip meals that are over, planned or cooked', () {
      // 7 days of 2 meals, without today's tanghalian.
      expect(slots(), hasLength(13));
      expect(slots().first, (day: today, meal: Meal.hapunan));
      expect(slots().last, (day: inDays(6), meal: Meal.hapunan));
      final left = slots(
        plans: [plan('Bulalo', 1).plan],
        logs: [
          MealLog(
            id: 1,
            dish: 1,
            day: today,
            meal: Meal.hapunan,
            leftover: true,
          ),
        ],
      );
      expect(left, hasLength(11));
    });

    test('are filled without repeating a dish that week', () {
      for (var seed = 0; seed < 60; seed++) {
        final before = [plan('Bulalo', 3).plan];
        final cooked = MealLog(
          id: 1,
          dish: named('Pinakbet').id,
          day: inDays(-1),
          meal: Meal.hapunan,
          leftover: false,
        );
        final added = fillSlots(
          slots(plans: before),
          dishes: dishes,
          logs: [cooked],
          plans: before,
          random: Random(seed),
        );
        expect(added, hasLength(12));
        final ids = [for (final p in added) p.dish];
        expect(ids.toSet(), hasLength(12), reason: 'seed $seed');
        expect(ids, isNot(contains(named('Bulalo').id)));
        // Cooked yesterday, so it may return only after 7 days.
        expect(ids, isNot(contains(cooked.dish)));
        for (final p in added) {
          expect(dishes[p.dish - 1].meals, contains(p.meal));
        }
      }
    });

    test('stay empty when no dish fits', () {
      final added = fillSlots(
        slots(),
        dishes: [named('Bulalo')],
        logs: [],
        plans: [],
        random: Random(1),
      );
      // One dish can be planned once a day at most.
      expect(added.map((p) => p.day).toSet(), hasLength(added.length));
      expect(
        fillSlots(
          slots(),
          dishes: [named('Turon')],
          logs: [],
          plans: [],
          random: Random(1),
        ),
        isEmpty,
      );
    });
  });
}
