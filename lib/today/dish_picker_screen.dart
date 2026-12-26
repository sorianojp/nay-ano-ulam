import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../dishes/dish_form_screen.dart';
import '../widgets/bar_title.dart';
import '../widgets/dish_picture.dart';
import '../widgets/dish_search.dart';
import '../widgets/empty_message.dart';
import '../widgets/group.dart';
import '../widgets/ingredient_filter.dart';
import '../widgets/inset.dart';
import '../widgets/line_icon.dart';
import '../widgets/scroll_to_top.dart';
import '../words.dart';

typedef PickedDish = ({Dish dish, bool leftover});

/// Lets the family choose any dish. Dishes that fit [meal] come first, with the
/// favorites on top. A dish that is not here yet can be added right away.
class DishPickerScreen extends StatefulWidget {
  const DishPickerScreen({
    super.key,
    required this.database,
    required this.meal,
    required this.title,
    this.exclude = const {},
    this.askLeftover = false,
  });

  final AppDatabase database;
  final Meal meal;
  final String title;
  final Set<int> exclude;
  final bool askLeftover;

  @override
  State<DishPickerScreen> createState() => _DishPickerScreenState();
}

class _DishPickerScreenState extends State<DishPickerScreen> {
  late final Stream<List<Dish>> _dishes = widget.database.watchDishes();
  final _search = TextEditingController();
  MainIngredient? _ingredient;
  bool _favoritesOnly = false;
  bool _leftover = false;

  String get _query => dishNameKey(_search.text);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Dish> _filter(List<Dish> all) {
    final query = _query;
    final matches = [
      for (final dish in all)
        if (!dish.hidden &&
            !widget.exclude.contains(dish.id) &&
            (!_favoritesOnly || dish.favorite) &&
            (_ingredient == null || dish.mainIngredient == _ingredient) &&
            dish.nameKey.contains(query))
          dish,
    ];
    return [
      for (final fits in [true, false])
        for (final favorite in [true, false])
          ...matches.where(
            (dish) =>
                dish.meals.contains(widget.meal) == fits &&
                dish.favorite == favorite,
          ),
    ];
  }

  Future<void> _addDish() async {
    final typed = cleanDishName(_search.text);
    final saved = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => DishFormScreen(
          database: widget.database,
          newName: typed[0].toUpperCase() + typed.substring(1),
          newMeal: widget.meal,
        ),
      ),
    );
    if (saved == null) return;
    final key = dishNameKey(saved);
    final dish = (await widget.database.getDishes()).singleWhere(
      (dish) => dish.nameKey == key,
    );
    if (mounted) Navigator.of(context).pop((dish: dish, leftover: _leftover));
  }

  bool get _isFiltering =>
      _query.isNotEmpty || _favoritesOnly || _ingredient != null;

  void _clear() => _changeSearch(() {
    _search.clear();
    _favoritesOnly = false;
    _ingredient = null;
  });

  void _changeSearch([VoidCallback? change]) {
    setState(change ?? () {});
    scrollToTop(context);
  }

  Widget _buildNotFound(List<Dish> all) {
    if (_favoritesOnly) {
      return EmptyMessage(
        title: tr('Walang nahanap', 'Nothing found'),
        body: tr(
          'Walang ganito sa mga paborito.',
          'It is not in your favorites.',
        ),
        actionLabel: tr('Hanapin sa lahat', 'Search all dishes'),
        onAction: () => setState(() {
          _favoritesOnly = false;
          _ingredient = null;
        }),
      );
    }
    if (_ingredient case final ingredient?) {
      return EmptyMessage(
        title: tr('Walang nahanap', 'Nothing found'),
        body: tr(
          'Walang ganito sa ${ingredient.label}.',
          'It is not in ${ingredient.label}.',
        ),
        actionLabel: tr('Hanapin sa lahat', 'Search all dishes'),
        onAction: () => setState(() => _ingredient = null),
      );
    }
    final same = all.where((dish) => dish.nameKey == _query).firstOrNull;
    final canAdd = same == null && _query.isNotEmpty;
    return EmptyMessage(
      title: tr('Walang nahanap', 'Nothing found'),
      body: same == null
          ? tr('Wala pa ito sa listahan ninyo.', 'It is not on your list yet.')
          : same.hidden
          ? tr(
              'Nakatago ang ${same.name}. Ibalik ito sa Mga ulam.',
              '${same.name} is hidden. Bring it back in Dishes.',
            )
          : tr(
              'Nakalista na ang ${same.name}.',
              '${same.name} is already listed.',
            ),
      actionLabel: canAdd
          ? tr(
              'Idagdag ang "${cleanDishName(_search.text)}"',
              'Add "${cleanDishName(_search.text)}"',
            )
          : null,
      onAction: canAdd ? _addDish : null,
    );
  }

  Widget _buildChoices(int count) => Column(
    children: [
      IngredientFilter(
        selected: _ingredient,
        onChanged: (item) => setState(() => _ingredient = item),
        favorites: _favoritesOnly,
        onFavorites: (on) => setState(() => _favoritesOnly = on),
      ),
      if (widget.askLeftover)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Inset(
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                title: Text(tr('Tirang ulam lang ito', 'These are leftovers')),
                value: _leftover,
                onChanged: (on) => setState(() => _leftover = on),
              ),
            ),
          ),
        ),
      DishCount(count, onClear: _isFiltering && count > 0 ? _clear : null),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: BarTitle(widget.title)),
      body: SafeArea(
        child: Column(
          children: [
            DishSearch(controller: _search, onChanged: _changeSearch),
            Expanded(
              child: StreamBuilder(
                stream: _dishes,
                builder: (context, snapshot) {
                  final all = snapshot.data;
                  if (all == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final dishes = _filter(all);
                  return CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      // These scroll away, so the dishes get the whole screen.
                      SliverToBoxAdapter(child: _buildChoices(dishes.length)),
                      if (dishes.isEmpty)
                        SliverToBoxAdapter(child: _buildNotFound(all))
                      else
                        SliverList.builder(
                          itemCount: dishes.length,
                          itemBuilder: (_, i) => GroupRow(
                            index: i,
                            count: dishes.length,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              leading: DishPicture(dishes[i].mainIngredient),
                              title: Text(dishes[i].name),
                              subtitle: Text(dishes[i].kind),
                              trailing: dishes[i].favorite
                                  ? LineIcon(
                                      Glyph.heart,
                                      filled: true,
                                      size: 20,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .tertiary,
                                      semanticLabel: tr('Paborito', 'Favorite'),
                                    )
                                  : null,
                              onTap: () => Navigator.of(context)
                                  .pop((dish: dishes[i], leftover: _leftover)),
                            ),
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
