import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/main.dart';
import 'package:nay_ano_ulam/settings/privacy_screen.dart';
import 'package:nay_ano_ulam/words.dart';

/// Apple does not allow the names of other phones inside the app, and an
/// iPhone has no full-screen alarm.
void main() {
  final iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);
  final wrong = find.textContaining(
    RegExp('android|google play|alarm', caseSensitive: false),
    findRichText: true,
    skipOffstage: false,
  );

  for (final english in [false, true]) {
    final language = english ? 'English' : 'Filipino';

    testWidgets('privacy page in $language', (tester) async {
      // Tall, so that every part is built.
      tester.view.physicalSize = const Size(400, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      isEnglish = english;
      addTearDown(() => isEnglish = false);
      await tester.pumpWidget(const MaterialApp(home: PrivacyScreen()));
      expect(find.textContaining('iCloud'), findsWidgets);
      expect(wrong, findsNothing);
    }, variant: iPhone);

    testWidgets('first-open screens in $language', (tester) async {
      tester.view.physicalSize = const Size(400, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(db.close);
      await db.saveSettings(SettingsCompanion(english: Value(english)));
      await tester.pumpWidget(NayAnoUlamApp(database: db));
      await tester.pumpAndSettle();
      for (var step = 0; step < 3; step++) {
        expect(wrong, findsNothing);
        await tester.tap(find.byType(FilledButton).first);
        await tester.pumpAndSettle();
      }
      expect(
        find.text(english ? 'Yes, remind me' : 'Oo, paalalahanan ako'),
        findsOneWidget,
      );
      expect(wrong, findsNothing);
      await tester.pumpWidget(const SizedBox());
    }, variant: iPhone);
  }
}
