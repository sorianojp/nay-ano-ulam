import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../widgets/bar_title.dart';
import '../widgets/choice_sheet.dart';
import '../widgets/dish_picture.dart';
import '../widgets/empty_message.dart';
import '../widgets/group.dart';
import '../widgets/inset.dart';
import '../widgets/line_icon.dart';
import '../widgets/section_title.dart';
import 'backup_actions.dart';
import 'favorites_screen.dart';
import 'meal_settings.dart';
import 'privacy_screen.dart';
import 'reminder_settings.dart';

const _dayChoices = [3, 5, 7, 10, 14];

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.database, required this.now});

  final AppDatabase database;
  final DateTime Function() now;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final _settings = widget.database.watchSettings();

  void _save(SettingsCompanion changes) =>
      widget.database.saveSettings(changes);

  Future<void> _chooseDays(int chosen) async {
    final days = await showChoiceSheet(
      context,
      title: 'Ilang araw bago ulitin?',
      body: 'Hindi muna isa-suggest ang ulam na kaluluto lang.',
      choices: {for (final days in _dayChoices) days: ('$days', 'araw')},
      chosen: chosen,
    );
    if (days != null) _save(SettingsCompanion(daysBeforeRepeat: Value(days)));
  }

  Future<void> _openFavorites(FamilySettings settings) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) =>
              FavoritesScreen(database: widget.database, meals: settings.meals),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const BarTitle('Settings')),
      body: SafeArea(
        child: StreamBuilder(
          stream: _settings,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const EmptyMessage(
                title: 'Hindi mabuksan ang settings',
                body: 'Isara ang app at buksan ulit.',
              );
            }
            final settings = snapshot.data;
            if (settings == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return _buildSettings(settings);
          },
        ),
      ),
    );
  }

  Widget _buildSettings(FamilySettings settings) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const Inset(child: SectionTitle('Mga kainan sa bahay', top: 8)),
        Inset(
          child: MealSettings(settings: settings, onSave: _save),
        ),
        const Inset(child: SectionTitle('Pag-suggest')),
        Inset(
          child: Group(
            children: [
              _buildRow(
                Glyph.calendar,
                'Pag-ulit ng ulam',
                'Pagkatapos ng ${settings.daysBeforeRepeat} araw',
                () => _chooseDays(settings.daysBeforeRepeat),
                opens: true,
              ),
              _buildRow(
                Glyph.heart,
                'Mga paborito',
                'Mas madalas silang isa-suggest',
                () => _openFavorites(settings),
                opens: true,
              ),
            ],
          ),
        ),
        const Inset(child: SectionTitle('Paalala araw-araw')),
        Inset(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: ReminderSettings(settings: settings, onSave: _save),
          ),
        ),
        const Inset(child: SectionTitle('Backup')),
        Inset(
          child: Group(
            children: [
              _buildRow(
                Glyph.save,
                'Mag-save ng backup',
                'Itabi sa Google Drive para hindi mawala',
                () => saveBackup(context, widget.database, widget.now()),
              ),
              _buildRow(
                Glyph.folder,
                'Buksan ang backup',
                'Papalitan nito ang laman ng app',
                () => openBackup(context, widget.database, widget.now()),
              ),
            ],
          ),
        ),
        const Inset(child: SectionTitle('Tungkol sa app')),
        Inset(
          child: Group(
            children: [
              _buildRow(
                Glyph.lock,
                'Privacy policy',
                'Nasa phone lang ang data ninyo',
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const PrivacyScreen(),
                  ),
                ),
                opens: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// A row that [opens] more choices has an arrow.
  Widget _buildRow(
    Glyph icon,
    String title,
    String about,
    VoidCallback onTap, {
    bool opens = false,
  }) => ListTile(
    leading: RowIcon(icon),
    title: Text(title),
    subtitle: Text(about),
    trailing: opens ? const LineIcon(Glyph.chevronRight, size: 20) : null,
    onTap: onTap,
  );
}
