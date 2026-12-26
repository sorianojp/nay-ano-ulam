import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../data/phone.dart';
import '../widgets/ask_sheet.dart';
import '../words.dart';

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
    if (saved) _show(messenger, tr('Na-save ang backup.', 'Backup saved.'));
  } catch (_) {
    _show(
      messenger,
      tr(
        'Hindi na-save ang backup. Subukan ulit.',
        'The backup was not saved. Try again.',
      ),
    );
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
      title: tr('Buksan ang backup?', 'Open this backup?'),
      body: tr(
        'Galing ito noong ${dayLabel(backup.saved)}, ${backup.saved.year}. '
            'May ${backup.dishCount} ulam at ${backup.mealCount} naitalang '
            'kain.\n\nPapalitan nito ang lahat ng laman ng app ngayon.',
        'It is from ${dayLabel(backup.saved)}, ${backup.saved.year}. It '
            'has ${amount(backup.dishCount, 'dish', 'dishes')} and '
            '${amount(backup.mealCount, 'listed meal', 'listed meals')}.\n\nIt '
            'will replace everything in the app now.',
      ),
      answer: (tr('Palitan ang laman', 'Replace everything'), true),
      others: [(tr('Kanselahin', 'Cancel'), false)],
    );
    if (confirmed != true) return false;

    final before = await database.exportBackup(now);
    await database.restoreBackup(backup);
    _show(
      messenger,
      tr('Nabuksan ang backup.', 'Backup opened.'),
      undo: () => database.restoreBackup(
        Backup.parse(before, appVersion: database.schemaVersion),
      ),
    );
    return true;
  } on BackupException catch (e) {
    _show(messenger, switch (e.problem) {
      BackupProblem.notABackup => tr(
        'Hindi ito backup ng Nay, Ano Ulam?',
        'This is not a backup of Nay, Ano Ulam?',
      ),
      BackupProblem.tooNew => tr(
        'Galing ito sa mas bagong app. I-update muna ang app.',
        'This is from a newer app. Update the app first.',
      ),
      BackupProblem.damaged => tr(
        'Sira ang backup. Walang nabago sa app.',
        'The backup is damaged. Nothing changed in the app.',
      ),
    });
  } catch (_) {
    _show(
      messenger,
      tr(
        'Hindi mabuksan ang file. Subukan ulit.',
        'Cannot open the file. Try again.',
      ),
    );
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
