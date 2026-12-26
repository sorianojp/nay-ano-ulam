import 'package:material_ui/material_ui.dart';

import 'clear_button.dart';
import 'line_icon.dart';

/// The search box above a list of dishes.
class DishSearch extends StatelessWidget {
  const DishSearch({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;

  /// Called after typing and after clearing.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: TextField(
      controller: controller,
      onChanged: (_) => onChanged(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Hanapin ang ulam',
        prefixIcon: const LineIcon(Glyph.search),
        suffixIcon: controller.text.isEmpty
            ? null
            : ClearButton(
                tooltip: 'Burahin ang hinahanap',
                onPressed: () {
                  controller.clear();
                  onChanged();
                },
              ),
      ),
    ),
  );
}

/// How many dishes were found, and a button to see all of them again.
class DishCount extends StatelessWidget {
  const DishCount(this.count, {super.key, this.onClear});

  final int count;

  /// Null when nothing is typed or chosen.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      // The same height with and without the button, so the list stays put.
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$count ulam',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (onClear != null)
              TextButton.icon(
                style: TextButton.styleFrom(minimumSize: const Size(0, 36)),
                onPressed: onClear,
                icon: const LineIcon(Glyph.close, size: 16),
                label: const Text('I-clear'),
              ),
          ],
        ),
      ),
    );
  }
}
