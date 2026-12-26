import 'package:material_ui/material_ui.dart';

/// Lines up a [child] with the rows of a list that go from edge to edge.
class Inset extends StatelessWidget {
  const Inset({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );
}
