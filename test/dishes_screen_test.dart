import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/main.dart';
import 'package:nay_ano_ulam/widgets/ingredient_filter.dart';
import 'package:nay_ano_ulam/widgets/bottom_bar.dart';

void main() {
  Future<AppDatabase> open(WidgetTester tester, {double textScale = 1}) async {
    // A small phone, so anything that does not fit fails the test.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db.saveSettings(const SettingsCompanion(welcomed: Value(true)));
    await tester.pumpWidget(NayAnoUlamApp(database: db));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mga ulam'));
    await tester.pumpAndSettle();
    return db;
  }

  final nameField = find.widgetWithText(TextField, 'Pangalan ng ulam');

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('shows 60 dishes and searches them', (tester) async {
    await open(tester);
    expect(find.text('60 ulam'), findsOneWidget);
    await search(tester, 'SINIGANG');
    expect(find.text('2 ulam'), findsOneWidget);
    expect(find.text('Sinigang na hipon'), findsOneWidget);
  });

  testWidgets('a search starts at the first result', (tester) async {
    await open(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('60 ulam').hitTestable(), findsNothing);
    // The search box stays on the screen.
    await search(tester, 'manok');
    expect(find.textContaining(' ulam').hitTestable(), findsWidgets);
    expect(find.text('Adobong manok').hitTestable(), findsOneWidget);
  });

  testWidgets('no match offers to clear the filters', (tester) async {
    await open(tester);
    await search(tester, 'pizza');
    expect(find.text('Walang nahanap'), findsOneWidget);
    await tap(tester, find.text('I-clear lahat'));
    expect(find.text('60 ulam'), findsOneWidget);
  });

  testWidgets('clears the search and the icons', (tester) async {
    await open(tester);
    expect(find.text('I-clear'), findsNothing);
    await search(tester, 'manok');
    await tap(tester, find.byTooltip('Burahin ang hinahanap'));
    expect(find.text('60 ulam'), findsOneWidget);

    await tap(tester, find.widgetWithText(PictureChoice, 'Isda'));
    expect(find.text('60 ulam'), findsNothing);
    await tap(tester, find.text('I-clear'));
    expect(find.text('60 ulam'), findsOneWidget);
    expect(find.text('I-clear'), findsNothing);
  });

  testWidgets('marks a favorite', (tester) async {
    await open(tester);
    await search(tester, 'bulalo');
    await tap(tester, find.byTooltip('Gawing paborito ang Bulalo'));
    await search(tester, '');
    await tap(tester, find.text('Paborito'));
    expect(find.text('1 ulam'), findsOneWidget);
    expect(find.text('Bulalo'), findsOneWidget);
  });

  testWidgets('hides a dish, undoes it, and restores it', (tester) async {
    await open(tester);
    Future<void> hide() async {
      await tap(tester, find.widgetWithText(ListTile, 'Bulalo'));
      await tap(tester, find.text('Itago'));
    }

    expect(find.textContaining('Mga nakatagong ulam'), findsNothing);
    await search(tester, 'bulalo');
    await hide();
    expect(find.text('0 ulam'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('1 ulam'), findsOneWidget);

    await hide();
    await tap(tester, find.text('Mga nakatagong ulam (1)'));
    expect(find.text('Bulalo'), findsOneWidget);
    await tap(tester, find.text('Ibalik'));
    expect(find.text('0 ulam'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Mga ulam namin'), findsOneWidget);
    expect(find.text('60 ulam'), findsOneWidget);
  });

  testWidgets('a tap on a dish tells how often it was cooked', (tester) async {
    final db = await open(tester);
    final dishes = await db.getDishes();
    final id = dishes.singleWhere((dish) => dish.name == 'Bulalo').id;
    await search(tester, 'bulalo');
    await tap(tester, find.widgetWithText(ListTile, 'Bulalo'));
    expect(find.text('Wala pang nakalistang pagluluto'), findsOneWidget);
    expect(find.text('Tanghalian, Hapunan'), findsOneWidget);
    // Tapping outside closes it.
    await tester.tapAt(const Offset(180, 40));
    await tester.pumpAndSettle();
    expect(find.text('I-edit'), findsNothing);

    // The newest day is not the last one saved, and leftovers do not count.
    await db.addLog(DateTime.utc(2026, 12, 23), Meal.hapunan, id);
    await db.addLog(DateTime.utc(2026, 12, 2), Meal.hapunan, id);
    await db.addLog(
      DateTime.utc(2026, 12, 24),
      Meal.hapunan,
      id,
      leftover: true,
    );
    await tap(tester, find.widgetWithText(ListTile, 'Bulalo'));
    expect(
      find.text('2 beses nang niluto. Huli noong Miyerkules, Disyembre 23.'),
      findsOneWidget,
    );
  });

  testWidgets('finds dishes by main ingredient', (tester) async {
    final db = await open(tester);
    await tap(tester, find.text('Isda'));
    final fish = (await db.getDishes()).where(
      (dish) => dish.mainIngredient == MainIngredient.isda,
    );
    expect(find.text('${fish.length} ulam'), findsOneWidget);
    expect(find.text('Adobong baboy'), findsNothing);
    // The same tap again shows all.
    await tap(tester, find.text('Isda'));
    expect(find.text('60 ulam'), findsOneWidget);
  });

  testWidgets('a tab keeps its search, and a second tap goes to the top', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Isda'));
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mga ulam'));
    await tester.pumpAndSettle();
    expect(find.text('60 ulam'), findsNothing);

    await tap(tester, find.text('Isda'));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('60 ulam').hitTestable(), findsNothing);
    await tester.tap(find.text('Mga ulam'));
    await tester.pumpAndSettle();
    expect(find.text('60 ulam').hitTestable(), findsOneWidget);
  });

  testWidgets('nothing stays hidden behind the floating bar', (tester) async {
    await open(tester);
    // The page goes on behind the bar, up to the edge of the screen.
    expect(tester.getBottomLeft(find.byType(CustomScrollView)).dy, 640);
    final bar = tester.getTopLeft(find.byType(BottomBar)).dy;

    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, -9000),
      9000,
    );
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(ListTile).last).dy, lessThan(bar));

    // A message is also above the bar.
    await tester.tap(find.byType(ListTile).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Itago'));
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.text('Undo')).dy, lessThan(bar));
  });

  testWidgets('adds a new dish', (tester) async {
    await open(tester);
    await tap(tester, find.text('Bago'));
    await tap(tester, find.text('I-save ang ulam'));
    expect(find.text('Ilagay ang pangalan ng ulam.'), findsOneWidget);
    expect(find.text('Piliin ang pangunahing sangkap.'), findsOneWidget);

    await tester.enterText(nameField, 'Dinengdeng');
    // The page first scrolls back to the field.
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(PictureChoice, 'Gulay'));
    await tap(tester, find.text('I-save ang ulam'));
    expect(find.text('Na-save ang Dinengdeng.'), findsOneWidget);
    expect(find.text('61 ulam'), findsOneWidget);
  });

  testWidgets('explains when the dish is already listed', (tester) async {
    await open(tester);
    await tap(tester, find.text('Bago'));
    await tester.enterText(nameField, 'pinakbet');
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(PictureChoice, 'Gulay'));
    await tap(tester, find.text('I-save ang ulam'));
    expect(find.text('Nasa listahan na ang Pinakbet.'), findsOneWidget);
  });

  testWidgets('edits a dish and warns before losing changes', (tester) async {
    await open(tester);
    await search(tester, 'pinakbet');
    await tap(tester, find.widgetWithText(ListTile, 'Pinakbet'));
    await tap(tester, find.text('I-edit'));
    await tester.enterText(nameField, 'Pakbet ni Lola');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Hindi pa naka-save'), findsOneWidget);
    await tap(tester, find.text('Ituloy ang pag-edit'));
    await tap(tester, find.text('I-save ang ulam'));
    await search(tester, 'lola');
    expect(find.text('Pakbet ni Lola'), findsOneWidget);
  });

  testWidgets('leaving can save or drop the changes', (tester) async {
    await open(tester, textScale: 2);
    Future<void> leave(String name, String answer) async {
      await tap(tester, find.text('Bago'));
      await tester.enterText(nameField, name);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, find.text(answer));
    }

    await leave('Dinengdeng', 'Huwag i-save');
    expect(find.text('60 ulam'), findsOneWidget);

    // Something is still missing, so the form stays open and shows it.
    await leave('Dinengdeng', 'I-save');
    expect(
      find.text('Piliin ang pangunahing sangkap.').hitTestable(),
      findsOneWidget,
    );
    await tap(tester, find.widgetWithText(PictureChoice, 'Gulay'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.text('I-save'));
    expect(find.text('Na-save ang Dinengdeng.'), findsOneWidget);
    expect(find.text('61 ulam'), findsOneWidget);
  });

  testWidgets('a way of cooking can be chosen and taken away', (tester) async {
    await open(tester);
    await tap(tester, find.text('Bago'));
    await tester.enterText(nameField, 'Dinengdeng');
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(PictureChoice, 'Gulay'));
    final prito = find.widgetWithText(PictureChoice, 'Prito');
    bool isChosen() => tester.widget<PictureChoice>(prito).isChosen;
    await tap(tester, prito);
    expect(isChosen(), isTrue);
    await tap(tester, prito);
    expect(isChosen(), isFalse);
    await tap(tester, find.widgetWithText(PictureChoice, 'May sabaw'));
    await tap(tester, find.text('I-save ang ulam'));
    await search(tester, 'dinengdeng');
    expect(find.text('Gulay · May sabaw'), findsOneWidget);
  });

  testWidgets('fits a small phone with very large text', (tester) async {
    await open(tester, textScale: 2);
    expect(find.text('60 ulam'), findsOneWidget);
    await tap(tester, find.byType(ListTile).first);
    await tap(tester, find.text('Itago'));
    await tap(tester, find.text('Bago'));
    expect(find.text('I-save ang ulam'), findsOneWidget);
  });
}
