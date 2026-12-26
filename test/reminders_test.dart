import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/data/meal_times.dart';
import 'package:nay_ano_ulam/reminders/reminders.dart';

void main() {
  final today = DateTime.utc(2026, 12, 26);
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  DateTime day(int n) => today.add(Duration(days: n));
  Future<int> idOf(String name) async =>
      (await db.getDishes()).singleWhere((d) => d.name == name).id;
  Future<void> plan(int n, Meal meal, String name) async =>
      db.setPlan(day(n), meal, await idOf(name));
  Future<void> cook(int n, Meal meal, String name) async =>
      db.addLog(day(n), meal, await idOf(name));

  Future<List<Reminder>> build({
    int? before,
    int? list,
    Set<Meal>? meals,
    Set<Meal>? reminded,
    Map<Meal, int>? times,
    DateTime? now,
  }) async {
    await db.saveSettings(
      SettingsCompanion(
        remindBefore: Value(before),
        listReminder: Value(list),
        meals: Value.absentIfNull(meals),
        mealReminders: Value.absentIfNull(reminded),
        mealTimes: Value.absentIfNull(times),
      ),
    );
    return buildReminders(
      settings: await db.getSettings(),
      logs: await db.getLogs(),
      plans: await db.getOpenPlans(day(-1), day(reminderDays)),
      now: now ?? DateTime(2026, 12, 26, 9),
    );
  }

  test('both reminders start off', () async {
    final settings = await db.getSettings();
    expect((settings.remindBefore, settings.listReminder), (null, null));
    expect(await build(), isEmpty);
  });

  test('reminds 2 hours before each meal for 7 days', () async {
    final all = await build(before: defaultRemindBefore);
    // At 9 in the morning, the one for almusal has passed.
    expect(all, hasLength(27));
    expect(all.take(4).map((r) => r.time), [
      DateTime(2026, 12, 26, 10),
      DateTime(2026, 12, 26, 13),
      DateTime(2026, 12, 26, 16),
      DateTime(2026, 12, 27, 5),
    ]);
    expect(all.last.time, DateTime(2027, 1, 1, 16));
    expect(all.first.title, 'Ano ang ulam sa tanghalian?');
    expect(all.first.body, 'Wala pang napili para sa 12:00 PM.');
  });

  test('all reminders together never share an id', () async {
    final all = await build(before: defaultRemindBefore, list: 20 * 60);
    expect(all, hasLength(34));
    expect(all.map((r) => r.id).toSet(), hasLength(34));
  });

  test('follows the times and meals the family chose', () async {
    final all = await build(
      before: 30,
      meals: {Meal.almusal, Meal.tanghalian, Meal.hapunan},
      reminded: {Meal.merienda, Meal.hapunan},
      times: {
        Meal.almusal: 6 * 60,
        Meal.tanghalian: 11 * 60,
        Meal.merienda: 15 * 60,
        Meal.hapunan: 19 * 60 + 15,
      },
    );
    // Merienda is not planned, so it has no reminder.
    expect(all, hasLength(7));
    expect(all.first.time, DateTime(2026, 12, 26, 18, 45));
    expect(all.first.body, 'Wala pang napili para sa 7:15 PM.');
  });

  test('a time that has passed starts tomorrow', () async {
    for (final hour in [16, 21]) {
      final all = await build(
        before: defaultRemindBefore,
        reminded: {Meal.hapunan},
        now: DateTime(2026, 12, 26, hour),
      );
      expect(all.first.time, DateTime(2026, 12, 27, 16));
      expect(all, hasLength(6));
    }
  });

  test('shows the chosen dish on the right day', () async {
    await plan(0, Meal.hapunan, 'Bulalo');
    await plan(1, Meal.tanghalian, 'Pinakbet');
    final all = await build(
      before: defaultRemindBefore,
      reminded: {Meal.hapunan},
    );
    expect(
      (all[0].title, all[0].body),
      ('Hapunan mamaya: Bulalo', 'Kainan: 6:00 PM.'),
    );
    expect(all[1].title, 'Ano ang ulam sa hapunan?');
  });

  test('is quiet only for the meal that is already listed', () async {
    await cook(0, Meal.tanghalian, 'Pinakbet');
    final all = await build(before: defaultRemindBefore, list: 20 * 60);
    expect(all, hasLength(33));
    expect(all.first.time, DateTime(2026, 12, 26, 13));

    await cook(0, Meal.hapunan, 'Bulalo');
    // Both the one before hapunan and the one to list it.
    expect(
      await build(before: defaultRemindBefore, list: 20 * 60),
      hasLength(31),
    );
  });

  test('a very early meal has its reminder the night before', () async {
    await plan(1, Meal.almusal, 'Tapsilog');
    final all = await build(
      before: 3 * 60,
      reminded: {Meal.almusal},
      times: {
        Meal.almusal: 2 * 60,
        Meal.tanghalian: 12 * 60,
        Meal.merienda: 15 * 60,
        Meal.hapunan: 18 * 60,
      },
    );
    expect(all.first.time, DateTime(2026, 12, 26, 23));
    expect(all.first.title, 'Almusal bukas: Tapsilog');
    expect(clockLabel(-60), '11:00 PM');
  });

  test('a morning reminder to list is about last night', () async {
    final now = DateTime(2026, 12, 26, 5);
    var all = await build(list: 6 * 60, now: now);
    expect(all.first.title, 'Ano ang niluto ninyo kahapon?');
    expect(all.first.body, 'Ilista ang hapunan para kasama sa Report.');
    await cook(-1, Meal.hapunan, 'Bulalo');
    all = await build(list: 6 * 60, now: now);
    expect(all.first.time, DateTime(2026, 12, 27, 6));
  });

  test('does not ask to list merienda or meals that are off', () async {
    var all = await build(
      list: 16 * 60,
      meals: {Meal.tanghalian, Meal.merienda},
    );
    expect(all[0].body, 'Ilista ang tanghalian para kasama sa Report.');

    // Unless merienda is all they plan.
    all = await build(list: 16 * 60, meals: {Meal.merienda});
    expect(all.first.body, 'Ilista ang merienda para kasama sa Report.');
  });

  test('the next meal starts an hour after the last one', () async {
    final settings = await db.getSettings();
    Meal at(int hour, int minute) =>
        settings.mealAt(DateTime(2026, 12, 26, hour, minute));
    expect(at(0, 0), Meal.almusal);
    expect(at(7, 59), Meal.almusal);
    expect(at(8, 0), Meal.tanghalian);
    expect(at(12, 59), Meal.tanghalian);
    expect(at(13, 0), Meal.merienda);
    // When the reminder for hapunan comes, the app is about hapunan.
    expect(at(16, 0), Meal.hapunan);
    expect(at(23, 59), Meal.hapunan);
  });

  test('meals stay in order', () async {
    await db.saveSettings(
      const SettingsCompanion(meals: Value({Meal.tanghalian, Meal.hapunan})),
    );
    final settings = await db.getSettings();
    expect(settings.clashAt(Meal.tanghalian, 18 * 60), Meal.hapunan);
    expect(settings.clashAt(Meal.hapunan, 11 * 60), Meal.tanghalian);
    // Merienda is not planned, so it makes room.
    expect(settings.clashAt(Meal.tanghalian, 16 * 60), isNull);
    expect(settings.withMealAt(Meal.tanghalian, 16 * 60), {
      Meal.almusal: 7 * 60,
      Meal.tanghalian: 16 * 60,
      Meal.merienda: 17 * 60,
      Meal.hapunan: 18 * 60,
    });
    expect(settings.withMealAt(Meal.tanghalian, 6 * 60)[Meal.almusal], 180);
  });

  test('the reminder to list stays after the last meal', () async {
    await db.saveSettings(
      const SettingsCompanion(listReminder: Value(20 * 60)),
    );
    final settings = await db.getSettings();
    expect(settings.firstListTime, 20 * 60);
    int? moved(int hapunan) =>
        settings.listTimeAfter(settings.withMealAt(Meal.hapunan, hapunan));
    expect(moved(19 * 60), isNull);
    expect(moved(20 * 60 + 15), 22 * 60 + 15);
    expect(moved(23 * 60), 23 * 60 + 59);
  });

  test('writes times the usual way', () {
    expect([0, 9 * 60 + 5, 12 * 60, 15 * 60, 23 * 60 + 59].map(clockLabel), [
      '12:00 AM',
      '9:05 AM',
      '12:00 PM',
      '3:00 PM',
      '11:59 PM',
    ]);
  });

  test('a meal the family does not plan is never the current one', () async {
    final settings = (await db.getSettings()).copyWith(
      meals: {Meal.tanghalian, Meal.hapunan},
    );
    Meal at(int hour) => settings.mealAt(DateTime(2026, 12, 26, hour));
    expect(at(7), Meal.tanghalian);
    expect(at(12), Meal.tanghalian);
    // Merienda is off, so this is already about hapunan.
    expect(at(14), Meal.hapunan);
    expect(at(23), Meal.hapunan);
    // Even when it is the only meal and its time has passed.
    final breakfast = settings.copyWith(meals: {Meal.almusal});
    expect(breakfast.mealAt(DateTime(2026, 12, 26, 20)), Meal.almusal);
  });
}
