import 'package:drift/drift.dart';

import '../words.dart';

/// A calendar day with no time. Kept in UTC so that counting days is never
/// off by an hour.
DateTime dayOf(DateTime time) => DateTime.utc(time.year, time.month, time.day);

int daysBetween(DateTime earlier, DateTime later) =>
    later.difference(earlier).inDays;

/// Saves a day as text, such as "2026-12-26".
class DayConverter extends TypeConverter<DateTime, String> {
  const DayConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse('${fromDb}T00:00:00Z');

  @override
  String toSql(DateTime value) => value.toIso8601String().substring(0, 10);
}

const _weekdays = [
  'Lunes', 'Martes', 'Miyerkules', 'Huwebes', 'Biyernes', 'Sabado', 'Linggo', //
];
const _months = [
  'Enero', 'Pebrero', 'Marso', 'Abril', 'Mayo', 'Hunyo', //
  'Hulyo', 'Agosto', 'Setyembre', 'Oktubre', 'Nobyembre', 'Disyembre',
];
const _englishWeekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', //
  'Sunday',
];
const _englishMonths = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

String weekdayLabel(DateTime day) =>
    (isEnglish ? _englishWeekdays : _weekdays)[day.weekday - 1];

String _monthName(DateTime day) =>
    (isEnglish ? _englishMonths : _months)[day.month - 1];

/// The first three letters, such as "Lun".
String shortWeekday(DateTime day) => weekdayLabel(day).substring(0, 3);

String monthLabel(DateTime day) => '${_monthName(day)} ${day.year}';

String dayLabel(DateTime day) =>
    '${weekdayLabel(day)}, ${_monthName(day)} ${day.day}';
