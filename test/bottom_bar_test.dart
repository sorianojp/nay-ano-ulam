import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/theme.dart';
import 'package:nay_ano_ulam/widgets/bottom_bar.dart';
import 'package:nay_ano_ulam/widgets/line_icon.dart';

void main() {
  late List<int> chosen;

  Future<void> open(
    WidgetTester tester, {
    MediaQueryData phone = const MediaQueryData(size: Size(360, 640)),
    Brightness brightness = Brightness.light,
    int selected = 0,
  }) async {
    tester.view.physicalSize = phone.size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    chosen = [];
    var tab = selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(brightness),
        home: MediaQuery(
          data: phone,
          child: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              extendBody: true,
              bottomNavigationBar: BottomBar(
                selected: tab,
                onSelected: (i) => setState(() => chosen.add(tab = i)),
                tabs: const [
                  (icon: Glyph.plus, label: 'Ngayon'),
                  (icon: Glyph.plus, label: 'Plano'),
                  (icon: Glyph.plus, label: 'Mga ulam'),
                  (icon: Glyph.plus, label: 'Report'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a tap chooses a tab, also the open one', (tester) async {
    await open(tester);
    await tester.tap(find.text('Plano'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plano'));
    await tester.pumpAndSettle();
    // The app then goes back to the top of the tab.
    expect(chosen, [1, 1]);
  });

  testWidgets('screen readers hear four tabs and which is open', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, selected: 1);
    expect(
      tester.getSemantics(find.text('Plano')),
      isSemantics(
        label: 'Plano',
        role: SemanticsRole.tab,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Report')),
      isSemantics(label: 'Report', isSelected: false, hasTapAction: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('does not animate when the phone turns motion off', (
    tester,
  ) async {
    await open(
      tester,
      phone: const MediaQueryData(
        size: Size(360, 640),
        disableAnimations: true,
      ),
    );
    await tester.tap(find.text('Report'));
    await tester.pump();
    expect(chosen, [3]);
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('stays above the phone\'s own buttons', (tester) async {
    await open(
      tester,
      phone: const MediaQueryData(
        size: Size(360, 640),
        padding: EdgeInsets.only(bottom: 48),
        viewPadding: EdgeInsets.only(bottom: 48),
      ),
    );
    expect(tester.getBottomLeft(find.text('Plano')).dy, lessThan(640 - 48));
  });

  for (final brightness in Brightness.values) {
    testWidgets('readable in ${brightness.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, brightness: brightness, selected: 2);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }
}
