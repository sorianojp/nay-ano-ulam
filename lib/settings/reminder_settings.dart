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
      if (mounted) setState(() => _allowed = allowed);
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
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'Hindi pinayagan ng phone ang paalala. Puwede itong payagan sa '
            'settings ng phone.',
          ),
          persist: false,
          action: SnackBarAction(label: 'Buksan', onPressed: _openPhone),
        ),
      );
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
      title: 'Gaano kaaga bago kumain?',
      body: 'Isama ang oras ng pamamalengke at pagluluto.',
      choices: {
        for (final minutes in _beforeChoices)
          minutes: minutes < 60
              ? ('$minutes', 'minuto')
              : ('${minutes ~/ 60}', 'oras'),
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
          title: const Text('Bago kumain'),
          subtitle: const Text('Para may oras pang magluto'),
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
            '${lengthLabel(remindBefore)} bago kumain',
            'palitan kung gaano kaaga',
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
          title: const Text('Ilista ang niluto'),
          subtitle: const Text('Kung hindi pa nakalista'),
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
            'palitan ang oras',
            () => _changeListTime(listReminder),
          ),
        if (isOn && !_allowed) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              'Naka-off ang notification sa phone, kaya hindi darating ang '
              'paalala.',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextButton(
              onPressed: _openPhone,
              child: const Text('Buksan ang settings ng phone'),
            ),
          ),
        ] else if (isOn)
          Padding(
            padding: const EdgeInsets.fromLTRB(76, 0, 16, 16),
            child: Text(
              'Puwedeng mahuli ang dating nang mga isang oras.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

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
