import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/timezone.dart' as tz;

import '../reminders/reminders.dart';
import 'database.dart';

final _notifications = FlutterLocalNotificationsPlugin();
final _reminderTaps = StreamController<void>.broadcast();

/// Things the phone does outside the app.
class Phone {
  const Phone();

  Future<void> shareText(String text) =>
      SharePlus.instance.share(ShareParams(text: text));

  /// Asks where to save the file. False when the family cancels.
  Future<bool> saveFile(String name, String text) async {
    final saved = await FilePicker.saveFile(
      fileName: name,
      bytes: utf8.encode(text),
      mimeType: 'application/json',
    );
    return saved != null;
  }

  /// Lets the family choose a file. Null when they cancel.
  Future<String?> openFile() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    // A backup is small. Do not load a video by mistake.
    if ((await file.length() ?? 0) > 20 * 1024 * 1024) {
      throw const BackupException(BackupProblem.notABackup);
    }
    return utf8.decode(await file.readAsBytes(), allowMalformed: true);
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _notifications.resolvePlatformSpecificImplementation();

  /// Fires when the family taps a reminder while the app is open.
  Stream<void> get reminderTaps => _reminderTaps.stream;

  /// False when the phone blocks this app's notifications.
  Future<bool> canRemind() async =>
      await _android?.areNotificationsEnabled() ?? false;

  /// Asks to show notifications. After two refusals the phone stops asking and
  /// this is always false.
  Future<bool> askToRemind() async =>
      await _android?.requestNotificationsPermission() ?? false;

  Future<void> openNotificationSettings() async {
    await _android?.openAppNotificationSettings();
  }

  /// Replaces every reminder that has not been shown yet.
  Future<void> setReminders(List<Reminder> reminders) async {
    await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (_) => _reminderTaps.add(null),
    );
    await _notifications.cancelAll();
    for (final (:id, :time, :title, :body) in reminders) {
      await _notifications.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(time, tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('paalala', 'Paalala'),
        ),
        // Exact times need an extra permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}

/// Tests replace this, because they have no share menu, file screen or
/// notifications.
Phone phone = const Phone();
