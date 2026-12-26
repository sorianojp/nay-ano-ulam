import 'package:material_ui/material_ui.dart';

/// Opens the clock at [minutes] after midnight. Gives the new time the same
/// way, or null when it was closed.
Future<int?> pickTime(
  BuildContext context,
  int minutes, {
  String title = 'Pumili ng oras',
}) async {
  final picked = await showTimePicker(
    context: context,
    // With larger text the buttons would leave a small screen.
    builder: (context, child) =>
        MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child!),
    initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    helpText: title,
    hourLabelText: 'Oras',
    minuteLabelText: 'Minuto',
    errorInvalidText: 'Walang ganitong oras',
    cancelText: 'Kanselahin',
    confirmText: 'I-save',
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}
