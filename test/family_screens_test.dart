import 'dart:async';

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/data/phone.dart';
import 'package:nay_ano_ulam/main.dart';
import 'package:nay_ano_ulam/reminders/reminders.dart';
import 'package:nay_ano_ulam/widgets/bottom_bar.dart';
import 'package:nay_ano_ulam/widgets/meal_picker.dart';

import 'old_data.dart';

class FakePhone implements Phone {
  final shared = <String>[];
  final files = <String, String>{};
  String? toOpen;
  bool broken = false;

  @override
  Future<void> shareText(String text) async {
    if (broken) throw StateError('no share menu');
    shared.add(text);
  }

  @override
  Future<bool> saveFile(String name, String text) async {
    if (broken) throw StateError('no space');
    files[name] = text;
    return true;
  }

  @override
  Future<String?> openFile() async => toOpen;

  final taps = StreamController<void>.broadcast();
  List<Reminder> reminders = const [];
  AlarmLook? look;
  bool allowed = true;
  int asked = 0;
  int openedSettings = 0;
  bool canRing = true;

  /// What the family answers on the phone's own alarm screen.
  bool allowsAlarm = true;
  int askedAlarm = 0;

  @override
  Stream<void> get reminderTaps => taps.stream;

  @override
  Future<bool> canRemind() async => allowed;

  @override
  Future<bool> askToRemind() async {
    asked++;
    return allowed;
  }

  @override
  Future<bool> canAlarm() async => canRing;

  @override
  Future<bool> askToAlarm() async {
    askedAlarm++;
    return canRing = canRing || allowsAlarm;
  }

  @override
  Future<void> openNotificationSettings() async => openedSettings++;

  @override
  Future<void> setReminders(List<Reminder> reminders, AlarmLook look) async {
    if (broken) throw StateError('no notifications');
    this.reminders = reminders;
    this.look = look;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = DateTime.utc(2026, 12, 26);
  late AppDatabase db;
  late FakePhone fake;

  AppDatabase memory() {
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    return db;
  }

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    bool welcomed = true,
  }) async {
    // A small phone, so anything that does not fit fails the test.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    fake = FakePhone();
    phone = fake;
    addTearDown(() => phone = const Phone());
    db = memory();
    await db.saveSettings(SettingsCompanion(welcomed: Value(welcomed)));
    await tester.pumpWidget(
      NayAnoUlamApp(database: db, now: () => DateTime(2026, 12, 26, 18)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        100,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder inCard(Meal meal, String text) => find.descendant(
    of: find.byKey(ValueKey(meal)),
    matching: find.text(text),
  );

  Future<void> openSettings(WidgetTester tester) =>
      tap(tester, find.byTooltip('Settings'));

  Future<List<Vote>> votes() => db.select(db.votes).get();

  Future<void> ask(WidgetTester tester) async {
    await tap(tester, inCard(Meal.hapunan, 'Mag-suggest'));
    await tap(tester, find.text('Itanong sa pamilya'));
  }

  Finder mealSwitch(Meal meal) => find.descendant(
    of: find.byKey(ValueKey(meal)),
    matching: find.byType(Switch),
  );

  /// Types a time in the open clock.
  Future<void> typeTime(WidgetTester tester, String hour, String minute) async {
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, hour);
    await tester.enterText(find.byType(TextField).last, minute);
    await tap(tester, find.text('I-save'));
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('first open asks three questions at ${scale}x', (tester) async {
      await open(tester, welcomed: false, textScale: scale);
      expect(find.text('Nay, Ano Ulam?'), findsOneWidget);
      expect(find.byType(BottomBar), findsNothing);
      await tap(tester, find.text('Magsimula'));

      expect(find.bySemanticsLabel('Hakbang 1 ng 3'), findsOneWidget);
      await tap(tester, mealSwitch(Meal.merienda));
      await tap(tester, mealSwitch(Meal.almusal));
      // The font of the tests is too wide for the clock at 1x.
      final hapunan = scale == 2 ? 19 : 18;
      if (scale == 2) {
        await tap(tester, find.text('6:00 PM'));
        await typeTime(tester, '7', '00');
      }
      await tap(tester, find.text('Susunod'));

      expect(find.text('Laktawan muna'), findsOneWidget);
      // Only dishes for the meals they plan.
      expect(find.text('Almusal'), findsNothing);
      await tap(tester, find.widgetWithText(FilterChip, 'Bulalo'));
      await tap(tester, find.text('Susunod (1 paborito)'));

      await tap(tester, find.text('Tanghalian'));
      expect(find.text('10:00 AM'), findsOneWidget);
      expect(find.text('${hapunan - 14}:00 PM'), findsOneWidget);
      expect(fake.asked, 0);
      await tap(tester, find.text('Oo, mag-alarm'));

      expect(fake.asked, 1);
      expect(fake.askedAlarm, 1);
      expect(fake.reminders.every((r) => r.alarm), isTrue);
      expect(find.byType(BottomBar), findsOneWidget);
      final settings = await db.getSettings();
      expect(settings.welcomed, isTrue);
      expect(settings.meals, {Meal.tanghalian, Meal.hapunan});
      expect(settings.mealTimes[Meal.hapunan], hapunan * 60);
      expect(settings.remindBefore, defaultRemindBefore);
      expect(settings.mealReminders, isNot(contains(Meal.tanghalian)));
      // Tonight's reminder has already passed.
      expect(fake.reminders.first.time, DateTime(2026, 12, 27, hapunan - 2));
      final favorites = (await db.getDishes()).where((d) => d.favorite);
      expect(favorites.single.name, 'Bulalo');
      expect(find.byKey(const ValueKey(Meal.almusal)), findsNothing);
    });

    testWidgets('settings and voting fit at ${scale}x', (tester) async {
      await open(tester, textScale: scale);
      await openSettings(tester);
      // The meals are already in Settings, so only the dishes are asked.
      await tap(tester, find.text('Mga paborito'));
      await tap(tester, find.widgetWithText(FilterChip, 'Bulalo'));
      await tap(tester, find.text('Tapos na (1 paborito)'));
      expect(find.text('Settings'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, inCard(Meal.hapunan, 'Mag-suggest'));
      await tap(tester, find.text('Itanong sa pamilya'));
      expect(find.text('Boto para sa hapunan'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Ipadala ulit ang tanong'), findsOneWidget);
    });
  }

  Future<void> skipToReminders(WidgetTester tester) async {
    await tap(tester, find.text('Magsimula'));
    await tap(tester, find.text('Susunod'));
    await tap(tester, find.text('Laktawan muna'));
  }

  testWidgets('every question can be skipped', (tester) async {
    await open(tester, welcomed: false);
    await skipToReminders(tester);
    await tap(tester, find.text('Huwag muna'));
    expect(find.byType(BottomBar), findsOneWidget);
    expect(fake.asked, 0);
    expect(fake.reminders, isEmpty);
    final settings = await db.getSettings();
    expect(settings.meals, Meal.values.toSet());
    expect(settings.remindBefore, isNull);
    expect((await db.getDishes()).where((d) => d.favorite), isEmpty);
  });

  testWidgets('the app opens when the phone refuses reminders', (tester) async {
    await open(tester, welcomed: false);
    fake.allowed = false;
    await skipToReminders(tester);
    await tap(tester, find.text('Oo, mag-alarm'));
    expect(find.byType(BottomBar), findsOneWidget);
    expect(fake.askedAlarm, 0);
    expect(find.textContaining('Naka-off pa ang alarm'), findsOneWidget);
    expect((await db.getSettings()).remindBefore, isNull);
  });

  testWidgets('going back on first open keeps the answers', (tester) async {
    await open(tester, welcomed: false);
    await tap(tester, find.text('Magsimula'));
    await tap(tester, mealSwitch(Meal.merienda));
    await tap(tester, find.text('Susunod'));
    await tap(tester, find.widgetWithText(FilterChip, 'Bulalo'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(mealSwitch(Meal.merienda)).value, isFalse);
    await tap(tester, find.text('Susunod'));
    expect(find.text('Susunod (1 paborito)'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Nay, Ano Ulam?'), findsOneWidget);
  });

  testWidgets('the privacy policy is in Settings', (tester) async {
    await open(tester, textScale: 2);
    await openSettings(tester);
    await tap(tester, find.text('Privacy policy'));
    expect(find.text('Walang kinokolektang data'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -5000));
    await tester.pumpAndSettle();
    expect(find.text('May tanong?'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('one meal always stays on', (tester) async {
    await open(tester);
    await openSettings(tester);
    for (final meal in Meal.values) {
      await tap(tester, mealSwitch(meal));
    }
    expect((await db.getSettings()).meals, {Meal.hapunan});
  });

  testWidgets('chooses how long a dish waits', (tester) async {
    await open(tester, textScale: 2);
    await openSettings(tester);
    await tap(tester, find.text('Pagkatapos ng 7 araw'));
    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();
    expect(find.text('Pagkatapos ng 10 araw'), findsOneWidget);
    expect((await db.getSettings()).daysBeforeRepeat, 10);
  });

  testWidgets('leaving the favorites changes nothing', (tester) async {
    await open(tester);
    await openSettings(tester);
    await tap(tester, find.text('Mga paborito'));
    await tap(tester, find.widgetWithText(FilterChip, 'Bulalo'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect((await db.getDishes()).where((d) => d.favorite), isEmpty);
  });

  testWidgets('a meal that is off still shows its plan', (tester) async {
    await open(tester);
    await db.setPlan(today, Meal.almusal, (await db.getDishes()).first.id);
    await db.saveSettings(
      const SettingsCompanion(meals: Value({Meal.hapunan})),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey(Meal.almusal)), findsOneWidget);
    expect(find.byKey(const ValueKey(Meal.tanghalian)), findsNothing);
  });

  testWidgets('the family votes and the winner becomes the plan', (
    tester,
  ) async {
    await open(tester);
    await ask(tester);
    final sent = await votes();
    expect(sent, hasLength(3));
    expect(fake.shared.single, startsWith('Ano ang gusto ninyong hapunan'));
    expect(find.text('Boto para sa hapunan'), findsOneWidget);
    // Nobody voted yet, so there is no red button.
    expect(find.byType(FilledButton), findsNothing);

    final dishes = {for (final d in await db.getDishes()) d.id: d.name};
    final second = dishes[sent[1].dish]!;
    final third = dishes[sent[2].dish]!;
    await tap(tester, find.byTooltip('Dagdagan ang boto sa $second'));
    expect(find.text('Panalo, ito na'), findsOneWidget);
    await tap(tester, find.byTooltip('Dagdagan ang boto sa $third'));
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('Tabla!'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    await tap(tester, find.byTooltip('Dagdagan ang boto sa $second'));

    // The count is still there after leaving.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(inCard(Meal.hapunan, '2'), findsOneWidget);
    await tap(tester, inCard(Meal.hapunan, 'Ilagay ang boto'));
    await tap(tester, find.text('Panalo, ito na'));
    expect(find.text('$second ang napili!'), findsOneWidget);
    await tap(tester, find.text('Ipaalam sa pamilya'));
    expect(fake.shared.last, 'Hapunan ngayon: $second!\nSalamat sa pagboto.');

    expect((await db.getOpenPlans(today, today)).single.dish.name, second);
    // Pressing the button scrolled the page, so go back to the top.
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(inCard(Meal.hapunan, second), findsOneWidget);
    expect(find.text('Botohan ng pamilya'), findsNothing);
  });

  testWidgets('a dish from a reply is added and wins', (tester) async {
    await open(tester, textScale: 2);
    await ask(tester);
    final sent = {for (final vote in await votes()) vote.dish};
    final other = (await db.getDishes()).firstWhere(
      (d) => d.meals.contains(Meal.hapunan) && !sent.contains(d.id),
    );
    await tap(tester, find.text('May gustong ibang ulam'));
    expect(find.text('Ano ang gusto nila?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), other.name);
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(ListTile, other.name));
    expect(find.text('Idinagdag: ${other.name}'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await votes(), hasLength(3));

    await tap(tester, find.text('May gustong ibang ulam'));
    await tester.enterText(find.byType(TextField), other.name);
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(ListTile, other.name));
    // The message goes away by itself.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    // The next question has the new dish too.
    await tap(tester, find.text('Ipadala ulit ang tanong'));
    expect(fake.shared.last, contains('4 - ${other.name}'));

    // The plan is kept when nobody is told, or the message fails.
    await tap(tester, find.text('Panalo, ito na'));
    fake.broken = true;
    await tap(tester, find.text('Ipaalam sa pamilya'));
    expect(find.text('Hindi maipadala. Subukan ulit.'), findsOneWidget);
    expect(find.text('Boto para sa hapunan'), findsNothing);
    expect((await db.getOpenPlans(today, today)).single.dish.id, other.id);
  });

  testWidgets('the week plan opens the vote', (tester) async {
    await open(tester);
    await ask(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Plano'));
    await tap(tester, find.text('Ilagay ang boto ng pamilya'));
    expect(find.text('Boto para sa hapunan'), findsOneWidget);
  });

  testWidgets('says so when the question cannot be sent', (tester) async {
    await open(tester);
    fake.broken = true;
    await ask(tester);
    expect(find.text('Hindi maipadala. Subukan ulit.'), findsOneWidget);
    expect(find.text('Itanong sa pamilya'), findsOneWidget);
  });

  testWidgets('saves a backup and opens it in a new app', (tester) async {
    await open(tester);
    await db.addExtra('Sabon');
    await openSettings(tester);
    await tap(tester, find.text('Mag-save ng backup'));
    expect(find.text('Na-save ang backup.'), findsOneWidget);
    expect(fake.files.keys.single, 'nay-ano-ulam-2026-12-26.json');
    final file = fake.files.values.single;

    // A phone that never had the app.
    await tester.pumpWidget(const SizedBox());
    await open(tester, welcomed: false);
    fake.toOpen = file;
    await tap(tester, find.text('May backup na ako'));
    expect(find.textContaining('May 60 ulam'), findsOneWidget);
    await tap(tester, find.text('Palitan ang laman'));
    expect(find.byType(BottomBar), findsOneWidget);
    expect((await db.select(db.extraGroceries).get()).single.name, 'Sabon');

    // Undo returns to the first-open screens.
    await tap(tester, find.text('Undo'));
    expect(find.text('May backup na ako'), findsOneWidget);
    expect(await db.select(db.extraGroceries).get(), isEmpty);
  });

  testWidgets('cancel and wrong files change nothing', (tester) async {
    await open(tester);
    await db.addExtra('Sabon');
    await openSettings(tester);
    fake.toOpen = await db.exportBackup(DateTime(2026, 12, 1));
    await db.addExtra('Bigas');
    await tap(tester, find.text('Buksan ang backup'));
    await tap(tester, find.text('Kanselahin'));
    expect(await db.select(db.extraGroceries).get(), hasLength(2));

    fake.toOpen = 'hindi backup';
    await tap(tester, find.text('Buksan ang backup'));
    expect(find.text('Hindi ito backup ng Nay, Ano Ulam?'), findsOneWidget);
    fake.toOpen = null;
    await tap(tester, find.text('Buksan ang backup'));
    expect(await db.select(db.extraGroceries).get(), hasLength(2));
  });

  testWidgets('says so when the backup is not saved', (tester) async {
    await open(tester);
    fake.broken = true;
    await openSettings(tester);
    await tap(tester, find.text('Mag-save ng backup'));
    expect(
      find.text('Hindi na-save ang backup. Subukan ulit.'),
      findsOneWidget,
    );
  });

  Finder reminder(String title) => find.ancestor(
    of: find.text(title),
    matching: find.byType(SwitchListTile),
  );

  testWidgets('turns a reminder on, changes its time and turns it off', (
    tester,
  ) async {
    await open(tester);
    expect(fake.reminders, isEmpty);
    // Nothing is asked before a reminder is turned on.
    expect(fake.asked, 0);
    await openSettings(tester);
    await tap(tester, reminder('Ilista ang niluto'));
    expect(fake.asked, 1);
    expect(fake.reminders.first.time, DateTime(2026, 12, 26, 20));
    expect(fake.reminders, hasLength(7));

    await tap(tester, find.text('8:00 PM'));
    await typeTime(tester, '9', '30');
    expect(find.text('9:30 PM'), findsOneWidget);
    expect(fake.reminders.first.time, DateTime(2026, 12, 26, 21, 30));

    await tap(tester, reminder('Ilista ang niluto'));
    expect(fake.reminders, isEmpty);
    expect((await db.getSettings()).listReminder, isNull);
  });

  testWidgets('the alarm asks to ring on time, and says when it cannot', (
    tester,
  ) async {
    await open(tester, textScale: 2);
    fake
      ..canRing = false
      ..allowsAlarm = false;
    await openSettings(tester);
    final note = find.textContaining('Puwedeng mahuli ang alarm');
    await tap(tester, reminder('Ilista ang niluto'));
    // A quiet reminder does not need it.
    expect(fake.askedAlarm, 0);
    expect(fake.reminders.any((r) => r.alarm), isFalse);
    expect(note, findsNothing);

    await tap(tester, reminder('Bago kumain'));
    expect(fake.askedAlarm, 1);
    // It still rings, only maybe late.
    expect(fake.reminders.any((r) => r.alarm), isTrue);
    await tester.scrollUntilVisible(
      find.text('Payagan ang alarm'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(note, findsOneWidget);

    fake.allowsAlarm = true;
    await tap(tester, find.text('Payagan ang alarm'));
    expect(note, findsNothing);

    // Coming back from the phone's screen sets the alarms again.
    fake.reminders = const [];
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(fake.reminders, isNotEmpty);
  });

  testWidgets('sets when the family eats', (tester) async {
    await open(tester, textScale: 2);
    await db.saveSettings(const SettingsCompanion(listReminder: Value(1200)));
    await openSettings(tester);
    await tap(tester, inCard(Meal.hapunan, '6:00 PM'));
    await typeTime(tester, '8', '15');
    expect(inCard(Meal.hapunan, '8:15 PM'), findsOneWidget);
    expect((await db.getSettings()).mealTimes[Meal.hapunan], 20 * 60 + 15);
    // The reminder to list would now come before hapunan.
    expect((await db.getSettings()).listReminder, 22 * 60 + 15);
    expect(find.textContaining('Inilipat din sa 10:15 PM'), findsOneWidget);

    // Tanghalian cannot be after merienda.
    await tap(tester, inCard(Meal.tanghalian, '12:00 PM'));
    await typeTime(tester, '4', '00');
    expect(
      find.text('Dapat mas maaga ang tanghalian kaysa sa merienda (3:00 PM).'),
      findsOneWidget,
    );
    expect((await db.getSettings()).mealTimes[Meal.tanghalian], 12 * 60);
  });

  testWidgets('reminds before the meals the family chose', (tester) async {
    await open(tester);
    await openSettings(tester);
    await tap(tester, reminder('Bago kumain'));
    expect(fake.asked, 1);
    // It is 6 in the evening, so all of them start tomorrow.
    expect(fake.reminders, hasLength(24));
    expect(fake.reminders.first.time, DateTime(2026, 12, 27, 5));

    Finder choice(String text) =>
        find.descendant(of: find.byType(MealPicker), matching: find.text(text));
    expect(choice('4:00 PM'), findsOneWidget);
    await tap(tester, choice('Merienda'));
    expect(fake.reminders, hasLength(18));

    await tap(tester, find.text('2 oras bago kumain'));
    await tap(tester, find.text('30'));
    expect(choice('5:30 PM'), findsOneWidget);
    expect(fake.reminders.first.time, DateTime(2026, 12, 27, 6, 30));

    // A meal that is not planned leaves the list.
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tap(tester, mealSwitch(Meal.almusal));
    expect(fake.reminders, hasLength(12));

    await tap(tester, reminder('Bago kumain'));
    expect(fake.reminders, isEmpty);
  });

  testWidgets('reminders follow what is saved', (tester) async {
    await open(tester);
    await db.saveSettings(const SettingsCompanion(listReminder: Value(1200)));
    await tester.pumpAndSettle();
    expect(fake.reminders, hasLength(7));
    final bulalo = (await db.getDishes()).singleWhere(
      (d) => d.name == 'Bulalo',
    );
    await db.setPlan(today, Meal.hapunan, bulalo.id);
    await tester.pumpAndSettle();
    await tap(tester, inCard(Meal.hapunan, 'Luto na'));
    // Tonight is already listed.
    expect(fake.reminders.first.time, DateTime(2026, 12, 27, 20));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(fake.reminders.first.time, DateTime(2026, 12, 26, 20));
  });

  testWidgets('a refused permission leaves the reminder off', (tester) async {
    await open(tester, textScale: 2);
    fake.allowed = false;
    await openSettings(tester);
    await tap(tester, reminder('Bago kumain'));
    expect(find.textContaining('Hindi pinayagan ng phone'), findsOneWidget);
    expect((await db.getSettings()).remindBefore, isNull);
    expect(fake.reminders, isEmpty);
    await tester.tap(find.text('Buksan'));
    await tester.pumpAndSettle();
    expect(fake.openedSettings, 1);
  });

  testWidgets('says so when the phone blocks reminders later', (tester) async {
    await open(tester);
    await db.saveSettings(const SettingsCompanion(listReminder: Value(1200)));
    fake.allowed = false;
    await openSettings(tester);
    final note = find.textContaining('Naka-off ang notification sa phone');
    await tester.scrollUntilVisible(
      note,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tap(tester, find.text('Buksan ang settings ng phone'));
    expect(fake.openedSettings, 1);

    // Back from the phone's settings, where it was allowed.
    fake.allowed = true;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(note, findsNothing);
  });

  testWidgets('the app works when the phone cannot remind', (tester) async {
    await open(tester);
    fake.broken = true;
    await db.saveSettings(const SettingsCompanion(listReminder: Value(1200)));
    await tester.pumpAndSettle();
    expect(fake.reminders, isEmpty);
    // The next change tries again.
    fake.broken = false;
    await db.setFavorite((await db.getDishes()).first.id, true);
    await tester.pumpAndSettle();
    expect(fake.reminders, hasLength(7));
  });

  testWidgets('tapping a reminder opens Ngayon', (tester) async {
    await open(tester);
    await openSettings(tester);
    fake.taps.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Ano ang ulam ngayon?'), findsOneWidget);

    // A dish with unsaved changes stays open.
    await tap(tester, find.text('Mga ulam'));
    await tap(tester, find.text('Bago'));
    await tester.enterText(find.byType(TextField).first, 'Dinengdeng');
    await tester.pumpAndSettle();
    fake.taps.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Dinengdeng'), findsOneWidget);
  });

  Finder switchOf(String title) => find.widgetWithText(SwitchListTile, title);

  testWidgets('dark mode can differ from the phone', (tester) async {
    await open(tester);
    await openSettings(tester);
    Brightness shown() =>
        Theme.of(tester.element(switchOf('Dark mode'))).brightness;
    bool isOn() => tester.widget<SwitchListTile>(switchOf('Dark mode')).value;
    expect((shown(), isOn()), (Brightness.light, false));

    await tap(tester, switchOf('Dark mode'));
    expect((shown(), isOn()), (Brightness.dark, true));
    expect((await db.getSettings()).darkMode, isTrue);
    expect(fake.look?.dark, isTrue);

    // Off again follows the phone, as before.
    await tap(tester, switchOf('Dark mode'));
    expect((shown(), isOn()), (Brightness.light, false));
    expect((await db.getSettings()).darkMode, isNull);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect((shown(), isOn()), (Brightness.dark, true));

    // Light while the phone is dark.
    await tap(tester, switchOf('Dark mode'));
    expect((shown(), isOn()), (Brightness.light, false));
    expect((await db.getSettings()).darkMode, isFalse);
  });

  testWidgets('English changes every open page at once', (tester) async {
    await open(tester);
    await db.saveSettings(
      SettingsCompanion(
        remindBefore: const Value(120),
        mealReminders: Value(Meal.values.toSet()),
      ),
    );
    // Opened before the change, so they must change too.
    for (final tab in ['Plano', 'Mga ulam', 'Report', 'Ngayon']) {
      await tap(tester, find.text(tab).last);
    }
    expect(fake.reminders.first.title, 'Ano ang ulam sa almusal?');
    await openSettings(tester);
    await tap(tester, switchOf('English'));
    expect(find.text('Meals at home'), findsOneWidget);
    expect(find.text('Mga kainan sa bahay'), findsNothing);
    expect(fake.look?.english, isTrue);
    expect(fake.reminders.first.title, 'What is the ulam for breakfast?');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Good evening!'), findsOneWidget);
    expect(find.text('Saturday, December 26'), findsOneWidget);
    for (final (tab, title) in [
      ('Plan', 'Week plan'),
      ('Dishes', 'Our dishes'),
      ('Report', 'Cooking report'),
    ]) {
      await tap(tester, find.text(tab).last);
      expect(find.text(title), findsOneWidget);
    }

    await tap(tester, find.text('Today').last);
    await openSettings(tester);
    await tap(tester, switchOf('English'));
    expect(find.text('Mga kainan sa bahay'), findsOneWidget);
    expect(fake.reminders.first.title, 'Ano ang ulam sa almusal?');
  });

  testWidgets('the app opens in the saved language', (tester) async {
    await open(tester);
    await db.saveSettings(const SettingsCompanion(english: Value(true)));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      NayAnoUlamApp(database: db, now: () => DateTime(2026, 12, 26, 18)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Good evening!'), findsOneWidget);
    expect(find.text('Ngayon'), findsNothing);
  });

  testWidgets('the first page can change the language', (tester) async {
    await open(tester, welcomed: false, textScale: 2);
    await tap(tester, find.text('English'));
    expect(find.text('Start'), findsOneWidget);
    await tap(tester, find.text('Filipino'));
    expect(find.text('Magsimula'), findsOneWidget);
  });

  testWidgets('the question is sent in English', (tester) async {
    await open(tester);
    await db.saveSettings(const SettingsCompanion(english: Value(true)));
    await tester.pumpAndSettle();
    await tap(tester, inCard(Meal.hapunan, 'Suggest'));
    await tap(tester, find.text('Ask the family'));
    expect(
      fake.shared.single,
      allOf(
        contains('What do you want for dinner today?'),
        contains('Reply with 1, 2 or 3.'),
      ),
    );
  });
}
