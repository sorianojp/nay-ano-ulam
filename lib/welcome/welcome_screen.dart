import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../data/meal_times.dart';
import '../data/phone.dart';
import '../dishes/favorite_picker.dart';
import '../settings/backup_actions.dart';
import '../settings/meal_settings.dart';
import '../today/today_cards.dart';
import '../widgets/amount_bar.dart';
import '../widgets/dish_picture.dart';
import '../widgets/group.dart';
import '../widgets/line_icon.dart';
import '../widgets/meal_picker.dart';
import '../widgets/pot.dart';
import '../words.dart';

enum _Step { hello, meals, favorites, reminders }

/// The first-open screens. The pot says hello, then asks three short questions.
/// Each one can be left as it is.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.database,
    required this.now,
    required this.settings,
  });

  final AppDatabase database;
  final DateTime Function() now;
  final FamilySettings settings;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  _Step _step = _Step.hello;
  Set<int>? _favorites;
  late Set<Meal> _reminders = widget.settings.mealReminders;
  bool _saving = false;

  /// Planned meals to be reminded of. All of them, when the chosen ones were
  /// turned off since.
  Set<Meal> get _remindedMeals {
    final meals = widget.settings.meals;
    final chosen = _reminders.intersection(meals);
    return chosen.isEmpty ? meals : chosen;
  }

  void _go(int steps) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _step = _Step.values[_step.index + steps]);
  }

  /// The app opens by itself once this is saved.
  Future<void> _finish({required bool remind}) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    var allowed = false;
    if (remind) {
      try {
        allowed = await phone.askToRemind();
        // The alarm also works without this, but it may ring late.
        if (allowed) await phone.askToAlarm();
      } catch (_) {
        // Said below, the same as a refusal.
      }
    }
    try {
      await widget.database.finishWelcome(
        _favorites ?? const {},
        reminders: allowed ? {..._reminders, ..._remindedMeals} : null,
      );
      if (remind && !allowed) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              hasAlarm
                  ? tr(
                      'Naka-off pa ang alarm. Puwede itong buksan sa Settings.',
                      'The alarm is still off. You can turn it on in Settings.',
                    )
                  : tr(
                      'Naka-off pa ang paalala. Puwede itong buksan sa '
                          'Settings.',
                      'Reminders are still off. You can turn them on in '
                          'Settings.',
                    ),
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr('Hindi na-save. Subukan ulit.', 'Not saved. Try again.'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == _Step.hello,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _go(-1);
      },
      child: Scaffold(
        appBar: _step == _Step.hello ? null : _buildProgress(),
        // Here a message never covers the buttons.
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: _buildButtons(),
            ),
          ),
        ),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 250),
            child: ListView(
              // Each step starts at the top.
              key: ValueKey(_step),
              primary: false,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: switch (_step) {
                _Step.hello => _buildHello(),
                _Step.meals => _buildMeals(),
                _Step.favorites => _buildFavorites(),
                _Step.reminders => _buildReminders(),
              },
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildProgress() {
    final questions = _Step.values.length - 1;
    return AppBar(
      leading: BackButton(onPressed: _saving ? null : () => _go(-1)),
      titleSpacing: 8,
      title: Semantics(
        label: tr(
          'Hakbang ${_step.index} ng $questions',
          'Step ${_step.index} of $questions',
        ),
        child: Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Row(
            spacing: 6,
            children: [
              for (var i = 1; i <= questions; i++)
                Expanded(child: AmountBar(i <= _step.index ? 1 : 0, height: 6)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildButtons() {
    final favorites = _favorites;
    return switch (_step) {
      _Step.hello => [
        FilledButton(
          onPressed: () => _go(1),
          child: Text(tr('Magsimula', 'Start')),
        ),
        _buildSecond(
          tr('May backup na ako', 'I have a backup'),
          () => openBackup(context, widget.database, widget.now()),
        ),
      ],
      _Step.meals => [
        FilledButton(
          onPressed: () => _go(1),
          child: Text(tr('Susunod', 'Next')),
        ),
      ],
      _Step.favorites => [
        FilledButton(
          onPressed: favorites == null ? null : () => _go(1),
          child: Text(
            favorites == null || favorites.isEmpty
                ? tr('Laktawan muna', 'Skip for now')
                : tr(
                    'Susunod (${favorites.length} paborito)',
                    'Next (${amount(favorites.length, 'favorite', 'favorites')})',
                  ),
          ),
        ),
      ],
      _Step.reminders => [
        FilledButton(
          onPressed: _saving ? null : () => _finish(remind: true),
          child: Text(
            hasAlarm
                ? tr('Oo, mag-alarm', 'Yes, ring an alarm')
                : tr('Oo, paalalahanan ako', 'Yes, remind me'),
          ),
        ),
        _buildSecond(
          tr('Huwag muna', 'Not now'),
          _saving ? null : () => _finish(remind: false),
        ),
      ],
    };
  }

  Widget _buildSecond(String label, VoidCallback? onPressed) => TextButton(
    style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    onPressed: onPressed,
    child: Text(label),
  );

  List<Widget> _buildHello() {
    final text = Theme.of(context).textTheme;
    // On a short phone the list must still show above the buttons.
    final isShort = MediaQuery.sizeOf(context).height < 700;
    return [
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton.icon(
          onPressed: () => widget.database.saveSettings(
            SettingsCompanion(english: Value(!isEnglish)),
          ),
          icon: const LineIcon(Glyph.globe, size: 18),
          label: Text(tr('English', 'Filipino')),
        ),
      ),
      SizedBox(height: isShort ? 0 : 16),
      Center(child: Pot(size: isShort ? 96 : 144, happy: true)),
      SizedBox(height: isShort ? 8 : 20),
      // Large text makes the name smaller, so it stays on one line.
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text('Nay, Ano Ulam?', style: text.headlineMedium),
      ),
      const SizedBox(height: 6),
      Text(
        tr(
          'Tutulungan ko kayong pumili ng ulam araw-araw.',
          'I will help you choose your ulam every day.',
        ),
        textAlign: TextAlign.center,
        style: text.bodyLarge,
      ),
      SizedBox(height: isShort ? 16 : 32),
      Group(
        children: [
          for (final (icon, title, body) in [
            (
              Glyph.bowl,
              tr('Mag-suggest ng ulam', 'Get ulam ideas'),
              tr('3 ideya sa bawat kainan', '3 ideas for each meal'),
            ),
            (
              Glyph.ballot,
              tr('Magbotohan', 'Let the family vote'),
              tr(
                'Itanong sa group chat ng pamilya',
                'Ask in the family group chat',
              ),
            ),
            (
              Glyph.listed,
              tr('Tandaan ang niluto', 'Remember what you cooked'),
              tr('Para hindi paulit-ulit', 'So meals do not repeat'),
            ),
          ])
            ListTile(
              leading: SoftIcon(icon, size: 44),
              title: Text(title),
              subtitle: Text(body),
            ),
        ],
      ),
    ];
  }

  List<Widget> _buildMeals() => [
    TipCard((
      title: tr(
        'Anong kainan ang pinaplano ninyo?',
        'Which meals do you plan?',
      ),
      body: tr('Pindutin ang oras para palitan.', 'Tap a time to change it.'),
      happy: false,
    )),
    const SizedBox(height: 12),
    MealSettings(
      settings: widget.settings,
      onSave: widget.database.saveSettings,
    ),
  ];

  List<Widget> _buildFavorites() => [
    TipCard((
      title: tr('Ano ang mga paborito ninyo?', 'What are your favorites?'),
      body: tr(
        'Mas madalas ko silang isa-suggest.',
        'I will suggest them more often.',
      ),
      happy: _favorites?.isNotEmpty ?? false,
    )),
    FavoritePicker(
      database: widget.database,
      meals: widget.settings.meals,
      chosen: _favorites,
      onChanged: (chosen) => setState(() => _favorites = chosen),
    ),
  ];

  List<Widget> _buildReminders() {
    final theme = Theme.of(context);
    final FamilySettings(:meals, :mealTimes) = widget.settings;
    return [
      TipCard((
        title: hasAlarm
            ? tr('Gusto ninyo ng alarm?', 'Do you want an alarm?')
            : tr('Gusto ninyo ng paalala?', 'Do you want reminders?'),
        body: tr(
          '${lengthLabel(defaultRemindBefore)} bago kumain, para may oras '
              'pang magluto.',
          '${lengthLabel(defaultRemindBefore)} before meals, so there is '
              'time to cook.',
        ),
        happy: false,
      )),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: MealPicker(
            meals: [
              for (final meal in Meal.values)
                if (meals.contains(meal)) meal,
            ],
            times: {
              for (final meal in meals)
                meal: clockLabel(mealTimes[meal]! - defaultRemindBefore),
            },
            selected: _remindedMeals,
            onChanged: (chosen) => setState(
              () => _reminders = {..._reminders.difference(meals), ...chosen},
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        hasAlarm
            ? tr(
                'Kung magbukas ang settings ng phone, i-on ang alarm at bumalik '
                    'dito. Mapapalitan ang lahat ng ito sa Settings.',
                'If the phone settings open, turn on the alarm and come back '
                    'here. You can change all of this in Settings.',
              )
            : tr(
                'Mapapalitan ang lahat ng ito sa Settings.',
                'You can change all of this in Settings.',
              ),
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    ];
  }
}
