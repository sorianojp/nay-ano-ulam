import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../widgets/bar_title.dart';
import '../widgets/dish_picture.dart';
import '../widgets/dish_search.dart';
import '../widgets/empty_message.dart';
import '../widgets/group.dart';
import '../widgets/ingredient_filter.dart';
import '../widgets/line_icon.dart';
import '../widgets/scroll_to_top.dart';
import 'dish_form_screen.dart';
import 'dish_sheet.dart';
import '../words.dart';

class DishesScreen extends StatefulWidget {
  const DishesScreen({super.key, required this.database});

  final AppDatabase database;

  @override
  State<DishesScreen> createState() => _DishesScreenState();
}

class _DishesScreenState extends State<DishesScreen> {
  late final Stream<List<Dish>> _dishes = widget.database.watchDishes();
  final _search = TextEditingController();

  MainIngredient? _ingredient;
  bool _favoritesOnly = false;
  bool _showHidden = false;
  bool _isOpening = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Dish> _filter(List<Dish> all) {
    final query = dishNameKey(_search.text);
    return [
      for (final dish in all)
        if (dish.hidden == _showHidden &&
            (!_favoritesOnly || dish.favorite) &&
            (_ingredient == null || dish.mainIngredient == _ingredient) &&
            dish.nameKey.contains(query))
          dish,
    ];
  }

  bool get _isFiltering =>
      _search.text.trim().isNotEmpty || _favoritesOnly || _ingredient != null;

  void _changeSearch([VoidCallback? change]) {
    setState(change ?? () {});
    scrollToTop(context);
  }

  void _clearFilters() => _changeSearch(() {
    _search.clear();
    _favoritesOnly = false;
    _ingredient = null;
  });

  Future<void> _openForm([Dish? dish]) async {
    final saved = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => DishFormScreen(database: widget.database, dish: dish),
      ),
    );
    if (saved != null && mounted) {
      _message(tr('Na-save ang $saved.', 'Saved $saved.'));
    }
  }

  Future<void> _openDish(Dish dish) async {
    // A quick second tap would open it twice.
    if (_isOpening) return;
    _isOpening = true;
    FocusManager.instance.primaryFocus?.unfocus();
    final logs = await widget.database.getLogs().whenComplete(
      () => _isOpening = false,
    );
    if (!mounted) return;
    final action = await showDishSheet(context, dish, logs);
    if (!mounted) return;
    switch (action) {
      case DishAction.edit:
        await _openForm(dish);
      case DishAction.hide:
        await _setHidden(dish, !dish.hidden);
      case null:
    }
  }

  void _openHidden() {
    _clearFilters();
    setState(() => _showHidden = true);
  }

  Future<void> _setHidden(Dish dish, bool hidden) async {
    await widget.database.setHidden(dish.id, hidden);
    if (!mounted) return;
    _message(
      hidden
          ? tr('Itinago ang ${dish.name}.', '${dish.name} is now hidden.')
          : tr(
              'Ibinalik ang ${dish.name}.',
              '${dish.name} is back on the list.',
            ),
      undo: () => widget.database.setHidden(dish.id, !hidden),
    );
  }

  void _message(String text, {VoidCallback? undo}) {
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
    return Scaffold(
      appBar: AppBar(
        title: BarTitle(
          _showHidden
              ? tr('Mga nakatagong ulam', 'Hidden dishes')
              : tr('Mga ulam namin', 'Our dishes'),
        ),
        leading: _showHidden
            ? BackButton(onPressed: () => setState(() => _showHidden = false))
            : null,
        actions: [
          if (!_showHidden)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              // Leaves room for the title with very large text.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: Tooltip(
                  message: tr('Magdagdag ng ulam', 'Add a dish'),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.only(left: 12, right: 16),
                    ),
                    onPressed: _openForm,
                    icon: const LineIcon(Glyph.plus, size: 18),
                    label: Text(tr('Bago', 'New')),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: PopScope(
        // The phone's back button leaves the hidden list before the app.
        canPop: !_showHidden || !Visibility.of(context),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => _showHidden = false);
        },
        child: StreamBuilder<List<Dish>>(
          stream: _dishes,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return EmptyMessage(
                title: tr(
                  'Hindi mabuksan ang listahan',
                  'Cannot open the list',
                ),
                body: tr(
                  'Isara ang app at buksan ulit.',
                  'Close the app and open it again.',
                ),
              );
            }
            final all = snapshot.data;
            if (all == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final hidden = all.where((dish) => dish.hidden).length;
            return Column(
              children: [
                // Stays at the top while the list scrolls.
                if (!_showHidden)
                  DishSearch(controller: _search, onChanged: _changeSearch),
                Expanded(child: _buildList(_filter(all), hidden)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(List<Dish> dishes, int hidden) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(child: _buildFilters(dishes.length)),
        if (dishes.isEmpty)
          SliverToBoxAdapter(child: _buildEmpty())
        else
          SliverList.builder(
            itemCount: dishes.length,
            itemBuilder: (_, i) => GroupRow(
              key: ValueKey(dishes[i].id),
              index: i,
              count: dishes.length,
              child: _DishTile(
                dish: dishes[i],
                onTap: () => _openDish(dishes[i]),
                onFavorite: () => widget.database.setFavorite(
                  dishes[i].id,
                  !dishes[i].favorite,
                ),
                onRestore: () => _setHidden(dishes[i], false),
              ),
            ),
          ),
        if (hidden > 0 && !_showHidden)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: TextButton(
                  onPressed: _openHidden,
                  child: Text(
                    tr(
                      'Mga nakatagong ulam ($hidden)',
                      'Hidden dishes ($hidden)',
                    ),
                  ),
                ),
              ),
            ),
          ),
        // Room to scroll the end clear of a message.
        SliverToBoxAdapter(
          child: SizedBox(
            height:
                MediaQuery.paddingOf(context).bottom +
                MediaQuery.textScalerOf(context).scale(96),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(int count) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!_showHidden)
        IngredientFilter(
          selected: _ingredient,
          onChanged: (item) => setState(() => _ingredient = item),
          favorites: _favoritesOnly,
          onFavorites: (on) => setState(() => _favoritesOnly = on),
        ),
      // Without a match, the message below has the button.
      DishCount(
        count,
        onClear: _isFiltering && count > 0 ? _clearFilters : null,
      ),
    ],
  );

  Widget _buildEmpty() {
    if (_isFiltering) {
      return EmptyMessage(
        title: tr('Walang nahanap', 'Nothing found'),
        body: tr(
          'Subukan ang ibang pangalan, o tingnan ang lahat.',
          'Try another name, or see them all.',
        ),
        actionLabel: tr('I-clear lahat', 'Clear all'),
        onAction: _clearFilters,
      );
    }
    if (_showHidden) {
      return EmptyMessage(
        title: tr('Walang nakatagong ulam', 'No hidden dishes'),
        body: tr(
          'Dito mapupunta ang mga ulam na itinago mo.',
          'Dishes you hide will be here.',
        ),
      );
    }
    return EmptyMessage(
      title: tr('Wala pang ulam', 'No dishes yet'),
      body: tr(
        'Magdagdag ng ulam na madalas ninyong lutuin.',
        'Add dishes you often cook.',
      ),
    );
  }
}

class _DishTile extends StatelessWidget {
  const _DishTile({
    required this.dish,
    required this.onTap,
    required this.onFavorite,
    required this.onRestore,
  });

  final Dish dish;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.only(left: 16, right: dish.hidden ? 16 : 4),
    onTap: onTap,
    leading: DishPicture(dish.mainIngredient),
    title: Text(dish.name),
    subtitle: Text(dish.kind),
    trailing: dish.hidden
        ? TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 36)),
            onPressed: onRestore,
            child: Text(tr('Ibalik', 'Bring back')),
          )
        : IconButton(
            tooltip: dish.favorite
                ? tr(
                    'Alisin sa paborito ang ${dish.name}',
                    'Remove ${dish.name} from favorites',
                  )
                : tr(
                    'Gawing paborito ang ${dish.name}',
                    'Make ${dish.name} a favorite',
                  ),
            icon: LineIcon(Glyph.heart, filled: dish.favorite, size: 22),
            color: dish.favorite
                ? Theme.of(context).colorScheme.tertiary
                : null,
            onPressed: onFavorite,
          ),
  );
}
