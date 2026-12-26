import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/main.dart';
import 'package:nay_ano_ulam/theme.dart';
import 'package:nay_ano_ulam/widgets/bottom_bar.dart';

void main() {
  late AppDatabase db;

  Future<void> open(WidgetTester tester, Brightness phone) async {
    tester.platformDispatcher.platformBrightnessTestValue = phone;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db.saveSettings(const SettingsCompanion(welcomed: Value(true)));
    final dish = (await db.getDishes()).first;
    await db.addLog(DateTime.utc(2026, 12, 26), Meal.almusal, dish.id);
    await tester.pumpWidget(
      NayAnoUlamApp(database: db, now: () => DateTime(2026, 12, 26, 18)),
    );
    await tester.pumpAndSettle();
  }

  Color background(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(BottomBar))).scaffoldBackgroundColor;

  testWidgets('follows the phone, also while the app is open', (tester) async {
    await open(tester, Brightness.light);
    expect(background(tester), const Color(0xFFF3F6F1));
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(background(tester).computeLuminance(), lessThan(0.02));
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
    expect(
      SystemChrome.latestStyle?.systemNavigationBarIconBrightness,
      Brightness.light,
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('every tab is readable in ${brightness.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, brightness);
      for (final tab in ['Ngayon', 'Plano', 'Mga ulam', 'Report']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      semantics.dispose();
    });

    test('icons and marks stand out in ${brightness.name}', () {
      final colors = buildTheme(brightness).colorScheme;
      double contrast(Color a, Color b) {
        final (x, y) = (a.computeLuminance(), b.computeLuminance());
        return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
      }

      for (final behind in [
        colors.surface,
        colors.surfaceContainerLow,
        colors.primaryContainer,
      ]) {
        expect(contrast(colors.primary, behind), greaterThan(4.5));
        expect(contrast(colors.tertiary, behind), greaterThan(3));
        expect(contrast(colors.onSurface, behind), greaterThan(7));
      }
    });
  }
}
