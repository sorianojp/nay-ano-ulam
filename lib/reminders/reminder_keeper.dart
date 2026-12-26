import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart' show AppLifecycleListener;

import '../data/database.dart';
import '../data/day.dart';
import '../data/phone.dart';
import '../words.dart';
import 'reminders.dart';

/// Keeps the phone's reminders the same as what is saved in the app.
class ReminderKeeper {
  ReminderKeeper(this._database, this._now);

  final AppDatabase _database;
  final DateTime Function() _now;

  late final StreamSubscription<void> _changes;
  late final AppLifecycleListener _lifecycle;
  List<Reminder>? _last;
  AlarmLook? _lastLook;
  bool _couldAlarm = false;
  bool _running = false;
  bool _again = false;
  bool _disposed = false;

  void start() {
    _changes = _database
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            _database.settings,
            _database.mealLogs,
            _database.mealPlans,
            _database.dishes,
          ]),
        )
        .listen((_) => _update());
    // A new day may have started since the app was last open.
    _lifecycle = AppLifecycleListener(onResume: _update);
    _update();
  }

  void dispose() {
    _disposed = true;
    _changes.cancel();
    _lifecycle.dispose();
  }

  /// Runs one at a time, so an older list never replaces a newer one.
  Future<void> _update() async {
    _again = true;
    if (_running) return;
    _running = true;
    while (_again && !_disposed) {
      _again = false;
      try {
        final now = _now();
        final today = dayOf(now);
        final settings = await _database.getSettings();
        final logs = await _database.getLogs();
        final plans = await _database.getOpenPlans(
          today.subtract(const Duration(days: 1)),
          today.add(const Duration(days: reminderDays)),
        );
        final reminders = inLanguage(
          english: settings.english,
          build: () => buildReminders(
            settings: settings,
            logs: logs,
            plans: plans,
            now: now,
          ),
        );
        final look = (english: settings.english, dark: settings.darkMode);
        // The family may have just allowed this in the phone's settings.
        final canRing = await phone.canAlarm();
        if (_disposed ||
            (canRing == _couldAlarm &&
                look == _lastLook &&
                listEquals(reminders, _last))) {
          continue;
        }
        // Forgotten first, so a failure is tried again the next time.
        _last = null;
        await phone.setReminders(reminders, look);
        _last = reminders;
        _lastLook = look;
        _couldAlarm = canRing;
      } catch (_) {
        // Reminders are extra. The app must work without them.
      }
    }
    _running = false;
  }
}
