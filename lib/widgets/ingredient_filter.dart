import 'package:material_ui/material_ui.dart';

import '../data/dish_types.dart';
import 'dish_picture.dart';
import 'line_icon.dart';
import '../words.dart';

/// A row of main ingredients, to find a dish without typing. Tapping the
/// chosen one again shows all dishes.
class IngredientFilter extends StatelessWidget {
  const IngredientFilter({
    super.key,
    required this.selected,
    required this.onChanged,
    this.favorites = false,
    this.onFavorites,
  });

  final MainIngredient? selected;
  final ValueChanged<MainIngredient?> onChanged;

  /// Shows only favorites. Without [onFavorites] there is no such choice.
  final bool favorites;
  final ValueChanged<bool>? onFavorites;

  @override
  Widget build(BuildContext context) {
    // The names are short, so very large text stops growing here.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (onFavorites case final onFavorites?)
              PictureChoice(
                picture: const _HeartPicture(),
                label: tr('Paborito', 'Favorite'),
                isChosen: favorites,
                onTap: () => onFavorites(!favorites),
              ),
            for (final item in MainIngredient.values)
              PictureChoice(
                picture: DishPicture(item),
                label: item.shortLabel,
                isChosen: item == selected,
                onTap: () => onChanged(item == selected ? null : item),
              ),
          ],
        ),
      ),
    );
  }
}

/// A round picture with its name. The chosen one has a green ring.
class PictureChoice extends StatelessWidget {
  const PictureChoice({
    super.key,
    required this.picture,
    required this.label,
    required this.isChosen,
    required this.onTap,
  });

  final Widget picture;
  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isChosen,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 60),
              child: Column(
                spacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 2,
                        color: isChosen
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                      ),
                    ),
                    child: picture,
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      letterSpacing: 0,
                      fontWeight: isChosen ? FontWeight.w600 : FontWeight.w500,
                      color: isChosen
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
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

class _HeartPicture extends StatelessWidget {
  const _HeartPicture();

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.tertiary;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: red.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: LineIcon(Glyph.heart, filled: true, size: 22, color: red),
    );
  }
}
