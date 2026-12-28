import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/timezone.dart' as tz;

import '../reminders/reminders.dart';
import 'database.dart';

final _notifications = FlutterLocalNotificationsPlugin();
final _reminderTaps = StreamController<void>.broadcast();

/// The channel in MealAlarms.kt, which rings the alarms.
const _alarmChannel = 'alarm';
const _alarms = MethodChannel('nay_ano_ulam/alarms');

/// Only Android can ring an alarm on the whole screen. An iPhone shows every
/// reminder as a normal notification with a sound.
bool get hasAlarm => defaultTargetPlatform == TargetPlatform.android;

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

  /// Null on Android.
  IOSFlutterLocalNotificationsPlugin? get _iPhone =>
      _notifications.resolvePlatformSpecificImplementation();

  /// Fires when the family taps a reminder while the app is open.
  Stream<void> get reminderTaps => _reminderTaps.stream;

  /// False when the phone blocks this app's notifications.
  Future<bool> canRemind() async => hasAlarm
      ? await _android?.areNotificationsEnabled() ?? false
      : (await _iPhone?.checkPermissions())?.isEnabled ?? false;

  /// Asks to show notifications. After two refusals the phone stops asking and
  /// this is always false.
  Future<bool> askToRemind() async => hasAlarm
      ? await _android?.requestNotificationsPermission() ?? false
      : await _iPhone?.requestPermissions(alert: true, sound: true) ?? false;

  Future<bool> _canBeOnTime() async =>
      await _android?.canScheduleExactNotifications() ?? false;

  /// False when an alarm may ring late, or cannot open on a locked phone.
  /// Always true on an iPhone, where there is nothing more to allow.
  Future<bool> canAlarm() async =>
      !hasAlarm ||
      await _canBeOnTime() &&
          (await _alarms.invokeMethod<bool>('canFillScreen') ?? false);

  /// Opens the phone's own screens for what is not allowed yet.
  Future<bool> askToAlarm() async {
    await _android?.requestExactAlarmsPermission();
    await _android?.requestFullScreenIntentPermission();
    return canAlarm();
  }

  Future<void> openNotificationSettings() async {
    await _android?.openAppNotificationSettings();
    await _iPhone?.openAppNotificationSettings();
  }

  /// Replaces every reminder that has not been shown yet.
  Future<void> setReminders(List<Reminder> reminders, AlarmLook look) async {
    String say(String filipino, String english) =>
        look.english ? english : filipino;
    await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // The app asks when the family turns reminders on, not when it opens.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => _reminderTaps.add(null),
    );
    await _notifications.cancelAllPendingNotifications();
    for (final shown in await _notifications.getActiveNotifications()) {
      // Opening the app does not stop an alarm that is ringing.
      if (shown.channelId != _alarmChannel) {
        await _notifications.cancel(id: shown.id!);
      }
    }
    final onTime = await _canBeOnTime();
    for (final (:id, :time, :title, :body, :alarm) in reminders) {
      if (alarm && hasAlarm) continue;
      await _notifications.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(time, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'paalala',
            say('Paalala', 'Reminders'),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: onTime
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
    if (!hasAlarm) return;
    await _alarms.invokeMethod<void>('set', {
      'alarms': [
        for (final (:id, :time, :title, :body, :alarm) in reminders)
          if (alarm)
            {
              'id': id,
              'time': time.millisecondsSinceEpoch,
              'title': title,
              'body': body,
            },
      ],
      'english': look.english,
      'dark': look.dark,
      'channel': say('Alarm bago kumain', 'Alarm before meals'),
      'stop': say('Itigil', 'Stop'),
    });
  }
}

/// Tests replace this, because they have no share menu, file screen or
/// notifications.
Phone phone = const Phone();
