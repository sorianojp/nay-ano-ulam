import 'package:material_ui/material_ui.dart';

/// Rows that belong together, on one card with thin lines between them.
class Group extends StatelessWidget {
  const Group({super.key, required this.children, this.divided = true});

  final List<Widget> children;
  final bool divided;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (divided && i > 0) const Divider(indent: 76, endIndent: 16),
          child,
        ],
      ],
    ),
  );
}

/// One row of a long list that looks like a [Group]. Only the rows on the
/// screen are built.
class GroupRow extends StatelessWidget {
  const GroupRow({
    super.key,
    required this.index,
    required this.count,
    required this.child,
  });

  final int index;
  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(index == 0 ? 20 : 0),
        bottom: Radius.circular(index == count - 1 ? 20 : 0),
      ),
      child: Column(
        children: [
          if (index > 0) const Divider(indent: 76, endIndent: 16),
          child,
        ],
      ),
    ),
  );
}
