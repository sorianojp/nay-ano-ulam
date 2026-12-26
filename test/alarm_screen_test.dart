import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/reminders/alarm_screen.dart';

void main() {
  const channel = MethodChannel('nay_ano_ulam/alarm_screen');

  for (final scale in [1.0, 2.0]) {
    testWidgets('the alarm shows the meal and stops at ${scale}x', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final sent = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        sent.add(call.method);
        return null;
      });

      // The way Android writes it.
      await tester.pumpWidget(
        AlarmApp(
          route:
              '/?title=Hapunan%20mamaya%3A%20Gata%20%26%20gulay'
              '&body=Kainan%3A%206%3A00%20PM.',
          now: () => DateTime(2026, 12, 26, 16),
        ),
      );
      expect(find.text('4:00 PM'), findsOneWidget);
      expect(find.text('Hapunan mamaya: Gata & gulay'), findsOneWidget);
      expect(find.text('Kainan: 6:00 PM.'), findsOneWidget);

      await tester.tap(find.text('Itigil'));
      await tester.tap(find.text('Buksan ang app'));
      expect(sent, ['stop', 'openApp']);
    });
  }

  testWidgets('the alarm follows the language and the colors', (tester) async {
    Future<Brightness> show(String look) async {
      await tester.pumpWidget(
        AlarmApp(
          key: UniqueKey(),
          route: '/?title=Dinner&body=&$look',
          now: () => DateTime(2026, 12, 26, 16),
        ),
      );
      return Theme.of(tester.element(find.text('Dinner'))).brightness;
    }

    expect(await show('english=true&dark=true'), Brightness.dark);
    expect(find.text('Stop'), findsOneWidget);
    expect(find.text('Open the app'), findsOneWidget);
    // The same as the phone.
    expect(await show('english=false&dark='), Brightness.light);
    expect(find.text('Itigil'), findsOneWidget);
  });
}
