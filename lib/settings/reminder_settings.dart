import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../data/meal_times.dart';
import '../data/phone.dart';
import '../widgets/choice_sheet.dart';
import '../widgets/dish_picture.dart';
import '../widgets/line_icon.dart';
import '../widgets/meal_picker.dart';
import 'pick_time.dart';
import '../words.dart';

const _beforeChoices = [30, 60, 120, 180];

/// Turns the daily reminders on and off and changes their times.
class ReminderSettings extends StatefulWidget {
  const ReminderSettings({
    super.key,
    required this.settings,
    required this.onSave,
  });

  final FamilySettings settings;
  final ValueChanged<SettingsCompanion> onSave;

  @override
  State<ReminderSettings> createState() => _ReminderSettingsState();
}

class _ReminderSettingsState extends State<ReminderSettings> {
  late final AppLifecycleListener _lifecycle;
  bool _allowed = true;
  bool _canAlarm = true;

  @override
  void initState() {
    super.initState();
    // The family may come back from the phone's settings.
    _lifecycle = AppLifecycleListener(onResume: _check);
    _check();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    try {
      final allowed = await phone.canRemind();
      final canRing = await phone.canAlarm();
      if (!mounted) return;
      setState(() {
        _allowed = allowed;
        _canAlarm = canRing;
      });
    } catch (_) {
      // Leave it as it was. This is only a hint.
    }
  }

  Future<void> _turnOn(SettingsCompanion changes) async {
    var allowed = false;
    try {
      allowed = await phone.askToRemind();
    } catch (_) {
      // Shown below, the same as a refusal.
    }
    if (!mounted) return;
    setState(() => _allowed = allowed);
    if (allowed) {
      widget.onSave(changes);
      if (changes.remindBefore.present) await _askToAlarm();
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Hindi pinayagan ng phone ang paalala. Puwede itong payagan sa '
                  'settings ng phone.',
              'The phone does not allow reminders. You can allow them in the '
                  'phone settings.',
            ),
          ),
          persist: false,
          action: SnackBarAction(
            label: tr('Buksan', 'Open'),
            onPressed: _openPhone,
          ),
        ),
      );
  }

  /// The alarm also works without this, but it may ring late.
  Future<void> _askToAlarm() async {
    try {
      final canRing = await phone.askToAlarm();
      if (mounted) setState(() => _canAlarm = canRing);
    } catch (_) {
      // The text below the alarm says what to do.
    }
  }

  Future<void> _openPhone() async {
    try {
      await phone.openNotificationSettings();
    } catch (_) {
      // The text beside the button already says where to go.
    }
  }

  Future<void> _changeListTime(int minutes) async {
    final picked = await pickTime(context, minutes);
    if (picked != null && mounted) {
      widget.onSave(SettingsCompanion(listReminder: Value(picked)));
    }
  }

  Future<void> _changeBefore(int minutes) async {
    final picked = await showChoiceSheet(
      context,
      title: tr('Gaano kaaga bago kumain?', 'How long before the meal?'),
      body: tr(
        'Isama ang oras ng pamamalengke at pagluluto.',
        'Include time for shopping and cooking.',
      ),
      choices: {
        for (final minutes in _beforeChoices)
          minutes: minutes < 60
              ? ('$minutes', tr('minuto', 'minutes'))
              : (
                  '${minutes ~/ 60}',
                  minutes == 60 ? tr('oras', 'hour') : tr('oras', 'hours'),
                ),
      },
      chosen: minutes,
    );
    if (picked != null && mounted) {
      widget.onSave(SettingsCompanion(remindBefore: Value(picked)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final FamilySettings(
      :meals,
      :mealTimes,
      :remindBefore,
      :mealReminders,
      :listReminder,
    ) = widget.settings;
    final isOn = remindBefore != null || listReminder != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          secondary: const RowIcon(Glyph.cutlery),
          title: Text(tr('Bago kumain', 'Before meals')),
          subtitle: Text(
            hasAlarm
                ? tr('Tutunog na parang alarm', 'Rings like an alarm')
                : tr('Paalala na may tunog', 'A reminder with a sound'),
          ),
          value: remindBefore != null,
          onChanged: (on) => on
              ? _turnOn(
                  const SettingsCompanion(
                    remindBefore: Value(defaultRemindBefore),
                  ),
                )
              : widget.onSave(
                  const SettingsCompanion(remindBefore: Value(null)),
                ),
        ),
        if (remindBefore != null) ...[
          _buildPill(
            tr(
              '${lengthLabel(remindBefore)} bago kumain',
              '${lengthLabel(remindBefore)} before',
            ),
            tr('palitan kung gaano kaaga', 'change how early'),
            () => _changeBefore(remindBefore),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: MealPicker(
              meals: [
                for (final meal in Meal.values)
                  if (meals.contains(meal)) meal,
              ],
              times: {
                for (final meal in meals)
                  meal: clockLabel(mealTimes[meal]! - remindBefore),
              },
              selected: mealReminders.intersection(meals),
              // Meals that are not planned now keep their choice.
              onChanged: (chosen) => widget.onSave(
                SettingsCompanion(
                  mealReminders: Value({
                    ...mealReminders.difference(meals),
                    ...chosen,
                  }),
                ),
              ),
            ),
          ),
        ],
        const Divider(indent: 76, endIndent: 16),
        SwitchListTile(
          secondary: const RowIcon(Glyph.listed),
          title: Text(tr('Ilista ang niluto', 'List what you cooked')),
          subtitle: Text(
            tr('Kung hindi pa nakalista', 'If it is not listed yet'),
          ),
          value: listReminder != null,
          onChanged: (on) => on
              ? _turnOn(
                  SettingsCompanion(
                    listReminder: Value(widget.settings.firstListTime),
                  ),
                )
              : widget.onSave(
                  const SettingsCompanion(listReminder: Value(null)),
                ),
        ),
        if (listReminder != null)
          _buildPill(
            clockLabel(listReminder),
            tr('palitan ang oras', 'change the time'),
            () => _changeListTime(listReminder),
          ),
        if (isOn && !_allowed)
          ..._buildProblem(
            tr(
              'Naka-off ang notification sa phone, kaya hindi darating ang '
                  'paalala.',
              'Notifications are off on this phone, so reminders will not come.',
            ),
            tr('Buksan ang settings ng phone', 'Open the phone settings'),
            _openPhone,
          )
        else if (remindBefore != null && !_canAlarm)
          ..._buildProblem(
            tr(
              'Puwedeng mahuli ang alarm o hindi lumabas sa buong screen. '
                  'Payagan ito sa settings ng phone.',
              'The alarm may be late or may not fill the screen. Allow it in the '
                  'phone settings.',
            ),
            tr('Payagan ang alarm', 'Allow the alarm'),
            _askToAlarm,
          )
        else if (isOn && !_canAlarm)
          Padding(
            padding: const EdgeInsets.fromLTRB(76, 0, 16, 16),
            child: Text(
              tr(
                'Puwedeng mahuli ang dating nang mga isang oras.',
                'It may come about an hour late.',
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildProblem(
    String text,
    String action,
    VoidCallback onPressed,
  ) => [
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    ),
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: TextButton(onPressed: onPressed, child: Text(action)),
    ),
  ];

  Widget _buildPill(String label, String action, VoidCallback onPressed) =>
      Padding(
        // Below the words, not below the picture.
        padding: const EdgeInsets.fromLTRB(76, 0, 16, 12),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
            onPressed: onPressed,
            icon: const LineIcon(Glyph.clock, size: 18),
            label: Text(label, semanticsLabel: '$label, $action'),
          ),
        ),
      );
}
