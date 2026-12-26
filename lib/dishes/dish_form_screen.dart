import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../widgets/ask_sheet.dart';
import '../widgets/bar_title.dart';
import '../widgets/dish_picture.dart';
import '../widgets/ingredient_filter.dart';
import '../widgets/line_icon.dart';
import '../widgets/meal_picker.dart';
import '../widgets/scroll_to_top.dart';
import '../widgets/section_title.dart';
import '../words.dart';

enum _Leave { save, discard, stay }

/// Adds a dish, or edits [dish] when it is given.
/// Closes with the saved name, or null when nothing was saved.
class DishFormScreen extends StatefulWidget {
  const DishFormScreen({
    super.key,
    required this.database,
    this.dish,
    this.newName,
    this.newMeal,
  });

  final AppDatabase database;
  final Dish? dish;

  /// Filled in already for a new dish that was not found in a list.
  final String? newName;
  final Meal? newMeal;

  @override
  State<DishFormScreen> createState() => _DishFormScreenState();
}

class _DishFormScreenState extends State<DishFormScreen> {
  late final _name = TextEditingController(
    text: widget.dish?.name ?? widget.newName,
  );
  late Set<Meal> _meals = {
    ...widget.dish?.meals ??
        switch (widget.newMeal) {
          Meal.almusal => {Meal.almusal},
          Meal.merienda => {Meal.merienda},
          _ => {Meal.tanghalian, Meal.hapunan},
        },
  };
  late MainIngredient? _mainIngredient = widget.dish?.mainIngredient;
  late CookingStyle? _style = widget.dish?.style;
  late bool _favorite = widget.dish?.favorite ?? false;

  String? _nameError;
  String? _ingredientError;
  bool _changed = false;
  final _ingredientKey = GlobalKey();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) => setState(() {
    change();
    _changed = true;
  });

  Future<void> _save() async {
    final name = cleanDishName(_name.text);
    setState(() {
      _nameError = name.isEmpty
          ? tr('Ilagay ang pangalan ng ulam.', 'Enter the name of the dish.')
          : null;
      _ingredientError = _mainIngredient == null
          ? tr('Piliin ang pangunahing sangkap.', 'Choose the main ingredient.')
          : null;
    });
    if (_nameError != null || _ingredientError != null) {
      // What is missing may have been scrolled away.
      if (_nameError != null) {
        scrollToTop(context);
      } else if (_ingredientKey.currentContext case final section?) {
        await Scrollable.ensureVisible(section);
      }
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.database.saveDish(
        id: widget.dish?.id,
        name: name,
        meals: _meals,
        mainIngredient: _mainIngredient!,
        style: _style ?? CookingStyle.iba,
        favorite: _favorite,
      );
      if (mounted) Navigator.of(context).pop(name);
    } on DuplicateDishException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _nameError = e.existing.hidden
            ? tr(
                'Nakatago ang ${e.existing.name}. Ibalik na lang ito.',
                '${e.existing.name} is hidden. Bring it back instead.',
              )
            : tr(
                'Nasa listahan na ang ${e.existing.name}.',
                '${e.existing.name} is already on the list.',
              );
      });
      scrollToTop(context);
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

  Future<void> _confirmLeave() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final answer = await askSheet(
      context,
      title: tr('Hindi pa naka-save', 'Not saved yet'),
      body: tr(
        'Mawawala ang mga binago mo kapag umalis ka.',
        'You will lose your changes if you leave.',
      ),
      answer: (tr('I-save', 'Save'), _Leave.save),
      others: [
        (tr('Ituloy ang pag-edit', 'Keep editing'), _Leave.stay),
        (tr('Huwag i-save', 'Do not save'), _Leave.discard),
      ],
      danger: _Leave.discard,
    );
    if (!mounted) return;
    switch (answer) {
      case _Leave.save:
        await _save();
      case _Leave.discard:
        Navigator.of(context).pop();
      case _Leave.stay || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<String>(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: BarTitle(
            widget.dish == null
                ? tr('Bagong ulam', 'New dish')
                : tr('I-edit ang ulam', 'Edit dish'),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: _buildFields(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(tr('I-save ang ulam', 'Save dish')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          maxLength: maxDishName,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => _change(() => _nameError = null),
          decoration: InputDecoration(
            labelText: tr('Pangalan ng ulam', 'Name of the dish'),
            errorText: _nameError,
            errorMaxLines: 3,
          ),
          // The count only matters when the name gets too long.
          buildCounter:
              (_, {required currentLength, required isFocused, maxLength}) =>
                  currentLength < maxDishName - 10
                  ? null
                  : Text('$currentLength/$maxLength'),
        ),
        _Section(
          title: tr('Kailan ito kinakain?', 'When do you eat it?'),
          child: MealPicker(
            selected: _meals,
            onChanged: (meals) => _change(() => _meals = meals),
          ),
        ),
        _Section(
          key: _ingredientKey,
          title: tr('Pangunahing sangkap', 'Main ingredient'),
          error: _ingredientError,
          child: _buildPictures(
            values: MainIngredient.values,
            minWidth: 72,
            picture: DishPicture.new,
            label: (item) => item.shortLabel,
            chosen: _mainIngredient,
            onTap: (item) => _change(() {
              _mainIngredient = item;
              _ingredientError = null;
            }),
          ),
        ),
        _Section(
          title: tr(
            'Uri ng luto (puwedeng laktawan)',
            'Way of cooking (you can skip this)',
          ),
          child: _buildPictures(
            values: CookingStyle.values,
            minWidth: 74,
            picture: _StylePicture.new,
            label: (item) => item.label,
            chosen: _style,
            // A second tap takes the choice away.
            onTap: (item) =>
                _change(() => _style = _style == item ? null : item),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            secondary: const RowIcon(Glyph.heart),
            title: Text(tr('Paborito ng pamilya', 'Family favorite')),
            value: _favorite,
            onChanged: (on) => _change(() => _favorite = on),
          ),
        ),
      ],
    );
  }

  Widget _buildPictures<T>({
    required List<T> values,
    required double minWidth,
    required Widget Function(T) picture,
    required String Function(T) label,
    required T? chosen,
    required ValueChanged<T> onTap,
  }) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.4,
    child: LayoutBuilder(
      builder: (context, box) {
        final columns = (box.maxWidth ~/ minWidth).clamp(3, 6);
        return Wrap(
          children: [
            for (final item in values)
              SizedBox(
                width: box.maxWidth / columns,
                child: PictureChoice(
                  picture: picture(item),
                  label: label(item),
                  isChosen: chosen == item,
                  onTap: () => onTap(item),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _StylePicture extends StatelessWidget {
  const _StylePicture(this.style);

  final CookingStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: LineIcon(styleIcon(style), color: colors.primary),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.title,
    required this.child,
    this.error,
  });

  final String title;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title, top: 24),
        // Above the choices, so it shows without scrolling past them.
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        Card(
          child: Padding(padding: const EdgeInsets.all(8), child: child),
        ),
      ],
    );
  }
}
