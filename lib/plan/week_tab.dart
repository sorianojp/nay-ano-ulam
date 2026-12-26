import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';
import '../data/meal_times.dart';
import '../today/suggest_screen.dart';
import '../vote/vote_screen.dart';
import '../widgets/bar_title.dart';
import '../widgets/clear_button.dart';
import '../widgets/dish_picture.dart';
import '../widgets/empty_message.dart';
import '../widgets/group.dart';
import '../widgets/inset.dart';
import '../widgets/line_icon.dart';
import '../widgets/section_title.dart';
import 'week.dart';
import 'week_strip.dart';
import '../words.dart';

/// The days in a row, and the meals of the chosen day.
class WeekTab extends StatefulWidget {
  const WeekTab({
    super.key,
    required this.database,
    required this.now,
    required this.settings,
  });

  final AppDatabase database;
  final DateTime now;
  final FamilySettings settings;

  @override
  State<WeekTab> createState() => _WeekTabState();
}

class _WeekTabState extends State<WeekTab> {
  late final DateTime _today = dayOf(widget.now);
  late final _plans = widget.database.watchOpenPlans(
    _today,
    lastPlanDay(_today),
  );
  late final _logs = widget.database.watchLogs(since: _today);

  late final _votes = widget.database.watchVotes(_today, lastPlanDay(_today));

  late DateTime _day = _today;
  bool _filling = false;

  Future<void> _openVote(DateTime day, Meal meal) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => VoteScreen(
        database: widget.database,
        meal: meal,
        day: day,
        today: _today,
      ),
    ),
  );

  Future<void> _choose(DateTime day, Meal meal) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SuggestScreen(
        database: widget.database,
        meal: meal,
        day: day,
        today: _today,
      ),
    ),
  );

  Future<void> _fill(List<MealSlot> slots) async {
    setState(() => _filling = true);
    try {
      final (dishes, logs, planned) = await (
        widget.database.getDishes(),
        widget.database.getLogs(),
        widget.database.getOpenPlans(_today, lastPlanDay(_today)),
      ).wait;
      final added = fillSlots(
        slots,
        dishes: dishes,
        logs: logs,
        plans: [for (final item in planned) item.plan],
        random: Random(),
        daysBeforeRepeat: widget.settings.daysBeforeRepeat,
      );
      await widget.database.addPlans(added);
      _message(
        added.length == slots.length
            ? tr(
                'Napunan ang ${added.length} kainan.',
                'Filled ${amount(added.length, 'meal', 'meals')}.',
              )
            : tr(
                'Napunan ang ${added.length} sa ${slots.length} kainan. '
                    'Kulang ang mga ulam para sa iba.',
                'Filled ${added.length} of ${slots.length} meals. There are not '
                    'enough dishes for the rest.',
              ),
        undo: added.isEmpty ? null : () => widget.database.removePlans(added),
      );
    } catch (_) {
      _message(
        tr('Hindi napunan. Subukan ulit.', 'Nothing was filled. Try again.'),
      );
    } finally {
      if (mounted) setState(() => _filling = false);
    }
  }

  Future<void> _remove(PlannedDish item) async {
    await widget.database.removePlans([item.plan]);
    _message(
      tr('Inalis ang ${item.dish.name}.', 'Removed ${item.dish.name}.'),
      undo: () => widget.database.addPlans([item.plan]),
    );
  }

  void _message(String text, {VoidCallback? undo}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          persist: false,
          action: undo == null
              ? null
              : SnackBarAction(label: 'Undo', onPressed: undo),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _plans,
      builder: (context, plans) => StreamBuilder(
        stream: _votes,
        builder: (context, votes) => StreamBuilder(
          stream: _logs,
          builder: (context, logs) {
            if (plans.hasError || votes.hasError || logs.hasError) {
              return EmptyMessage(
                title: tr('Hindi mabuksan ang plano', 'Cannot open the plan'),
                body: tr(
                  'Isara ang app at buksan ulit.',
                  'Close the app and open it again.',
                ),
              );
            }
            if (!plans.hasData || !votes.hasData || !logs.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return _buildWeek(plans.data!, votes.data!, logs.data!);
          },
        ),
      ),
    );
  }

  void _move(int days) {
    final day = _day.add(Duration(days: days));
    if (planDays(_today).contains(day)) setState(() => _day = day);
  }

  Widget _buildWeek(
    List<PlannedDish> plans,
    List<VoteChoice> votes,
    List<LoggedDish> logs,
  ) {
    final theme = Theme.of(context);
    final empty = emptySlots(
      meals: widget.settings.meals,
      today: _today,
      currentMeal: widget.settings.mealAt(widget.now),
      plans: [for (final item in plans) item.plan],
      logs: [for (final item in logs) item.log],
    );
    final title = switch (daysBetween(_today, _day)) {
      0 => tr('Ngayon, ${dayLabel(_day)}', 'Today, ${dayLabel(_day)}'),
      1 => tr('Bukas, ${dayLabel(_day)}', 'Tomorrow, ${dayLabel(_day)}'),
      _ => dayLabel(_day),
    };
    return GestureDetector(
      // Swiping goes to the next day or back.
      onHorizontalDragEnd: (drag) {
        final speed = drag.primaryVelocity ?? 0;
        if (speed.abs() > 200) _move(speed < 0 ? 1 : -1);
      },
      child: ListView(
        // The whole page can be swiped, also below the last meal.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          top: 4,
          bottom:
              MediaQuery.paddingOf(context).bottom +
              MediaQuery.textScalerOf(context).scale(96),
        ),
        children: [
          Inset(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 14),
                child: Column(
                  spacing: 12,
                  children: [
                    WeekStrip(
                      days: [
                        for (final day in planDays(_today))
                          _summary(day, plans, votes, logs),
                      ],
                      selected: _day,
                      onSelected: (day) => setState(() => _day = day),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: empty.isEmpty
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 8,
                              children: [
                                LineIcon(
                                  Glyph.check,
                                  size: 20,
                                  color: theme.colorScheme.primary,
                                ),
                                Flexible(
                                  child: Text(
                                    tr(
                                      'May ulam na ang buong linggo',
                                      'The whole week has ulam',
                                    ),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : FilledButton(
                              onPressed: _filling ? null : () => _fill(empty),
                              child: BarTitle(
                                tr(
                                  'Punan ang buong linggo',
                                  'Fill the whole week',
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Inset(child: SectionTitle(title, top: 24)),
          Inset(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _buildDay(plans, votes, logs),
            ),
          ),
        ],
      ),
    );
  }

  DaySummary _summary(
    DateTime day,
    List<PlannedDish> plans,
    List<VoteChoice> votes,
    List<LoggedDish> logs,
  ) {
    final dishes = [
      for (final meal in biggestMealFirst) ...[
        for (final item in logs)
          if (item.log.day == day && item.log.meal == meal) item.dish,
        for (final item in plans)
          if (item.plan.day == day && item.plan.meal == meal) item.dish,
      ],
    ];
    return (
      day: day,
      ingredient: dishes.firstOrNull?.mainIngredient,
      hasVote: votes.any((choice) => choice.vote.day == day),
      dishes: [for (final dish in dishes) dish.name],
    );
  }

  Widget _buildDay(
    List<PlannedDish> plans,
    List<VoteChoice> votes,
    List<LoggedDish> logs,
  ) {
    final now = widget.settings.mealAt(widget.now);
    final rows = <Widget>[];
    for (final meal in Meal.values) {
      final cooked = [
        for (final item in logs)
          if (item.log.day == _day && item.log.meal == meal) item.dish,
      ];
      final planned = plans
          .where((item) => item.plan.day == _day && item.plan.meal == meal)
          .firstOrNull;
      final hasVote = votes.any(
        (choice) => choice.vote.day == _day && choice.vote.meal == meal,
      );
      // A meal that is over today has nothing left to plan.
      final isOpen =
          widget.settings.meals.contains(meal) &&
          !(_day == _today && meal.index < now.index);
      // A meal with a dish is always shown, even when the family turned it off.
      if (isOpen || cooked.isNotEmpty || planned != null || hasVote) {
        rows.add(_buildMeal(_day, meal, planned, hasVote, cooked));
      }
    }
    return KeyedSubtree(
      key: ValueKey(('meals', _day)),
      child: rows.isEmpty
          ? Group(
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    tr(
                      'Tapos na ang mga kainan ngayong araw.',
                      'No more meals today.',
                    ),
                  ),
                ),
              ],
            )
          : Group(children: rows),
    );
  }

  Widget _buildMeal(
    DateTime day,
    Meal meal,
    PlannedDish? planned,
    bool hasVote,
    List<Dish> cooked,
  ) {
    final theme = Theme.of(context);
    final green = theme.colorScheme.primary;
    final label = Text(
      cooked.isEmpty
          ? meal.label
          : tr('${meal.label} · Luto na', '${meal.label} · Cooked'),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    Text dish(String name, {Color? color}) => Text(
      name,
      style: theme.textTheme.titleMedium?.copyWith(
        color: color ?? theme.colorScheme.onSurface,
      ),
    );
    if (cooked.isNotEmpty) {
      return ListTile(
        key: ValueKey((day, meal)),
        leading: DishPicture(cooked.first.mainIngredient, done: true),
        title: label,
        subtitle: dish([for (final dish in cooked) dish.name].join(', ')),
      );
    }
    return ListTile(
      key: ValueKey((day, meal)),
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: planned == null
          ? RowIcon(hasVote ? Glyph.ballot : mealIcon(meal))
          : DishPicture(planned.dish.mainIngredient),
      title: label,
      subtitle: planned != null
          ? dish(planned.dish.name)
          : dish(
              hasVote
                  ? tr('Ilagay ang boto ng pamilya', "Enter the family's votes")
                  : tr('Pumili ng ulam', 'Choose a dish'),
              color: green,
            ),
      onTap: () => planned == null && hasVote
          ? _openVote(day, meal)
          : _choose(day, meal),
      trailing: planned == null
          ? SizedBox.square(
              dimension: 48,
              child: Center(
                child: LineIcon(Glyph.plus, size: 20, color: green),
              ),
            )
          : ClearButton(
              tooltip: tr(
                'Alisin ang ${planned.dish.name}',
                'Remove ${planned.dish.name}',
              ),
              onPressed: () => _remove(planned),
            ),
    );
  }
}
