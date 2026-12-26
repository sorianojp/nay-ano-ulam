import 'package:material_ui/material_ui.dart';

/// Shows the first result of a new search, also when the list was scrolled
/// down.
void scrollToTop(BuildContext context) {
  final scroll = PrimaryScrollController.maybeOf(context);
  if (scroll != null && scroll.hasClients) scroll.jumpTo(0);
}
