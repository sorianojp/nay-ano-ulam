import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../data/phone.dart';
import '../widgets/ask_sheet.dart';

Future<void> saveBackup(
  BuildContext context,
  AppDatabase database,
  DateTime now,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final day = const DayConverter().toSql(dayOf(now));
  try {
    final saved = await phone.saveFile(
      'nay-ano-ulam-$day.json',
      await database.exportBackup(now),
    );
    if (saved) _show(messenger, 'Na-save ang backup.');
  } catch (_) {
    _show(messenger, 'Hindi na-save ang backup. Subukan ulit.');
  }
}

/// Lets the family choose a backup and loads it after they confirm. True when
/// it was loaded.
Future<bool> openBackup(
  BuildContext context,
  AppDatabase database,
  DateTime now,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final text = await phone.openFile();
    if (text == null || !context.mounted) return false;
    final backup = Backup.parse(text, appVersion: database.schemaVersion);
    final confirmed = await askSheet(
      context,
      title: 'Buksan ang backup?',
      body:
          'Galing ito noong ${dayLabel(backup.saved)}, ${backup.saved.year}. '
          'May ${backup.dishCount} ulam at ${backup.mealCount} naitalang '
          'kain.\n\nPapalitan nito ang lahat ng laman ng app ngayon.',
      answer: ('Palitan ang laman', true),
      others: [('Kanselahin', false)],
    );
    if (confirmed != true) return false;

    final before = await database.exportBackup(now);
    await database.restoreBackup(backup);
    _show(
      messenger,
      'Nabuksan ang backup.',
      undo: () => database.restoreBackup(
        Backup.parse(before, appVersion: database.schemaVersion),
      ),
    );
    return true;
  } on BackupException catch (e) {
    _show(messenger, switch (e.problem) {
      BackupProblem.notABackup => 'Hindi ito backup ng Nay, Ano Ulam?',
      BackupProblem.tooNew =>
        'Galing ito sa mas bagong app. I-update muna ang app.',
      BackupProblem.damaged => 'Sira ang backup. Walang nabago sa app.',
    });
  } catch (_) {
    _show(messenger, 'Hindi mabuksan ang file. Subukan ulit.');
  }
  return false;
}

void _show(
  ScaffoldMessengerState messenger,
  String text, {
  VoidCallback? undo,
}) {
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        persist: false,
        action: undo == null
            ? null
            : SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );
}
