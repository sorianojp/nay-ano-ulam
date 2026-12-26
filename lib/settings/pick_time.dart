import 'package:material_ui/material_ui.dart';

import '../words.dart';

/// Opens the clock at [minutes] after midnight. Gives the new time the same
/// way, or null when it was closed.
Future<int?> pickTime(
  BuildContext context,
  int minutes, {
  String? title,
}) async {
  final picked = await showTimePicker(
    context: context,
    // With larger text the buttons would leave a small screen.
    builder: (context, child) =>
        MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child!),
    initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    helpText: title ?? tr('Pumili ng oras', 'Choose a time'),
    hourLabelText: tr('Oras', 'Hour'),
    minuteLabelText: tr('Minuto', 'Minute'),
    errorInvalidText: tr('Walang ganitong oras', 'There is no such time'),
    cancelText: tr('Kanselahin', 'Cancel'),
    confirmText: tr('I-save', 'Save'),
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}
