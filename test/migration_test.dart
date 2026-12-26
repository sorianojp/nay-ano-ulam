import 'package:drift/drift.dart' hide isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';

import 'generated_migrations/schema.dart';
import 'old_data.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('updating from version 1 keeps the family\'s dishes', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      'INSERT INTO dishes (name, name_key, meals, main_ingredient, style, '
      'favorite, hidden, starter_key) VALUES '
      "('Dinengdeng', 'dinengdeng', 'tanghalian,hapunan', 'gulay', 'sabaw', "
      '1, 0, NULL), '
      "('Bulalo', 'bulalo', 'hapunan', 'baka', 'sabaw', 0, 1, 'bulalo')",
    );

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 8);

    final dishes = await db.watchDishes().first;
    expect(dishes.map((d) => d.name), ['Bulalo', 'Dinengdeng']);
    expect(dishes.first.hidden, isTrue);
    expect(dishes.last.favorite, isTrue);
    // Dishes that came with the app get ingredients. The family's own do not.
    expect(dishes.first.ingredients, contains('Mais'));
    expect(dishes.last.ingredients, isEmpty);

    final day = DateTime.utc(2026, 12, 26);
    await db.addLog(day, Meal.hapunan, dishes.last.id);
    expect(await db.getLogs(), hasLength(1));
  });

  test('updating from version 2 keeps the cooked meals', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(2);
    schema.rawDatabase
      ..execute(
        'INSERT INTO dishes (id, name, name_key, meals, main_ingredient, style) '
        "VALUES (7, 'Bulalo', 'bulalo', 'hapunan', 'baka', 'sabaw')",
      )
      ..execute(
        'INSERT INTO meal_logs (dish, day, meal, leftover) VALUES '
        "(7, '2026-12-25', 'hapunan', 0), (7, '2026-12-26', 'tanghalian', 1)",
      )
      ..execute("INSERT INTO meal_plans VALUES ('2026-12-26', 'hapunan', 7)");

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 8);

    final logs = await db.getLogs();
    expect(logs.map((l) => l.leftover), [false, true]);
    expect(logs.map((l) => l.pesos), [null, null]);
    // The plan is for hapunan, so the saved tanghalian does not close it.
    final day = DateTime.utc(2026, 12, 26);
    expect((await db.getOpenPlans(day, day)).single.dish.id, 7);

    await db.setPesos(logs.first.id, 350);
    expect((await db.getLogs()).first.pesos, 350);
  });

  test('updating from version 3 keeps the amount spent', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(3);
    schema.rawDatabase
      ..execute(
        'INSERT INTO dishes (id, name, name_key, meals, main_ingredient, '
        "style, starter_key) VALUES (7, 'Adobo ni Nanay', 'adobo ni nanay', "
        "'hapunan', 'manok', 'sarsa', 'adobong_manok')",
      )
      ..execute(
        'INSERT INTO meal_logs (dish, day, meal, pesos) VALUES '
        "(7, '2026-12-25', 'hapunan', 350)",
      );

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 8);

    expect((await db.getLogs()).single.pesos, 350);
    final dish = (await db.getDishes()).single;
    // The family's new name stays.
    expect(dish.name, 'Adobo ni Nanay');
    expect(dish.ingredients, contains('Laurel'));
  });

  test('updating from version 4 skips the first-open screens', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(4);
    schema.rawDatabase
      ..execute(
        'INSERT INTO dishes (id, name, name_key, meals, main_ingredient, '
        "style, ingredients) VALUES (7, 'Bulalo', 'bulalo', 'hapunan', "
        "'baka', 'sabaw', 'Mais')",
      )
      ..execute(
        "INSERT INTO extra_groceries (name, bought) VALUES ('Sabon', 1)",
      );

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 8);

    final settings = await db.getSettings();
    expect(settings.welcomed, isTrue);
    expect(settings.meals, Meal.values.toSet());
    expect(settings.daysBeforeRepeat, 7);
    expect((await db.getDishes()).single.ingredients, ['Mais']);
    expect((await db.select(db.extraGroceries).getSingle()).bought, isTrue);
  });

  test('updating from version 5 keeps the settings', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(5);
    schema.rawDatabase.execute(
      'INSERT INTO settings (id, meals, days_before_repeat, welcomed) '
      "VALUES (1, 'hapunan', 10, 1)",
    );

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 8);

    final settings = await db.getSettings();
    expect(settings.meals, {Meal.hapunan});
    expect(settings.daysBeforeRepeat, 10);
    expect(settings.welcomed, isTrue);
    // Reminders start off.
    expect(settings.remindBefore, isNull);
    expect(settings.listReminder, isNull);
    expect(settings.mealTimes[Meal.hapunan], 18 * 60);
  });

  test('updating from version 6 replaces the one reminder', () async {
    for (final (old, before) in [('900', 120), ('NULL', null)]) {
      final verifier = SchemaVerifier(GeneratedHelper());
      final schema = await verifier.schemaAt(6);
      schema.rawDatabase.execute(
        'INSERT INTO settings (id, meals, choose_reminder, list_reminder) '
        "VALUES (1, 'tanghalian,hapunan', $old, 1230)",
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 8);

      final settings = await db.getSettings();
      expect(settings.remindBefore, before);
      expect(settings.chooseReminder, isNull);
      expect(settings.mealReminders, Meal.values.toSet());
      expect(settings.meals, {Meal.tanghalian, Meal.hapunan});
      expect(settings.listReminder, 1230);
    }
  });

  test(
    'updating from version 7 stays Filipino and follows the phone',
    () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final schema = await verifier.schemaAt(7);
      schema.rawDatabase.execute(
        "INSERT INTO settings (id, meals, welcomed) VALUES (1, 'hapunan', 1)",
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 8);

      final settings = await db.getSettings();
      expect(settings.english, isFalse);
      expect(settings.darkMode, isNull);
      expect(settings.meals, {Meal.hapunan});
      expect(settings.welcomed, isTrue);
    },
  );
}
