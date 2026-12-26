import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/data/ingredients.dart';
import 'package:nay_ano_ulam/data/starter_dishes.dart';

void main() {
  // One test opens a second database on purpose, on its own file.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<List<Dish>> all() => db.watchDishes().first;
  Future<Dish> named(String name) async =>
      (await all()).singleWhere((d) => d.name == name);

  Future<void> add(String name, {int? id}) => db.saveDish(
    id: id,
    name: name,
    meals: {Meal.tanghalian},
    mainIngredient: MainIngredient.gulay,
    style: CookingStyle.ginisa,
    favorite: false,
  );

  test('starts with 60 dishes: 12 almusal, 36 ulam, 12 merienda', () async {
    final dishes = await all();
    expect(dishes, hasLength(60));
    expect(dishes.map((d) => d.starterKey).toSet(), hasLength(60));
    expect(dishes.where((d) => d.meals.contains(Meal.almusal)), hasLength(12));
    expect(dishes.where((d) => d.meals.contains(Meal.hapunan)), hasLength(36));
    expect(
      dishes.where(
        (d) => d.meals.length == 1 && d.meals.contains(Meal.merienda),
      ),
      hasLength(12),
    );
  });

  test('starter dishes keep their details when saved', () async {
    final saved = {for (final d in await all()) d.starterKey: d};
    for (final starter in starterDishes) {
      final dish = saved[starter.key]!;
      expect(dish.name, starter.name);
      expect(dish.meals, starter.meals, reason: starter.name);
      expect(dish.mainIngredient, starter.mainIngredient);
      expect(dish.style, starter.style);
      expect(dish.ingredients, starterIngredients[starter.key]);
    }
  });

  test('adds a dish and tidies the spaces in its name', () async {
    await add('  Dinengdeng   ni Nanay ');
    final dish = await named('Dinengdeng ni Nanay');
    expect(dish.starterKey, isNull);
    expect(dish.hidden, isFalse);
    expect(dish.ingredients, isEmpty);
    expect(await all(), hasLength(61));
  });

  test('changing a dish keeps the ingredients saved before', () async {
    final before = await named('Bulalo');
    await add('Bulalo ni Tatay', id: before.id);
    final after = await named('Bulalo ni Tatay');
    expect(after.ingredients, before.ingredients);
    expect(after.ingredients, isNotEmpty);
  });

  test('refuses the same name in different capitals', () async {
    await expectLater(
      add('ADOBONG  manok'),
      throwsA(isA<DuplicateDishException>()),
    );
    expect(await all(), hasLength(60));
  });

  test('editing keeps the dish and can keep its own name', () async {
    final before = await named('Pinakbet');
    await db.setHidden(before.id, true);
    await add('Pinakbet', id: before.id);
    await add('Pakbet', id: before.id);
    final after = await named('Pakbet');
    expect(after.id, before.id);
    expect(after.starterKey, before.starterKey);
    expect(after.hidden, isTrue);
    expect(await all(), hasLength(60));
  });

  test('cannot rename a dish to one that exists', () async {
    final dish = await named('Pinakbet');
    await expectLater(
      add('Chopsuey', id: dish.id),
      throwsA(isA<DuplicateDishException>()),
    );
    expect((await named('Pinakbet')).id, dish.id);
  });

  test('changes are still there after closing and opening again', () async {
    final folder = Directory.systemTemp.createTempSync('ulam_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/dishes.sqlite');

    final first = AppDatabase(NativeDatabase(file));
    final sisig = (await first.watchDishes().first).singleWhere(
      (d) => d.name == 'Pork sisig',
    );
    await first.setFavorite(sisig.id, true);
    await first.setHidden(sisig.id, true);
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    final dishes = await second.watchDishes().first;
    await second.close();
    expect(dishes, hasLength(60));
    final again = dishes.singleWhere((d) => d.id == sisig.id);
    expect(again.favorite, isTrue);
    expect(again.hidden, isTrue);
  });

  group('cooked meals', () {
    final day = DateTime.utc(2026, 12, 26);

    test('keeps the day and does not save a double tap twice', () async {
      final dish = await named('Bulalo');
      final id = await db.addLog(day, Meal.hapunan, dish.id);
      expect(await db.addLog(day, Meal.hapunan, dish.id), id);
      final logs = await db.getLogs();
      expect(logs.single.day, day);
      expect(logs.single.leftover, isFalse);
      // The same dish can still be eaten at another meal.
      await db.addLog(day, Meal.tanghalian, dish.id, leftover: true);
      expect(await db.getLogs(), hasLength(2));
    });

    test('a removed meal can be restored', () async {
      final dish = await named('Bulalo');
      final id = await db.addLog(day, Meal.hapunan, dish.id, leftover: true);
      final log = (await db.getLogs()).single;
      await db.removeLog(id);
      expect(await db.getLogs(), isEmpty);
      await db.restoreLog(log);
      expect(await db.getLogs(), [log]);
    });

    test('shows meals from the chosen day onward', () async {
      final dish = await named('Bulalo');
      await db.addLog(DateTime.utc(2026, 11, 30), Meal.hapunan, dish.id);
      await db.addLog(DateTime.utc(2026, 12, 1), Meal.hapunan, dish.id);
      final logs = await db.watchLogs(since: DateTime.utc(2026, 12, 1)).first;
      expect(logs.single.log.day, DateTime.utc(2026, 12, 1));
      expect(logs.single.dish.name, 'Bulalo');
    });

    test('a new choice replaces the old one for that meal only', () async {
      final bulalo = await named('Bulalo');
      final sisig = await named('Pork sisig');
      await db.setPlan(day, Meal.hapunan, bulalo.id);
      await db.setPlan(day, Meal.tanghalian, bulalo.id);
      await db.setPlan(day, Meal.hapunan, sisig.id);
      Future<Map<Meal, String>> open(DateTime from, DateTime to) async => {
        for (final item in await db.watchOpenPlans(from, to).first)
          item.plan.meal: item.dish.name,
      };
      expect(await open(day, day), {
        Meal.tanghalian: 'Bulalo',
        Meal.hapunan: 'Pork sisig',
      });
      final tomorrow = day.add(const Duration(days: 1));
      expect(await open(tomorrow, tomorrow), isEmpty);

      // Anything saved for a meal closes its plan. Undo opens it again.
      final id = await db.addLog(day, Meal.hapunan, bulalo.id);
      expect(await open(day, day), {Meal.tanghalian: 'Bulalo'});
      await db.removeLog(id);
      expect(await open(day, day), hasLength(2));
    });

    test('filling the week never replaces a chosen dish', () async {
      final bulalo = await named('Bulalo');
      final sisig = await named('Pork sisig');
      MealPlan plan(Meal meal, Dish dish) =>
          MealPlan(day: day, meal: meal, dish: dish.id);
      await db.setPlan(day, Meal.hapunan, bulalo.id);
      final added = [plan(Meal.hapunan, sisig), plan(Meal.tanghalian, sisig)];
      await db.addPlans(added);
      expect([
        for (final p in await db.getOpenPlans(day, day)) p.dish.name,
      ], unorderedEquals(['Bulalo', 'Pork sisig']));
      await db.removePlans(added);
      expect((await db.getOpenPlans(day, day)).single.dish.name, 'Bulalo');
    });
  });
}
