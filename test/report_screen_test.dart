import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/main.dart';

void main() {
  final today = DateTime.utc(2026, 12, 26);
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
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> cooked(String name, int daysAgo) async {
    final dish = (await db.getDishes()).singleWhere((d) => d.name == name);
    await db.addLog(
      today.subtract(Duration(days: daysAgo)),
      Meal.hapunan,
      dish.id,
    );
  }

  Future<void> openReport(WidgetTester tester) =>
      tap(tester, find.text('Report'));

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      100,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('explains an empty report', (tester) async {
    await open(tester);
    await openReport(tester);
    expect(find.text('Disyembre 2026'), findsOneWidget);
    expect(find.text('Wala pang luto rito'), findsOneWidget);
  });

  testWidgets('goes back month by month', (tester) async {
    await open(tester);
    await cooked('Bulalo', 1);
    await cooked('Bulalo', 12);
    await cooked('Menudo', 40);
    await openReport(tester);
    bool isOn(String tooltip) =>
        tester
            .widget<IconButton>(
              find.ancestor(
                of: find.byTooltip(tooltip),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed !=
        null;
    expect(find.text('2 beses kayong nagluto!'), findsOneWidget);
    expect(find.text('Pinakamadalas: Bulalo, 2 beses.'), findsOneWidget);
    expect(isOn('Susunod na buwan'), isFalse);

    await tap(tester, find.byTooltip('Nakaraang buwan'));
    expect(find.text('Nobyembre 2026'), findsOneWidget);
    expect(find.text('Isang beses kayong nagluto!'), findsOneWidget);
    expect(find.text('Matagal nang hindi niluluto'), findsNothing);
    // Nothing was cooked before November.
    expect(isOn('Nakaraang buwan'), isFalse);

    // Swiping works too.
    await tester.fling(find.byType(ListView), const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Disyembre 2026'), findsOneWidget);
    await scrollTo(tester, find.text('40 araw na'));
    expect(find.text('Matagal nang hindi niluluto'), findsOneWidget);
  });

  testWidgets('a cooked day in the calendar shows its dishes', (tester) async {
    await open(tester);
    await cooked('Bulalo', 1);
    await cooked('Menudo', 1);
    await openReport(tester);
    await tap(tester, find.text('25'));
    expect(find.text('Biyernes, Disyembre 25: Bulalo, Menudo'), findsOneWidget);
    // A day without a dish does nothing. The same day again closes it.
    await tap(tester, find.text('24'));
    expect(find.text('Biyernes, Disyembre 25: Bulalo, Menudo'), findsOneWidget);
    await tap(tester, find.text('25'));
    expect(
      find.text('Pindutin ang araw para makita ang niluto.'),
      findsOneWidget,
    );
  });

  testWidgets('shows 5 dishes first, then all', (tester) async {
    await open(tester);
    const names = [
      'Bulalo',
      'Menudo',
      'Pinakbet',
      'Escabeche',
      'Chopsuey',
      'Mechadong baka', //
    ];
    for (final (i, name) in names.indexed) {
      await cooked(name, i);
      await cooked(name, i + 7);
    }
    await openReport(tester);
    await scrollTo(tester, find.text('Ipakita lahat (6)'));
    expect(find.text('Pinakbet'), findsNothing);
    await tap(tester, find.text('Ipakita lahat (6)'));
    await scrollTo(tester, find.text('Pinakbet'));
    expect(find.text('Paikliin'), findsOneWidget);
  });

  testWidgets('fits a small phone with very large text', (tester) async {
    await open(tester, textScale: 2);
    await cooked('Ginataang kalabasa at sitaw', 0);
    await cooked('Ginisang ampalaya at itlog', 100);
    await tester.pumpAndSettle();
    await openReport(tester);
    await scrollTo(tester, find.text('100 araw na'));
  });
}
