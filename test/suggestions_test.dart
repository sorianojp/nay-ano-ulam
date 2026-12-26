import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/today/suggestions.dart';

final today = DateTime.utc(2026, 12, 26);

Dish dish(
  int id, {
  Set<Meal> meals = const {Meal.hapunan},
  MainIngredient main = MainIngredient.iba,
  bool favorite = false,
  bool hidden = false,
}) => Dish(
  id: id,
  name: 'Ulam $id',
  nameKey: 'ulam $id',
  meals: meals,
  mainIngredient: main,
  style: CookingStyle.iba,
  favorite: favorite,
  hidden: hidden,
  ingredients: const [],
);

MealLog cooked(int dish, int daysAgo, {bool leftover = false}) => MealLog(
  id: dish * 100 + daysAgo,
  dish: dish,
  day: today.subtract(Duration(days: daysAgo)),
  meal: Meal.hapunan,
  leftover: leftover,
);

MealPlan planned(int dish, int daysAhead, {Meal meal = Meal.tanghalian}) =>
    MealPlan(
      day: today.add(Duration(days: daysAhead)),
      meal: meal,
      dish: dish,
    );

/// Every dish that can come up over many tries.
Set<int> everSuggested(
  List<Dish> dishes,
  List<MealLog> logs, {
  List<MealPlan> plans = const [],
}) => {
  for (var seed = 0; seed < 300; seed++)
    for (final s in suggestDishes(
      dishes: dishes,
      logs: logs,
      meal: Meal.hapunan,
      day: today,
      random: Random(seed),
      plans: plans,
    ))
      s.dish.id,
};

void main() {
  final six = [for (var id = 1; id <= 6; id++) dish(id)];

  test('a dish cooked today stays away for the next 7 days', () {
    for (var days = 0; days <= 7; days++) {
      expect(
        everSuggested(six, [cooked(1, days)]),
        isNot(contains(1)),
        reason: '$days days ago',
      );
    }
    // On day 8 it may come back. It has fewer points than new dishes, so it is
    // compared with dishes cooked just as long ago.
    expect(
      everSuggested(six, [for (final d in six) cooked(d.id, 8)]),
      contains(1),
    );
  });

  test('uses the latest time a dish was cooked', () {
    expect(everSuggested(six, [cooked(1, 40), cooked(1, 3)]), {2, 3, 4, 5, 6});
  });

  test('leftovers do not count as cooked again', () {
    expect(daysSinceCooked([cooked(1, 2, leftover: true)], today), isEmpty);
    expect(
      daysSinceCooked([cooked(1, 9), cooked(1, 2, leftover: true)], today),
      {1: 9},
    );
  });

  test('skips hidden, wrong meal and dishes already picked today', () {
    final dishes = [
      ...six,
      dish(7, hidden: true),
      dish(8, meals: {Meal.almusal}),
    ];
    expect(everSuggested(dishes, [], plans: [planned(1, 0)]), {2, 3, 4, 5, 6});
  });

  test('shortens the limit until there are 3 choices', () {
    final dishes = [for (var id = 1; id <= 5; id++) dish(id)];
    final logs = [
      cooked(1, 0), cooked(2, 1), cooked(3, 3), cooked(4, 5), cooked(5, 6), //
    ];
    expect(everSuggested(dishes, logs), {3, 4, 5});
  });

  test('never suggests a dish cooked today, even with few dishes', () {
    expect(everSuggested([dish(1), dish(2)], [cooked(1, 0)]), {2});
    expect(everSuggested([dish(1)], [cooked(1, 0)]), isEmpty);
    expect(everSuggested([], []), isEmpty);
  });

  test('points follow the plan', () {
    int points(bool favorite, int? days, bool lately, {bool planned = false}) =>
        suggestionPoints(
          plannedThisWeek: planned,
          favorite: favorite,
          daysSinceCooked: days,
          ingredientEatenLately: lately,
        );
    expect(points(false, 12, true), 12);
    expect(points(false, 90, true), 30);
    expect(points(false, null, true), 15);
    expect(points(false, null, false), 25);
    expect(points(true, null, false), 45);
    expect(points(true, null, false, planned: true), 20);
  });

  test('prefers a main ingredient not eaten in the last 2 days', () {
    final dishes = [
      dish(1, main: MainIngredient.manok),
      for (var id = 2; id <= 4; id++) dish(id, main: MainIngredient.manok),
      dish(5, main: MainIngredient.isda),
      dish(6, main: MainIngredient.gulay),
      dish(7, main: MainIngredient.baboy),
    ];
    expect(everSuggested(dishes, [cooked(1, 2)]), {5, 6, 7});
    expect(everSuggested(dishes, [cooked(1, 3)]), {2, 3, 4, 5, 6, 7});
  });

  test('never shows three dishes with the same main ingredient', () {
    final dishes = [
      for (var id = 1; id <= 5; id++)
        dish(id, main: MainIngredient.baboy, favorite: true),
      dish(6, main: MainIngredient.gulay),
    ];
    for (var seed = 0; seed < 100; seed++) {
      final result = suggestDishes(
        dishes: dishes,
        logs: [],
        meal: Meal.hapunan,
        day: today,
        random: Random(seed),
      );
      expect(result.map((s) => s.dish.id), contains(6));
    }
  });

  test('still shows three when all have the same main ingredient', () {
    expect(
      suggestDishes(
        dishes: six,
        logs: [],
        meal: Meal.hapunan,
        day: today,
        random: Random(1),
      ),
      hasLength(3),
    );
  });

  test('shows new dishes first when asked for three others', () {
    for (var seed = 0; seed < 100; seed++) {
      Set<int> next(Set<int> shown) => suggestDishes(
        dishes: six,
        logs: [],
        meal: Meal.hapunan,
        day: today,
        random: Random(seed),
        alreadyShown: shown,
      ).map((s) => s.dish.id).toSet();
      final first = next({});
      expect(first.intersection(next(first)), isEmpty);
      expect(next({1, 2, 3, 4, 5}), allOf(hasLength(3), contains(6)));
    }
  });

  test('avoids a dish planned later this week', () {
    expect(everSuggested(six, [], plans: [planned(1, 3)]), {2, 3, 4, 5, 6});
    // Next week is far enough.
    expect(everSuggested(six, [], plans: [planned(1, 7)]), contains(1));
  });

  test('the reason counts real cooking, not plans', () {
    final result = suggestDishes(
      dishes: [dish(1), dish(2)],
      logs: [cooked(1, 12)],
      plans: [planned(1, 2), planned(2, 2)],
      meal: Meal.hapunan,
      day: today.add(const Duration(days: 4)),
      today: today,
      random: Random(1),
    );
    expect(
      {for (final s in result) s.dish.id: s.daysSinceCooked},
      {1: 12, 2: null},
    );
  });
}
