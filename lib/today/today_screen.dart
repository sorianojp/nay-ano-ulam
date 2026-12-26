import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';
import '../data/meal_times.dart';
import '../dishes/dish_form_screen.dart';
import '../settings/settings_screen.dart';
import '../vote/vote_screen.dart';
import '../widgets/bar_title.dart';
import '../widgets/dish_picture.dart';
import '../widgets/empty_message.dart';
import '../widgets/group.dart';
import '../widgets/inset.dart';
import '../widgets/line_icon.dart';
import '../widgets/section_title.dart';
import 'cooking_log.dart';
import 'dish_picker_screen.dart';
import 'suggest_screen.dart';
import 'tip.dart';
import 'today_cards.dart';
import 'yesterday_screen.dart';
import '../words.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.database,
    required this.now,
    required this.settings,
    required this.onReport,
  });

  final AppDatabase database;
  final DateTime Function() now;
  final FamilySettings settings;

  /// Opens the report.
  final VoidCallback onReport;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> with CookingLog {
  @override
  AppDatabase get database => widget.database;

  late final AppLifecycleListener _lifecycle;
  late DateTime _now;
  late DateTime _today;
  late Stream<List<LoggedDish>> _logs;
  late Stream<List<PlannedDish>> _plans;
  late Stream<List<VoteChoice>> _votes;

  /// Meals for other times of the day that the family opened.
  final _opened = <Meal>{};

  @override
  void initState() {
    super.initState();
    _now = widget.now();
    _loadDay(dayOf(_now));
    // The app may stay open in the background until the next day.
    _lifecycle = AppLifecycleListener(onResume: () => setState(_refreshTime));
  }

  /// Also when the family comes back from another tab.
  @override
  void didUpdateWidget(TodayScreen old) {
    super.didUpdateWidget(old);
    _refreshTime();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _loadDay(DateTime day) {
    _today = day;
    _opened.clear();
    _logs = widget.database.watchLogs(
      since: day.subtract(const Duration(days: repeatDays - 1)),
    );
    _plans = widget.database.watchOpenPlans(_yesterday, day);
    _votes = widget.database.watchVotes(day, day);
  }

  void _refreshTime() {
    _now = widget.now();
    final day = dayOf(_now);
    if (day != _today) _loadDay(day);
  }

  DateTime get _yesterday => _today.subtract(const Duration(days: 1));

  Future<void> _suggest(Meal meal) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => SuggestScreen(
        database: widget.database,
        meal: meal,
        day: _today,
        today: _today,
      ),
    ),
  );

  /// For the family that already knows what to cook.
  Future<void> _pickPlan(Meal meal) async {
    final day = _today;
    final picked = await Navigator.of(context).push<PickedDish>(
      MaterialPageRoute(
        builder: (_) => DishPickerScreen(
          database: widget.database,
          meal: meal,
          title: tr('Pumili ng ulam', 'Choose a dish'),
        ),
      ),
    );
    if (picked != null) {
      await widget.database.setPlan(day, meal, picked.dish.id);
    }
  }

  Future<void> _openVote(Meal meal) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => VoteScreen(
        database: widget.database,
        meal: meal,
        day: _today,
        today: _today,
      ),
    ),
  );

  Future<void> _addDish() async {
    final saved = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => DishFormScreen(database: widget.database),
      ),
    );
    if (saved == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(tr('Na-save ang $saved.', 'Saved $saved.'))),
      );
  }

  Future<void> _openSettings() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) =>
          SettingsScreen(database: widget.database, now: widget.now),
    ),
  );

  Future<void> _openYesterday() => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => YesterdayScreen(
        database: widget.database,
        day: _yesterday,
        meals: widget.settings.meals,
      ),
    ),
  );

  /// The family forgot to say if yesterday's plan was cooked.
  Future<void> _answerYesterday(
    PlannedDish item, {
    required bool cooked,
  }) async {
    final MealPlan(:day, :meal, :dish) = item.plan;
    if (cooked) {
      final id = await widget.database.addLog(day, meal, dish);
      showSaved(
        tr(
          'Kahapon: ${item.dish.name}. Na-save na.',
          'Yesterday: ${item.dish.name}. Saved.',
        ),
        undo: () => widget.database.removeLog(id),
      );
    } else {
      await widget.database.removePlans([item.plan]);
      showSaved(
        tr(
          'Hindi ibibilang ang ${item.dish.name}.',
          '${item.dish.name} will not be counted.',
        ),
        undo: () => widget.database.addPlans([item.plan]),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: 1.34)
            .scale(68),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dayLabel(_today),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            BarTitle(_greeting(_now.hour)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const LineIcon(Glyph.gear),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: StreamBuilder(
        stream: _plans,
        builder: (context, plans) => StreamBuilder(
          stream: _votes,
          builder: (context, votes) => StreamBuilder(
            stream: _logs,
            builder: (context, logs) {
              if (plans.hasError || votes.hasError || logs.hasError) {
                return EmptyMessage(
                  title: tr(
                    'Hindi mabuksan ang araw na ito',
                    'Cannot open this day',
                  ),
                  body: tr(
                    'Isara ang app at buksan ulit.',
                    'Close the app and open it again.',
                  ),
                );
              }
              if (!plans.hasData || !votes.hasData || !logs.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return _buildMeals(plans.data!, votes.data!, logs.data!);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMeals(
    List<PlannedDish> plans,
    List<VoteChoice> votes,
    List<LoggedDish> logs,
  ) {
    final planned = {
      for (final item in plans)
        if (item.plan.day == _today) item.plan.meal: item.dish,
    };
    // A meal with a dish is always shown, even when it is off in Settings.
    final meals = {
      ...widget.settings.meals,
      ...planned.keys,
      for (final item in logs)
        if (item.log.day == _today) item.log.meal,
    };
    final timesCooked = <int, int>{};
    for (final item in logs) {
      if (!item.log.leftover) {
        timesCooked.update(item.dish.id, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final current = widget.settings.mealAt(_now);
    Widget card(Meal meal) => _buildCard(
      meal,
      planned[meal],
      [
        for (final choice in votes)
          if (choice.vote.meal == meal) choice,
      ],
      [
        for (final item in logs)
          if (item.log.day == _today && item.log.meal == meal) item,
      ],
      timesCooked,
    );
    return ListView(
      // Room to scroll the last card clear of the "saved" message, which gets
      // taller with larger text.
      padding: EdgeInsets.only(
        top: 4,
        bottom:
            MediaQuery.paddingOf(context).bottom +
            MediaQuery.textScalerOf(context).scale(96),
      ),
      children: [
        Inset(
          child: TipCard(
            tipFor(
              meal: current,
              plan: planned[current],
              hasVote: votes.any((choice) => choice.vote.meal == current),
              logs: logs,
              today: _today,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // The meal for this time of day comes first, so nobody has to scroll
        // to it.
        Inset(child: card(current)),
        const SizedBox(height: 12),
        for (final item in plans)
          if (item.plan.day == _yesterday) ...[
            Inset(child: _buildYesterday(item)),
            const SizedBox(height: 12),
          ],
        Inset(
          child: QuickActions([
            (
              icon: Glyph.history,
              label: tr('Niluto kahapon', 'Yesterday'),
              onTap: _openYesterday,
            ),
            (
              icon: Glyph.plus,
              label: tr('Bagong ulam', 'New dish'),
              onTap: _addDish,
            ),
          ]),
        ),
        if (logs.any(
          (item) =>
              !item.log.leftover && daysBetween(item.log.day, _today) < tipDays,
        )) ...[
          const SizedBox(height: 12),
          Inset(
            child: RecentDays(
              logs: logs,
              today: _today,
              onTap: widget.onReport,
            ),
          ),
        ],
        if (meals.length > 1 || !meals.contains(current)) ...[
          Inset(
            child: SectionTitle(tr('Iba pang kainan', 'Other meals'), top: 24),
          ),
          Inset(
            child: Group(
              children: [
                for (final meal in Meal.values)
                  if (meal != current && meals.contains(meal)) card(meal),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _greeting(int hour) => switch (hour) {
    < 10 => tr('Magandang umaga!', 'Good morning!'),
    < 14 => tr('Magandang tanghali!', 'Good day!'),
    < 17 => tr('Magandang hapon!', 'Good afternoon!'),
    _ => tr('Magandang gabi!', 'Good evening!'),
  };

  Widget _buildYesterday(PlannedDish item) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 12,
              children: [
                DishPicture(item.dish.mainIngredient),
                Expanded(
                  child: Text(
                    tr(
                      'Niluto ba ninyo ang ${item.dish.name} kahapon '
                          '(${item.plan.meal.label.toLowerCase()})?',
                      'Did you cook ${item.dish.name} yesterday '
                          '(${item.plan.meal.label.toLowerCase()})?',
                    ),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buttons([
              FilledButton(
                style: _smallButton,
                onPressed: () => _answerYesterday(item, cooked: true),
                child: Text(tr('Oo, niluto', 'Yes, we did')),
              ),
              TextButton(
                onPressed: () => _answerYesterday(item, cooked: false),
                child: Text(tr('Hindi', 'No')),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(
    Meal meal,
    Dish? plan,
    List<VoteChoice> votes,
    List<LoggedDish> cooked,
    Map<int, int> timesCooked,
  ) {
    if (meal == widget.settings.mealAt(_now)) {
      return _buildCurrent(
        meal,
        _buildContent(meal, plan, votes, cooked, timesCooked, isCurrent: true),
      );
    }
    final isOpen = _opened.contains(meal);
    final dish = cooked.firstOrNull?.dish ?? plan;
    return ExpansionTile(
      key: ValueKey(meal),
      iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
      textColor: Theme.of(context).colorScheme.onSurface,
      initiallyExpanded: isOpen,
      onExpansionChanged: (open) =>
          setState(() => open ? _opened.add(meal) : _opened.remove(meal)),
      // The lines of the group are enough.
      shape: const Border(),
      tilePadding: const EdgeInsets.fromLTRB(16, 4, 20, 4),
      leading: dish == null || isOpen
          ? RowIcon(mealIcon(meal))
          : DishPicture(dish.mainIngredient, done: cooked.isNotEmpty),
      title: Text(meal.label),
      trailing: AnimatedRotation(
        turns: isOpen ? 0.5 : 0,
        duration: const Duration(milliseconds: 200),
        child: const LineIcon(Glyph.chevronDown, size: 20),
      ),
      // When open, the same words are shown below.
      subtitle: isOpen
          ? null
          : Text(
              cooked.isNotEmpty
                  ? [for (final item in cooked) item.dish.name].join(', ')
                  : plan?.name ??
                        (votes.isNotEmpty
                            ? tr('Botohan ng pamilya', 'Family vote')
                            : tr('Wala pang napili', 'Nothing chosen yet')),
            ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 8, 12, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: _buildContent(meal, plan, votes, cooked, timesCooked),
    );
  }

  /// The meal for this time of day stands out and is always open.
  Widget _buildCurrent(Meal meal, List<Widget> content) => Card(
    key: ValueKey(meal),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 8,
            children: [
              LineIcon(
                mealIcon(meal),
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              Expanded(
                child: Text(
                  meal.label,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: Theme.of(context).colorScheme.primary),
                ),
              ),
              Text(
                clockLabel(widget.settings.mealTimes[meal]!),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...content,
        ],
      ),
    ),
  );

  List<Widget> _buildContent(
    Meal meal,
    Dish? plan,
    List<VoteChoice> votes,
    List<LoggedDish> cooked,
    Map<int, int> timesCooked, {
    bool isCurrent = false,
  }) {
    final theme = Theme.of(context);
    if (cooked.isNotEmpty) {
      return [
        for (final widget in cookedDishes(
          _today,
          meal,
          cooked,
          timesCooked: timesCooked,
        ))
          Align(alignment: AlignmentDirectional.centerStart, child: widget),
      ];
    }
    if (plan != null) {
      return [
        Row(
          spacing: 12,
          children: [
            DishPicture(plan.mainIngredient, size: 56),
            Expanded(
              child: Text(plan.name, style: theme.textTheme.headlineSmall),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._buildActions(
          isCurrent,
          tr('Luto na', 'Cooked'),
          () => markCooked(_today, meal, plan),
          {tr('Palitan', 'Change'): () => _suggest(meal)},
        ),
      ];
    }
    if (votes.isNotEmpty) {
      return [
        Text(
          tr('Botohan ng pamilya', 'Family vote'),
          style: theme.textTheme.titleMedium,
        ),
        for (final (:vote, :dish) in votes)
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(top: 10, right: 8),
              child: Row(
                spacing: 12,
                children: [
                  DishPicture(dish.mainIngredient, size: 32),
                  Expanded(
                    child: Text(dish.name, style: theme.textTheme.bodyLarge),
                  ),
                  Text(
                    '${vote.count}',
                    semanticsLabel: tr(
                      '${vote.count} boto',
                      amount(vote.count, 'vote', 'votes'),
                    ),
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        ..._buildActions(
          isCurrent,
          tr('Ilagay ang boto', 'Enter votes'),
          () => _openVote(meal),
          {tr('Mag-suggest ulit', 'Suggest again'): () => _suggest(meal)},
        ),
      ];
    }
    return [
      Text(
        tr('Wala pang napili', 'Nothing chosen yet'),
        style: isCurrent
            ? theme.textTheme.headlineMedium
            : theme.textTheme.bodyLarge,
      ),
      const SizedBox(height: 12),
      ..._buildActions(
        isCurrent,
        tr('Mag-suggest', 'Suggest'),
        () => _suggest(meal),
        {
          tr('Pumili ng ulam', 'Choose a dish'): () => _pickPlan(meal),
          tr('Ilista ang niluto', 'List what you cooked'): () =>
              pickCooked(_today, meal, cooked),
        },
      ),
    ];
  }

  static final _smallButton = FilledButton.styleFrom(
    minimumSize: const Size(0, 48),
    padding: const EdgeInsets.symmetric(horizontal: 20),
  );

  /// Only the meal for this time of day gets the big button.
  List<Widget> _buildActions(
    bool isCurrent,
    String label,
    VoidCallback onPressed,
    Map<String, VoidCallback> others,
  ) {
    final buttons = [
      for (final MapEntry(key: label, value: onPressed) in others.entries)
        TextButton(
          style: isCurrent
              ? TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                )
              : null,
          onPressed: onPressed,
          child: Text(label),
        ),
    ];
    if (!isCurrent) {
      return [
        _buttons([
          FilledButton(
            style: _smallButton,
            onPressed: onPressed,
            child: Text(label),
          ),
          ...buttons,
        ]),
      ];
    }
    return [
      FilledButton(onPressed: onPressed, child: Text(label)),
      const SizedBox(height: 8),
      LayoutBuilder(
        builder: (context, constraints) {
          // Side by side when the words fit, below each other in large text.
          final fits =
              constraints.maxWidth >=
              MediaQuery.textScalerOf(context).scale(280);
          return Flex(
            direction: fits ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: fits
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (final button in buttons)
                if (fits) Expanded(child: button) else button,
            ],
          );
        },
      ),
    ];
  }

  Widget _buttons(List<Widget> children) => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}
