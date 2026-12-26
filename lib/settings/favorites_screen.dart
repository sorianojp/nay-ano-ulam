import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../dishes/favorite_picker.dart';
import '../widgets/bar_title.dart';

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
        const SnackBar(content: Text('Hindi na-save. Subukan ulit.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final chosen = _chosen;
    return Scaffold(
      appBar: AppBar(title: const BarTitle('Mga paborito')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving || chosen == null ? null : () => _save(chosen),
            child: Text(
              chosen == null || chosen.isEmpty
                  ? 'Tapos na'
                  : 'Tapos na (${chosen.length} paborito)',
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Pindutin ang mga gusto ng pamilya. Mas madalas silang '
              'isa-suggest.',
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
