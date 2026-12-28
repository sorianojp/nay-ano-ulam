import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/phone.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const notifications = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  const alarms = MethodChannel('nay_ano_ulam/alarms');
  late List<MethodCall> calls;
  late bool onTime;
  late bool fillsScreen;
  late bool allowed;

  setUp(() {
    calls = [];
    onTime = true;
    fillsScreen = true;
    allowed = false;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    for (final channel in [notifications, alarms]) {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return switch (call.method) {
          'initialize' => true,
          'canScheduleExactNotifications' => onTime,
          'canFillScreen' => fillsScreen,
          'checkPermissions' => {'isEnabled': allowed},
          'requestPermissions' => allowed,
          'getActiveNotifications' => [
            {'id': 9000, 'channelId': 'alarm'},
            {'id': 9, 'channelId': 'paalala'},
          ],
          _ => null,
        };
      });
    }
  });
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger
      ..setMockMethodCallHandler(notifications, null)
      ..setMockMethodCallHandler(alarms, null);
  });

  Iterable<Object?> sent(String method) => [
    for (final call in calls)
      if (call.method == method) call.arguments,
  ];

  final time = DateTime.now().add(const Duration(hours: 1));
  var look = (english: false, dark: null as bool?);
  Future<void> send() => const Phone().setReminders([
    (id: 1, time: time, title: 'Hapunan', body: 'Kainan', alarm: true),
    (id: 9, time: time, title: 'Ilista', body: null, alarm: false),
  ], look);

  test('alarms ring by themselves, and the rest are notifications', () async {
    await send();
    expect(sent('set').single, {
      'alarms': [
        {
          'id': 1,
          'time': time.millisecondsSinceEpoch,
          'title': 'Hapunan',
          'body': 'Kainan',
        },
      ],
      'english': false,
      'dark': null,
      'channel': 'Alarm bago kumain',
      'stop': 'Itigil',
    });
    final quiet = sent('zonedSchedule').single! as Map;
    expect(quiet['id'], 9);
    expect(
      (quiet['platformSpecifics'] as Map)['scheduleMode'],
      'exactAllowWhileIdle',
    );
  });

  test('the alarm gets the language and the colors of the app', () async {
    look = (english: true, dark: true);
    await send();
    expect(sent('set').single, containsPair('english', true));
    expect(sent('set').single, containsPair('dark', true));
    expect(sent('set').single, containsPair('stop', 'Stop'));
  });

  test('an alarm that is ringing is not stopped', () async {
    await send();
    expect(sent('cancelAll'), isEmpty);
    expect((sent('cancel').single! as Map)['id'], 9);
  });

  test('without the permission nothing is set at an exact time', () async {
    onTime = false;
    await send();
    final quiet = sent('zonedSchedule').single! as Map;
    expect(
      (quiet['platformSpecifics'] as Map)['scheduleMode'],
      'inexactAllowWhileIdle',
    );
  });

  test('an alarm needs both permissions', () async {
    expect(await const Phone().canAlarm(), isTrue);
    fillsScreen = false;
    expect(await const Phone().canAlarm(), isFalse);
    fillsScreen = true;
    onTime = false;
    expect(await const Phone().askToAlarm(), isFalse);
    expect(sent('requestExactAlarmsPermission'), hasLength(1));
    expect(sent('requestFullScreenIntentPermission'), hasLength(1));
  });

  group('on an iPhone', () {
    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      IOSFlutterLocalNotificationsPlugin.registerWith();
    });

    test('every reminder is a normal notification', () async {
      await send();
      expect(
        [for (final call in sent('zonedSchedule')) (call! as Map)['id']],
        [1, 9],
      );
      expect(sent('set'), isEmpty);
    });

    test('there is nothing to allow for an alarm', () async {
      expect(await const Phone().canAlarm(), isTrue);
      expect(await const Phone().askToAlarm(), isTrue);
      expect(calls, isEmpty);
    });

    test('the app does not ask for anything when it opens', () async {
      await send();
      final asked = sent('initialize').single! as Map;
      expect(asked['requestAlertPermission'], isFalse);
      expect(asked['requestSoundPermission'], isFalse);
    });

    test('knows when notifications are allowed', () async {
      expect(await const Phone().canRemind(), isFalse);
      expect(await const Phone().askToRemind(), isFalse);
      allowed = true;
      expect(await const Phone().canRemind(), isTrue);
      expect(await const Phone().askToRemind(), isTrue);
    });
  });
}
