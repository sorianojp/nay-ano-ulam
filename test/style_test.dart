import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/theme.dart';
import 'package:nay_ano_ulam/widgets/amount_bar.dart';
import 'package:nay_ano_ulam/widgets/dish_picture.dart';
import 'package:nay_ano_ulam/widgets/line_icon.dart';

void main() {
  testWidgets('every icon can be drawn', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Wrap(children: [for (final g in Glyph.values) LineIcon(g)]),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(LineIcon).first), const Size(24, 24));
  });

  testWidgets('an icon keeps its size in a larger space', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox.square(dimension: 48, child: LineIcon(Glyph.search)),
      ),
    );
    final drawing = find.descendant(
      of: find.byType(LineIcon),
      matching: find.byType(CustomPaint),
    );
    expect(tester.getSize(drawing), const Size(24, 24));
  });

  test('every meal, main ingredient and way of cooking has its own icon', () {
    final icons = {
      for (final meal in Meal.values) mealIcon(meal),
      for (final item in MainIngredient.values) ingredientIcon(item),
      for (final style in CookingStyle.values) styleIcon(style),
    };
    expect(
      icons,
      hasLength(
        Meal.values.length +
            MainIngredient.values.length +
            CookingStyle.values.length,
      ),
    );
  });

  for (final phone in Brightness.values) {
    test('ingredient icons stand out in ${phone.name}', () {
      for (final item in MainIngredient.values) {
        final (:behind, :icon) = ingredientColors(item, phone);
        final (a, b) = (behind.computeLuminance(), icon.computeLuminance());
        final contrast = a > b
            ? (a + 0.05) / (b + 0.05)
            : (b + 0.05) / (a + 0.05);
        expect(contrast, greaterThan(4.5), reason: item.label);
      }
    });
  }

  test('every text uses the app\'s font', () {
    final listed = File('pubspec.yaml').readAsStringSync();
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final file = 'fonts/$appFont-$weight.ttf';
      expect(File(file).existsSync(), isTrue, reason: file);
      expect(listed, contains(file));
    }
    for (final brightness in Brightness.values) {
      final theme = buildTheme(brightness);
      final TextTheme(
        :headlineMedium,
        :headlineSmall,
        :titleLarge,
        :titleMedium,
        :bodyLarge,
        :bodyMedium,
        :bodySmall,
        :labelLarge,
        :labelMedium,
      ) = theme.textTheme;
      for (final style in [
        headlineMedium,
        headlineSmall,
        titleLarge,
        titleMedium,
        bodyLarge,
        bodyMedium,
        bodySmall,
        labelLarge,
        labelMedium,
        theme.appBarTheme.titleTextStyle,
        theme.listTileTheme.titleTextStyle,
        theme.filledButtonTheme.style?.textStyle?.resolve({}),
        theme.textButtonTheme.style?.textStyle?.resolve({}),
      ]) {
        expect(style?.fontFamily, appFont);
      }
    }
  });

  test('no button is see-through', () {
    for (final brightness in Brightness.values) {
      final theme = buildTheme(brightness);
      for (final style in [
        theme.textButtonTheme.style,
        theme.outlinedButtonTheme.style,
        theme.timePickerTheme.confirmButtonStyle,
      ]) {
        expect(style?.backgroundColor?.resolve({})?.a, 1);
      }
    }
  });

  // A style without a size falls back to 14, so a title given one directly
  // would come out small.
  test('every title has its own size', () {
    for (final theme in [
      buildTheme(Brightness.light),
      buildTheme(Brightness.dark),
    ]) {
      expect(theme.textTheme.headlineMedium?.fontSize, greaterThan(24));
      expect(theme.textTheme.titleLarge?.fontSize, greaterThan(18));
    }
  });

  testWidgets('the bar is as long as the amount', (tester) async {
    Future<double> lengthOf(double part) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: SizedBox(width: 200, child: AmountBar(part))),
        ),
      );
      await tester.pumpAndSettle();
      return tester
          .getSize(
            find.descendant(
              of: find.byType(FractionallySizedBox),
              matching: find.byType(Container),
            ),
          )
          .width;
    }

    expect(await lengthOf(0.25), 50);
    expect(await lengthOf(1), 200);
    expect(await lengthOf(0), 0);
  });
}
