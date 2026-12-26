import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/main.dart';
import 'package:nay_ano_ulam/widgets/ingredient_filter.dart';
import 'package:nay_ano_ulam/today/suggest_screen.dart';

void main() {
  final today = DateTime.utc(2026, 12, 26);
  late DateTime now;
  late AppDatabase db;

  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    // A small phone, so anything that does not fit fails the test.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    now = DateTime(2026, 12, 26, 18);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db.saveSettings(const SettingsCompanion(welcomed: Value(true)));
    await tester.pumpWidget(NayAnoUlamApp(database: db, now: () => now));
    await tester.pumpAndSettle();
  }

  Finder card(Meal meal) => find.byKey(ValueKey(meal));
  Finder inCard(Meal meal, String text) =>
      find.descendant(of: card(meal), matching: find.text(text));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> showCard(WidgetTester tester, Meal meal) async {
    await tester.scrollUntilVisible(
      card(meal),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> toTop(WidgetTester tester) async {
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();
  }

  Future<int> idOf(String name) async =>
      (await db.getDishes()).singleWhere((d) => d.name == name).id;

  /// Meals for other times of the day start closed.
  Future<void> openCard(WidgetTester tester, Meal meal) async {
    await showCard(tester, meal);
    await tap(tester, inCard(meal, meal.label));
  }

  Future<void> cook(WidgetTester tester, Meal meal, String name) async {
    await showCard(tester, meal);
    if (inCard(meal, 'Ilista ang niluto').evaluate().isEmpty) {
      await openCard(tester, meal);
    }
    await tap(tester, inCard(meal, 'Ilista ang niluto'));
    await tester.enterText(find.byType(TextField), name);
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(ListTile, name));
  }

  testWidgets('shows the date and four meals', (tester) async {
    await open(tester);
    expect(find.text('Sabado, Disyembre 26'), findsOneWidget);
    expect(find.text('Magandang gabi!'), findsOneWidget);
    // At 6 PM only hapunan has the red button.
    expect(find.widgetWithText(FilledButton, 'Mag-suggest'), findsOneWidget);
    expect(
      find.descendant(
        of: card(Meal.hapunan),
        matching: find.byType(FilledButton),
      ),
      findsOneWidget,
    );
    for (final meal in [
      Meal.hapunan,
      Meal.almusal,
      Meal.tanghalian,
      Meal.merienda,
    ]) {
      await showCard(tester, meal);
      expect(inCard(meal, 'Wala pang napili'), findsOneWidget);
    }
    // The other meals never get one.
    expect(find.byType(FilledButton).evaluate().length, lessThan(2));
  });

  testWidgets('suggest, choose, cook, then undo', (tester) async {
    await open(tester);
    await showCard(tester, Meal.hapunan);
    await tap(tester, inCard(Meal.hapunan, 'Mag-suggest'));
    expect(find.text('Para sa hapunan'), findsOneWidget);
    await tap(tester, find.byType(SuggestionCard).first);

    final plan = (await db.getOpenPlans(today, today)).single.dish.id;
    final name = (await db.getDishes()).singleWhere((d) => d.id == plan).name;
    await showCard(tester, Meal.hapunan);
    expect(inCard(Meal.hapunan, name), findsOneWidget);
    expect(await db.getLogs(), isEmpty);

    // One tap saves it.
    await tap(tester, inCard(Meal.hapunan, 'Luto na'));
    final log = (await db.getLogs()).single;
    expect((log.dish, log.day, log.meal), (plan, today, Meal.hapunan));
    expect(find.text('Hapunan: $name. Na-save na.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await db.getLogs(), isEmpty);
    expect(inCard(Meal.hapunan, 'Palitan'), findsOneWidget);
  });

  testWidgets('a dish cooked today is not suggested for 7 days', (
    tester,
  ) async {
    await open(tester);
    const keep = {'Bulalo', 'Pinakbet', 'Escabeche', 'Menudo'};
    for (final dish in await db.getDishes()) {
      await db.setHidden(dish.id, !keep.contains(dish.name));
    }
    await cook(tester, Meal.hapunan, 'Bulalo');

    now = DateTime(2027, 1, 2, 18);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('Sabado, Enero 2'), findsOneWidget);
    await showCard(tester, Meal.hapunan);
    expect(inCard(Meal.hapunan, 'Wala pang napili'), findsOneWidget);

    await tap(tester, inCard(Meal.hapunan, 'Mag-suggest'));
    expect(find.text('Bulalo'), findsNothing);
    for (final name in keep.difference({'Bulalo'})) {
      await tester.scrollUntilVisible(
        find.text(name),
        100,
        scrollable: find.byType(Scrollable).last,
      );
    }
  });

  testWidgets('asks if yesterday\'s plan was cooked', (tester) async {
    await open(tester);
    final yesterday = today.subtract(const Duration(days: 1));
    await db.setPlan(yesterday, Meal.hapunan, await idOf('Bulalo'));
    await db.setPlan(yesterday, Meal.tanghalian, await idOf('Menudo'));
    await tester.pumpAndSettle();

    const bulalo = 'Niluto ba ninyo ang Bulalo kahapon (hapunan)?';
    const menudo = 'Niluto ba ninyo ang Menudo kahapon (tanghalian)?';
    Finder answer(String question, String text) => find.descendant(
      of: find.ancestor(of: find.text(question), matching: find.byType(Card)),
      matching: find.text(text),
    );
    await tap(tester, answer(bulalo, 'Oo, niluto'));
    final log = (await db.getLogs()).single;
    expect((log.day, log.meal), (yesterday, Meal.hapunan));
    expect(find.text(bulalo), findsNothing);

    await tap(tester, answer(menudo, 'Hindi'));
    expect(find.text(menudo), findsNothing);
    expect(await db.getLogs(), hasLength(1));
  });

  testWidgets('puts the meal for this time of day first', (tester) async {
    await open(tester);
    double top(Meal meal) => tester.getTopLeft(card(meal)).dy;
    // Seen at once, also on a small phone.
    expect(inCard(Meal.hapunan, 'Mag-suggest').hitTestable(), findsOneWidget);
    tester.view.physicalSize = const Size(360, 1600);
    await tester.pumpAndSettle();
    expect(top(Meal.hapunan), lessThan(top(Meal.almusal)));

    // Opened again the next morning.
    now = DateTime(2026, 12, 27, 7);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(top(Meal.almusal), lessThan(top(Meal.tanghalian)));
    expect(find.text('Magandang umaga!'), findsOneWidget);
  });

  testWidgets('shows what was cooked lately and opens the report', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Niluto nitong 7 araw'), findsNothing);
    final semantics = tester.ensureSemantics();
    await db.addLog(today, Meal.merienda, await idOf('Turon'));
    await db.addLog(today, Meal.tanghalian, await idOf('Bulalo'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Niluto nitong 7 araw'), 100);
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Niluto nitong 7 araw\nSabado: Bulalo, Turon'),
      findsOneWidget,
    );
    semantics.dispose();

    await tap(tester, find.text('Niluto nitong 7 araw'));
    expect(find.text('Report ng pagluluto').hitTestable(), findsOneWidget);
  });

  testWidgets('chooses a known dish without suggestions', (tester) async {
    await open(tester);
    await tap(tester, inCard(Meal.hapunan, 'Pumili ng ulam'));
    await tester.enterText(find.byType(TextField), 'bulalo');
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(ListTile, 'Bulalo'));
    // Only chosen, not cooked yet.
    expect(inCard(Meal.hapunan, 'Bulalo'), findsOneWidget);
    expect(inCard(Meal.hapunan, 'Luto na'), findsOneWidget);
    expect(await db.getLogs(), isEmpty);
    final plan = (await db.getOpenPlans(today, today)).single.plan;
    expect((plan.meal, plan.dish), (Meal.hapunan, await idOf('Bulalo')));
  });

  testWidgets('other meals open with a tap and show their dish closed', (
    tester,
  ) async {
    await open(tester);
    expect(inCard(Meal.almusal, 'Mag-suggest'), findsNothing);
    await cook(tester, Meal.almusal, 'Tapsilog');
    expect(inCard(Meal.almusal, 'May iba pang ulam'), findsOneWidget);
    await openCard(tester, Meal.almusal);
    expect(inCard(Meal.almusal, 'May iba pang ulam'), findsNothing);
    expect(inCard(Meal.almusal, 'Tapsilog'), findsOneWidget);
  });

  testWidgets('adds a dish that is not in the list, then uses it', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, inCard(Meal.hapunan, 'Ilista ang niluto'));
    await tester.enterText(find.byType(TextField), 'dinengdeng');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Idagdag ang "dinengdeng"'));
    expect(find.text('Dinengdeng'), findsOneWidget);
    await tap(tester, find.widgetWithText(PictureChoice, 'Gulay'));
    await tap(tester, find.text('I-save ang ulam'));

    await toTop(tester);
    expect(inCard(Meal.hapunan, 'Dinengdeng'), findsOneWidget);
    final log = (await db.getLogs()).single;
    expect((log.dish, log.meal), (await idOf('Dinengdeng'), Meal.hapunan));

    await tap(tester, inCard(Meal.hapunan, 'May iba pang ulam'));
    // The same dish cannot be added twice.
    await tester.enterText(find.byType(TextField), 'dinengdeng');
    await tester.pumpAndSettle();
    expect(find.text('Nakalista na ang Dinengdeng.'), findsOneWidget);
    expect(find.textContaining('Idagdag ang'), findsNothing);
  });

  testWidgets('favorites come first in the list', (tester) async {
    await open(tester);
    await db.setFavorite(await idOf('Tinolang manok'), true);
    await tap(tester, inCard(Meal.hapunan, 'Pumili ng ulam'));
    expect(
      find.descendant(
        of: find.byType(ListTile).first,
        matching: find.text('Tinolang manok'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows only favorites when choosing a dish', (tester) async {
    await open(tester);
    await tap(tester, inCard(Meal.hapunan, 'Pumili ng ulam'));
    await tap(tester, find.text('Paborito'));
    expect(find.text('Walang ganito sa mga paborito.'), findsOneWidget);
    await db.setFavorite(await idOf('Tinolang manok'), true);
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('Manok · May sabaw'), findsOneWidget);
  });

  testWidgets('saves a meal that was forgotten yesterday', (tester) async {
    await open(tester);
    final yesterday = today.subtract(const Duration(days: 1));
    // Today's dish does not show in yesterday's list.
    await db.addLog(today, Meal.hapunan, await idOf('Pinakbet'));
    // Saving another dish also answers the question about the plan.
    await db.setPlan(yesterday, Meal.hapunan, await idOf('Menudo'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Niluto kahapon'), 100);
    await tap(tester, find.text('Niluto kahapon'));
    expect(find.text('Biyernes, Disyembre 25'), findsOneWidget);
    expect(find.text('Pinakbet'), findsNothing);

    await cook(tester, Meal.hapunan, 'Bulalo');
    expect(inCard(Meal.hapunan, 'Bulalo'), findsOneWidget);
    final log = (await db.getLogs()).singleWhere((l) => l.day == yesterday);
    expect((log.meal, log.dish), (Meal.hapunan, await idOf('Bulalo')));

    await tester.pageBack();
    await tester.pumpAndSettle();
    await toTop(tester);
    expect(find.textContaining('Niluto ba ninyo'), findsNothing);
    expect(inCard(Meal.hapunan, 'Pinakbet'), findsOneWidget);
  });

  testWidgets('removes a wrong dish from yesterday', (tester) async {
    await open(tester, textScale: 2);
    await tester.scrollUntilVisible(find.text('Niluto kahapon'), 100);
    await tap(tester, find.text('Niluto kahapon'));
    await cook(tester, Meal.almusal, 'Tapsilog');
    await tap(tester, find.byTooltip('Baguhin ang Tapsilog'));
    await tap(tester, find.text('Alisin'));
    expect(await db.getLogs(), isEmpty);
    expect(inCard(Meal.almusal, 'Ilista ang niluto'), findsOneWidget);
  });

  testWidgets('shows three others', (tester) async {
    await open(tester);
    tester.view.physicalSize = const Size(360, 1600);
    await tester.pumpAndSettle();
    await tap(tester, inCard(Meal.hapunan, 'Mag-suggest'));
    Set<String> names() => {
      for (final card in tester.widgetList<SuggestionCard>(
        find.byType(SuggestionCard),
      ))
        card.suggestion.dish.name,
    };
    final first = names();
    expect(first, hasLength(3));
    await tap(tester, find.text('Iba naman'));
    expect(names(), hasLength(3));
    expect(names().intersection(first), isEmpty);
  });

  testWidgets('a suggestion says how long ago it was cooked', (tester) async {
    await open(tester);
    // Only these two are left to suggest, one cooked before and one never.
    for (final dish in await db.getDishes()) {
      final keep = {'Bulalo', 'Ginisang munggo'}.contains(dish.name);
      await db.setHidden(dish.id, !keep);
    }
    final day = today.subtract(const Duration(days: 12));
    await db.addLog(day, Meal.hapunan, await idOf('Bulalo'));
    await tester.pumpAndSettle();
    await tap(tester, inCard(Meal.hapunan, 'Mag-suggest'));
    expect(find.byType(SuggestionCard), findsNWidgets(2));
    expect(find.text('12 araw nang hindi niluluto'), findsOneWidget);
    expect(find.textContaining('niluluto'), findsOneWidget);
    expect(find.text('Tokwa o munggo · May sabaw'), findsOneWidget);
    // There are no others to show.
    expect(find.text('Iba naman'), findsNothing);
  });

  testWidgets('a tap on a suggestion chooses it once', (tester) async {
    await open(tester);
    await tap(tester, inCard(Meal.hapunan, 'Mag-suggest'));
    final card = find.byType(SuggestionCard).first;
    final name = tester.widget<SuggestionCard>(card).suggestion.dish.name;
    // Always in reach, also on a small phone.
    expect(find.text('Iba naman').hitTestable(), findsOneWidget);
    await tester.tap(card);
    await tester.pump(const Duration(milliseconds: 50));
    // More taps while the check is drawn, on another dish and on back.
    await tester.tap(find.byType(SuggestionCard).at(1), warnIfMissed: false);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Magandang gabi!').hitTestable(), findsOneWidget);
    expect(inCard(Meal.hapunan, name), findsOneWidget);
    expect((await db.getOpenPlans(today, today)).single.dish.name, name);
  });

  testWidgets('saves leftovers and more than one dish', (tester) async {
    await open(tester);
    await cook(tester, Meal.tanghalian, 'Bulalo');
    await tap(tester, inCard(Meal.tanghalian, 'May iba pang ulam'));
    await tester.enterText(find.byType(TextField), 'bulalo');
    await tester.pumpAndSettle();
    expect(find.text('Walang nahanap'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'menudo');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Tirang ulam lang ito'));
    await tap(tester, find.widgetWithText(ListTile, 'Menudo'));
    final logs = await db.getLogs();
    expect(logs.map((l) => l.leftover), [false, true]);
    expect(inCard(Meal.tanghalian, 'Tirang ulam'), findsOneWidget);

    await tap(tester, find.byTooltip('Baguhin ang Menudo'));
    await tap(tester, find.text('Bagong luto ito'));
    expect((await db.getLogs()).last.leftover, isFalse);
  });

  testWidgets('removes a cooked dish and can undo it', (tester) async {
    await open(tester);
    await cook(tester, Meal.almusal, 'Tapsilog');
    await tap(tester, find.byTooltip('Baguhin ang Tapsilog'));
    await tap(tester, find.text('Alisin'));
    expect(await db.getLogs(), isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await db.getLogs(), hasLength(1));
  });

  testWidgets('points out a dish cooked 3 times in 14 days', (tester) async {
    await open(tester);
    final id = await idOf('Adobong manok');
    Future<void> earlier(int days, {bool leftover = false}) => db.addLog(
      today.subtract(Duration(days: days)),
      Meal.hapunan,
      id,
      leftover: leftover,
    );
    const note = 'Adobong manok na naman? 3 beses na sa 14 araw.';
    // Too old, and a leftover. Neither counts.
    await earlier(14);
    await earlier(3, leftover: true);
    await earlier(13);
    await cook(tester, Meal.tanghalian, 'Adobong manok');
    expect(find.text(note), findsNothing);
    await earlier(5);
    await tester.pumpAndSettle();
    expect(find.text(note), findsOneWidget);
  });

  testWidgets('fits a small phone with very large text', (tester) async {
    await open(tester, textScale: 2);
    await cook(tester, Meal.tanghalian, 'Bulalo');
    // With the saved message still showing, the last card can be used.
    // The drag starts above that message.
    await tester.dragFrom(const Offset(180, 120), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(inCard(Meal.merienda, 'Merienda'));
    await tester.pumpAndSettle();
    await tap(tester, inCard(Meal.merienda, 'Mag-suggest'));
    await tap(tester, find.byType(SuggestionCard).first);
    await showCard(tester, Meal.merienda);
    expect(inCard(Meal.merienda, 'Palitan'), findsOneWidget);
  });
}
