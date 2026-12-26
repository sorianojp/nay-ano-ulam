import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../dishes/favorite_picker.dart';
import '../widgets/bar_title.dart';
import '../words.dart';

/// Changes all favorites at once. Nothing is saved before the button.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({
    super.key,
    required this.database,
    required this.meals,
  });

  final AppDatabase database;
  final Set<Meal> meals;

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  Set<int>? _chosen;
  bool _saving = false;

  Future<void> _save(Set<int> chosen) async {
    setState(() => _saving = true);
    try {
      await widget.database.setFavorites(chosen);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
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
    final chosen = _chosen;
    return Scaffold(
      appBar: AppBar(title: BarTitle(tr('Mga paborito', 'Favorites'))),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving || chosen == null ? null : () => _save(chosen),
            child: Text(
              chosen == null || chosen.isEmpty
                  ? tr('Tapos na', 'Done')
                  : tr(
                      'Tapos na (${chosen.length} paborito)',
                      'Done (${amount(chosen.length, 'favorite', 'favorites')})',
                    ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              tr(
                'Pindutin ang mga gusto ng pamilya. Mas madalas silang '
                    'isa-suggest.',
                'Tap what the family likes. The app will suggest them more often.',
              ),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            FavoritePicker(
              database: widget.database,
              meals: widget.meals,
              chosen: chosen,
              onChanged: (chosen) => setState(() => _chosen = chosen),
            ),
          ],
        ),
      ),
    );
  }
}
