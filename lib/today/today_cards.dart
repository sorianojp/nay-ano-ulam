import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';
import '../widgets/dish_picture.dart';
import '../widgets/line_icon.dart';
import '../widgets/pot.dart';
import 'tip.dart';
import '../words.dart';

/// The pot and what it says.
class TipCard extends StatelessWidget {
  const TipCard(this.tip, {super.key});

  final Tip tip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bubble = theme.colorScheme.surfaceContainerLow;
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          spacing: 14,
          children: [
            Pot(size: 76, happy: tip.happy),
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // The corner that points at the pot.
                  Positioned(
                    left: -5,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Transform.rotate(
                        angle: 0.785,
                        child: Container(width: 14, height: 14, color: bubble),
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    decoration: BoxDecoration(
                      color: bubble,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(tip.title, style: theme.textTheme.titleMedium),
                        Text(
                          tip.body,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef QuickAction = ({Glyph icon, String label, VoidCallback onTap});

/// Things the family does often, one tap away.
class QuickActions extends StatelessWidget {
  const QuickActions(this.actions, {super.key});

  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The names are short, so very large text stops growing here.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            for (final (:icon, :label, :onTap) in actions)
              Expanded(
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        spacing: 10,
                        children: [
                          SoftIcon(icon, size: 36),
                          Expanded(
                            child: Text(
                              label,
                              style: theme.textTheme.labelLarge?.copyWith(
                                letterSpacing: 0,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What the family cooked on each of the last days, so they can see at once
/// what to have next.
class RecentDays extends StatelessWidget {
  const RecentDays({
    super.key,
    required this.logs,
    required this.today,
    required this.onTap,
  });

  final List<LoggedDish> logs;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = [
      for (var ago = tipDays - 1; ago >= 0; ago--)
        today.subtract(Duration(days: ago)),
    ];
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr(
                          'Niluto nitong $tipDays araw',
                          'Cooked in the last $tipDays days',
                        ),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    LineIcon(
                      Glyph.chevronRight,
                      size: 20,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Row(
                  children: [
                    for (final day in days)
                      Expanded(child: _buildDay(context, day)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDay(BuildContext context, DateTime day) {
    final theme = Theme.of(context);
    final cooked =
        [
          for (final item in logs)
            if (item.log.day == day && !item.log.leftover) item,
        ]..sort(
          (a, b) => biggestMealFirst
              .indexOf(a.log.meal)
              .compareTo(biggestMealFirst.indexOf(b.log.meal)),
        );
    final names = [for (final item in cooked) item.dish.name].join(', ');
    return Semantics(
      // The card is read as one, so days without a dish are left out.
      label: names.isEmpty ? null : '${weekdayLabel(day)}: $names',
      excludeSemantics: true,
      child: Column(
        spacing: 6,
        children: [
          cooked.isEmpty
              ? const NoDish(size: 36)
              : DishPicture(cooked.first.dish.mainIngredient, size: 36),
          Text(
            shortWeekday(day),
            style: theme.textTheme.labelMedium?.copyWith(
              letterSpacing: 0,
              fontWeight: day == today ? FontWeight.w700 : FontWeight.w500,
              color: day == today
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
