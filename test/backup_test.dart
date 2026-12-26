import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';

import 'old_data.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final day = DateTime.utc(2026, 12, 26);
  final now = DateTime(2026, 12, 26, 18);

  AppDatabase open() {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  Backup parse(String text) => Backup.parse(text, appVersion: 7);

  /// Every row of every table.
  Future<Map<String, List<Map<String, Object?>>>> contents(
    AppDatabase db,
  ) async => {
    for (final table in db.allTables)
      table.actualTableName: [
        for (final row
            in await db
                .customSelect('SELECT * FROM "${table.actualTableName}"')
                .get())
          row.data,
      ],
  };

  /// An app with something in every table.
  Future<AppDatabase> used() async {
    final db = open();
    await db.saveDish(
      name: "Adobo ni Nanay ñ 🍲 'espesyal'",
      meals: {Meal.tanghalian, Meal.hapunan},
      mainIngredient: MainIngredient.manok,
      style: CookingStyle.sarsa,
      favorite: true,
    );
    final dishes = await db.getDishes();
    await db.setHidden(dishes.first.id, true);
    final log = await db.addLog(day, Meal.tanghalian, dishes.last.id);
    await db.setPesos(log, 350);
    await db.addLog(day, Meal.hapunan, dishes[3].id, leftover: true);
    await db.setPlan(
      day.add(const Duration(days: 1)),
      Meal.hapunan,
      dishes[4].id,
    );
    await db.setBought('suka', day);
    await db.addExtra('Sabon');
    await db.startVote(day, Meal.merienda, [dishes[5].id, dishes[6].id]);
    await db.changeVote((await db.select(db.votes).get()).last, 1);
    await db.finishWelcome({dishes.last.id, dishes[2].id});
    await db.saveSettings(
      const SettingsCompanion(
        meals: Value({Meal.hapunan}),
        daysBeforeRepeat: Value(10),
        remindBefore: Value(60),
        mealReminders: Value({Meal.hapunan}),
        mealTimes: Value({
          Meal.almusal: 6 * 60,
          Meal.tanghalian: 11 * 60,
          Meal.merienda: 15 * 60,
          Meal.hapunan: 19 * 60,
        }),
        listReminder: Value(20 * 60 + 30),
      ),
    );
    return db;
  }

  /// Checks that [text] is refused and changes nothing.
  Future<void> expectRefused(String text) async {
    final db = await used();
    final before = await contents(db);
    await expectLater(
      () async => db.restoreBackup(parse(text)),
      throwsA(
        isA<BackupException>().having(
          (e) => e.problem,
          'problem',
          BackupProblem.damaged,
        ),
      ),
    );
    expect(await contents(db), before);
    // The app still works after the refused file.
    await db.addExtra('Bigas');
    expect(await db.select(db.extraGroceries).get(), hasLength(2));
  }

  Future<String> edited(
    void Function(Map<String, dynamic> tables) change,
  ) async {
    final file = jsonDecode(
      await (await used()).exportBackup(now),
    ) as Map<String, dynamic>;
    change(file['tables'] as Map<String, dynamic>);
    return jsonEncode(file);
  }

  test('a backup loads into a new app with nothing missing', () async {
    final old = await used();
    final before = await contents(old);
    for (final MapEntry(key: table, value: rows) in before.entries) {
      expect(rows, isNotEmpty, reason: '$table must be part of this test');
    }

    final backup = parse(await old.exportBackup(now));
    expect(backup.saved, day);
    expect(backup.dishCount, 61);
    expect(backup.mealCount, 2);

    final fresh = open();
    await fresh.restoreBackup(backup);
    expect(await contents(fresh), before);
  });

  test('loading a backup twice gives the same result', () async {
    final db = await used();
    final before = await contents(db);
    final backup = parse(await db.exportBackup(now));
    await db.addExtra('Bigas');
    await db.restoreBackup(backup);
    await db.restoreBackup(backup);
    expect(await contents(db), before);
  });

  test('open screens show the loaded backup', () async {
    final backup = parse(await (await used()).exportBackup(now));
    final fresh = open();
    final welcomed = fresh.watchSettings().map((s) => s.welcomed);
    final seen = expectLater(welcomed, emitsInOrder([false, true]));
    await fresh.getSettings();
    await pumpEventQueue();
    await fresh.restoreBackup(backup);
    await seen;
  });

  test('refuses files that are not backups', () {
    for (final text in [
      '',
      'hello',
      '[]',
      '{}',
      '{"app": "iba"}',
      '{"app": "nay-ano-ulam"}',
      '{"app": "nay-ano-ulam", "version": 5, "saved": "x", "tables": {}}',
    ]) {
      expect(
        () => parse(text),
        throwsA(
          isA<BackupException>().having(
            (e) => e.problem,
            'problem',
            BackupProblem.notABackup,
          ),
        ),
        reason: text,
      );
    }
  });

  test('refuses a backup from a newer app', () {
    expect(
      () => parse('{"app": "nay-ano-ulam", "version": 8}'),
      throwsA(
        isA<BackupException>().having(
          (e) => e.problem,
          'problem',
          BackupProblem.tooNew,
        ),
      ),
    );
  });

  test('a meal without its dish changes nothing', () async {
    await expectRefused(
      await edited((tables) => (tables['dishes'] as List).removeLast()),
    );
  });

  test('a value the app does not know changes nothing', () async {
    await expectRefused(
      await edited((tables) => tables['meal_logs'][0]['meal'] = 'brunch'),
    );
  });

  test('a backup without settings changes nothing', () async {
    await expectRefused(await edited((tables) => tables.remove('settings')));
  });

  test('a backup with no meals chosen changes nothing', () async {
    await expectRefused(
      await edited((tables) => tables['settings'][0]['meals'] = ''),
    );
  });

  test('a backup with an impossible reminder time changes nothing', () async {
    await expectRefused(
      await edited((tables) => tables['settings'][0]['list_reminder'] = 5000),
    );
  });

  test('a backup with impossible meal times changes nothing', () async {
    for (final times in ['420,720', '420,x,900,1080', '900,720,900,1080']) {
      await expectRefused(
        await edited((tables) => tables['settings'][0]['meal_times'] = times),
      );
    }
  });

  test('a backup with the old reminder gets one before each meal', () async {
    final db = open();
    await db.restoreBackup(
      parse(
        await edited(
          (tables) => (tables['settings'][0] as Map)
            ..['choose_reminder'] = 900
            ..remove('remind_before')
            ..remove('meal_reminders'),
        ),
      ),
    );
    final settings = await db.getSettings();
    expect(settings.remindBefore, 120);
    expect(settings.mealReminders, Meal.values.toSet());
  });

  test('a backup from before reminders still opens', () async {
    final file = jsonDecode(
      await edited(
        (tables) => (tables['settings'][0] as Map)
          ..remove('choose_reminder')
          ..remove('list_reminder')
          ..remove('meal_times')
          ..remove('remind_before')
          ..remove('meal_reminders'),
      ),
    ) as Map<String, dynamic>;
    file['version'] = 5;
    final db = open();
    await db.saveSettings(const SettingsCompanion(listReminder: Value(60)));
    await db.restoreBackup(parse(jsonEncode(file)));
    final settings = await db.getSettings();
    expect(settings.daysBeforeRepeat, 10);
    expect((settings.remindBefore, settings.listReminder), (null, null));
    expect(settings.mealTimes[Meal.tanghalian], 12 * 60);
    expect(await db.getLogs(), hasLength(2));
  });

  test('unknown columns are skipped', () async {
    final db = open();
    await db.restoreBackup(
      parse(
        await edited(
          (tables) => tables['dishes'][0]['x"); DROP TABLE dishes; --'] = 1,
        ),
      ),
    );
    expect(await db.getDishes(), hasLength(61));
  });
}
