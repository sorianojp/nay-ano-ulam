import 'dart:math';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';
import '../data/phone.dart';
import '../plan/week.dart';
import '../vote/vote.dart';
import '../vote/vote_screen.dart';
import '../widgets/bar_title.dart';
import '../widgets/dish_picture.dart';
import '../widgets/empty_message.dart';
import '../widgets/line_icon.dart';
import 'dish_picker_screen.dart';
import 'suggestions.dart';
import 'today_cards.dart';
import '../words.dart';

/// Shows three choices for a meal. The chosen dish is saved as the plan
/// for that day.
class SuggestScreen extends StatefulWidget {
  const SuggestScreen({
    super.key,
    required this.database,
    required this.meal,
    required this.day,
    required this.today,
  });

  final AppDatabase database;
  final Meal meal;
  final DateTime day;
  final DateTime today;

  @override
  State<SuggestScreen> createState() => _SuggestScreenState();
}

class _SuggestScreenState extends State<SuggestScreen> {
  final _random = Random();
  final _shown = <int>{};
  List<Suggestion>? _suggestions;
  bool _failed = false;

  /// How many times the family asked for other dishes.
  int _round = 0;

  /// The tapped dish. The screen closes when its check is drawn.
  int? _chosen;
  Future<void>? _saving;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _showOthers() {
    _round++;
    _load();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _load() async {
    try {
      final (settings, dishes, logs, planned) = await (
        widget.database.getSettings(),
        widget.database.getDishes(),
        widget.database.getLogs(),
        widget.database.getOpenPlans(widget.today, lastPlanDay(widget.today)),
      ).wait;
      if (!mounted) return;
      final suggestions = suggestDishes(
        dishes: dishes,
        logs: logs,
        meal: widget.meal,
        day: widget.day,
        today: widget.today,
        plans: [for (final item in planned) item.plan],
        random: _random,
        alreadyShown: _shown,
        daysBeforeRepeat: settings.daysBeforeRepeat,
      );
      final ids = {for (final s in suggestions) s.dish.id};
      setState(() {
        // Every dish has had a turn, so start over.
        if (ids.any(_shown.contains)) _shown.clear();
        _shown.addAll(ids);
        _suggestions = suggestions;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _save(Dish dish) =>
      widget.database.setPlan(widget.day, widget.meal, dish.id);

  void _choose(Dish dish) {
    HapticFeedback.mediumImpact();
    setState(() => _chosen = dish.id);
    _saving = _save(dish);
  }

  Future<void> _closeWhenSaved() async {
    try {
      await _saving;
    } catch (_) {
      if (!mounted) return;
      setState(() => _chosen = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('Hindi na-save. Subukan ulit.', 'Not saved. Try again.'),
          ),
        ),
      );
      return;
    }
    // The family may have gone back by themselves already.
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _askFamily(List<Suggestion> suggestions) async {
    final SuggestScreen(:database, :meal, :day, :today) = widget;
    final dishes = [for (final s in suggestions) s.dish];
    try {
      await database.startVote(day, meal, [for (final dish in dishes) dish.id]);
      await phone.shareText(
        voteMessage(
          [for (final dish in dishes) dish.name],
          meal: meal,
          day: day,
          today: today,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('Hindi maipadala. Subukan ulit.', 'It was not sent. Try again.'),
          ),
        ),
      );
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            VoteScreen(database: database, meal: meal, day: day, today: today),
      ),
    );
  }

  Future<void> _pickFromList() async {
    final picked = await Navigator.of(context).push<PickedDish>(
      MaterialPageRoute(
        builder: (_) => DishPickerScreen(
          database: widget.database,
          meal: widget.meal,
          title: tr('Pumili ng ulam', 'Choose a dish'),
        ),
      ),
    );
    if (picked == null) return;
    await _save(picked.dish);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = _suggestions;
    final meal = widget.meal.label.toLowerCase();
    return Scaffold(
      appBar: AppBar(
        title: BarTitle(
          widget.day == widget.today
              ? tr('Para sa $meal', 'For $meal')
              : tr(
                  'Para sa $meal ng ${weekdayLabel(widget.day)}',
                  'For ${weekdayLabel(widget.day)} $meal',
                ),
        ),
      ),
      body: SafeArea(
        child: _failed
            ? EmptyMessage(
                title: tr('Hindi makapag-suggest', 'Cannot suggest now'),
                body: tr(
                  'May problema sa pagbukas ng listahan.',
                  'There was a problem opening the list.',
                ),
                actionLabel: tr('Subukan ulit', 'Try again'),
                onAction: _load,
              )
            : suggestions == null
            ? const Center(child: CircularProgressIndicator())
            : IgnorePointer(
                ignoring: _chosen != null,
                child: _buildSuggestions(suggestions),
              ),
      ),
    );
  }

  Widget _buildSuggestions(List<Suggestion> suggestions) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              if (suggestions.isEmpty)
                EmptyMessage(
                  title: tr('Walang ma-suggest', 'Nothing to suggest'),
                  body: tr(
                    'Magdagdag ng ulam para dito sa Mga ulam.',
                    'Add a dish for this meal in Dishes.',
                  ),
                )
              else ...[
                TipCard((
                  title: _round == 0
                      ? tr('Ito ang naisip ko!', 'Here are my ideas!')
                      : tr('Ito pa ang iba!', 'Here are more!'),
                  body: tr(
                    'Pindutin ang gusto ninyo.',
                    'Tap the one you like.',
                  ),
                  happy: _chosen != null,
                )),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Column(
                    key: ValueKey(suggestions),
                    spacing: 12,
                    children: [
                      for (final suggestion in suggestions)
                        SuggestionCard(
                          suggestion,
                          isChosen: suggestion.dish.id == _chosen,
                          onTap: () => _choose(suggestion.dish),
                          onChecked: _closeWhenSaved,
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              QuickActions([
                // A vote needs something to choose from.
                if (suggestions.length > 1)
                  (
                    icon: Glyph.share,
                    label: tr('Itanong sa pamilya', 'Ask the family'),
                    onTap: () => _askFamily(suggestions),
                  ),
                (
                  icon: Glyph.search,
                  label: tr('Pumili sa listahan', 'Pick from the list'),
                  onTap: _pickFromList,
                ),
              ]),
            ],
          ),
        ),
        // Always in the same place, so it can be tapped again and again.
        if (suggestions.length == suggestionCount)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton.icon(
              onPressed: _showOthers,
              icon: const LineIcon(Glyph.refresh),
              label: Text(tr('Iba naman', 'Show others')),
            ),
          ),
      ],
    );
  }
}

/// Null for a dish the family never saved as cooked.
String? suggestionReason(Suggestion suggestion) =>
    switch (suggestion.daysSinceCooked) {
      null => null,
      0 => tr('Niluto ngayong araw', 'Cooked today'),
      1 => tr('Kahapon lang niluto', 'Cooked just yesterday'),
      final days when days <= defaultDaysBeforeRepeat => tr(
        'Niluto $days araw na ang nakaraan',
        'Cooked $days days ago',
      ),
      final days => tr(
        '$days araw nang hindi niluluto',
        'Not cooked for $days days',
      ),
    };

/// One dish to choose. The whole card is the button.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard(
    this.suggestion, {
    super.key,
    required this.isChosen,
    required this.onTap,
    required this.onChecked,
  });

  final Suggestion suggestion;
  final bool isChosen;
  final VoidCallback onTap;

  /// After the check of the chosen dish is drawn.
  final VoidCallback onChecked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dish = suggestion.dish;
    final soft = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Card(
          clipBehavior: Clip.antiAlias,
          color: isChosen ? colors.primaryContainer : null,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 14,
                children: [
                  DishPicture(dish.mainIngredient, size: 56),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(dish.name, style: theme.textTheme.titleLarge),
                        Text(
                          dish.favorite
                              ? tr(
                                  'Paborito · ${dish.kind}',
                                  'Favorite · ${dish.kind}',
                                )
                              : dish.kind,
                          style: soft,
                        ),
                        if (suggestionReason(suggestion) case final reason?)
                          Text(reason, style: soft),
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isChosen
                          ? colors.primary
                          : colors.primary.withValues(alpha: 0),
                      border: Border.all(
                        width: 1.5,
                        color: isChosen ? colors.primary : colors.outline,
                      ),
                    ),
                    onEnd: () {
                      if (isChosen) onChecked();
                    },
                    child: isChosen
                        ? LineIcon(
                            Glyph.check,
                            size: 16,
                            color: colors.onPrimary,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
