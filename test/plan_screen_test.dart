import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/main.dart';
import 'package:nay_ano_ulam/today/suggest_screen.dart';

void main() {
  // A Saturday, 6 PM.
  final today = DateTime.utc(2026, 12, 26);
  DateTime inDays(int days) => today.add(Duration(days: days));
  late AppDatabase db;

  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    // A small phone, so anything that does not fit fails the test.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db.saveSettings(const SettingsCompanion(welcomed: Value(true)));
    await tester.pumpWidget(
      NayAnoUlamApp(database: db, now: () => DateTime(2026, 12, 26, 18)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plano'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(
    WidgetTester tester,
    Finder finder, {
    double by = 100,
  }) async {
    await tester.scrollUntilVisible(
      finder,
      by,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            ),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  Future<List<PlannedDish>> plans() => db.getOpenPlans(today, inDays(6));

  Future<void> plan(String name, int days, [Meal meal = Meal.hapunan]) async {
    final dish = (await db.getDishes()).singleWhere((d) => d.name == name);
    await db.setPlan(inDays(days), meal, dish.id);
  }

  testWidgets('fills the empty meals and can undo it', (tester) async {
    await open(tester);
    await plan('Bulalo', 2);
    await tester.pumpAndSettle();
    // 25 meals are left this Saturday evening, and one has a dish.
    await tap(tester, find.text('Punan ang buong linggo'));
    expect(find.text('Napunan ang 24 kainan.'), findsOneWidget);
    expect(await plans(), hasLength(25));
    expect(find.text('Punan ang buong linggo'), findsNothing);
    expect(find.text('May ulam na ang buong linggo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await plans()).single.dish.name, 'Bulalo');
  });

  testWidgets('fills only the meals the family plans', (tester) async {
    await open(tester);
    await db.saveSettings(
      const SettingsCompanion(meals: Value({Meal.merienda, Meal.hapunan})),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Punan ang buong linggo'));
    expect(await plans(), hasLength(13));
    expect((await plans()).map((p) => p.plan.meal).toSet(), {
      Meal.merienda, Meal.hapunan, //
    });
  });

  testWidgets('chooses and removes a dish for another day', (tester) async {
    await open(tester);
    final slot = find.byKey(ValueKey((inDays(1), Meal.hapunan)));
    expect(slot, findsNothing);
    await tap(tester, find.byKey(ValueKey(inDays(1))));
    expect(find.text('Bukas, Linggo, Disyembre 27'), findsOneWidget);
    await tap(tester, slot);
    expect(find.text('Para sa hapunan ng Linggo'), findsOneWidget);
    await tap(tester, find.byType(SuggestionCard).first);
    final planned = (await plans()).single;
    expect((planned.plan.day, planned.plan.meal), (inDays(1), Meal.hapunan));

    // Back on the same day.
    await tap(tester, find.byTooltip('Alisin ang ${planned.dish.name}'));
    expect(await plans(), isEmpty);
  });

  testWidgets('swipes from day to day', (tester) async {
    await open(tester);
    Future<void> swipe(double by) async {
      await tester.fling(find.byType(ListView), Offset(by, 0), 1000);
      await tester.pumpAndSettle();
    }

    // There is no day before today.
    await swipe(200);
    expect(find.text('Ngayon, Sabado, Disyembre 26'), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      await swipe(-200);
    }
    expect(find.text('Biyernes, Enero 1'), findsOneWidget);
    await swipe(200);
    expect(find.text('Huwebes, Disyembre 31'), findsOneWidget);
  });

  testWidgets('leaves out meals that are over, unless they have a dish', (
    tester,
  ) async {
    await open(tester);
    Finder row(Meal meal) => find.byKey(ValueKey((today, meal)));
    expect(row(Meal.hapunan), findsOneWidget);
    expect(row(Meal.almusal), findsNothing);
    await plan('Tapsilog', 0, Meal.almusal);
    await tester.pumpAndSettle();
    expect(row(Meal.almusal), findsOneWidget);
    final semantics = tester.ensureSemantics();
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Sabado, Disyembre 26: Tapsilog'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Linggo, Disyembre 27: wala pang ulam'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('open tabs move on to the next day', (tester) async {
    await open(tester);
    expect(find.textContaining('Sabado, Disyembre 26'), findsOneWidget);
    var now = DateTime(2026, 12, 26, 23, 59);
    await tester.pumpWidget(NayAnoUlamApp(database: db, now: () => now));
    await tester.pumpAndSettle();
    now = DateTime(2026, 12, 27, 7);
    // The app was never closed, only another tab was opened.
    await tester.tap(find.text('Ngayon'));
    await tester.pumpAndSettle();
    expect(find.text('Linggo, Disyembre 27'), findsOneWidget);
    await tester.tap(find.text('Plano'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sabado, Disyembre 26'), findsNothing);
    expect(find.textContaining('Linggo, Disyembre 27'), findsOneWidget);
  });

  testWidgets('fits a small phone with very large text', (tester) async {
    await open(tester, textScale: 2);
    await plan('Ginataang kalabasa at sitaw', 0);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(ValueKey(inDays(6))));
    await scrollTo(tester, find.byKey(ValueKey((inDays(6), Meal.hapunan))));
  });
}
