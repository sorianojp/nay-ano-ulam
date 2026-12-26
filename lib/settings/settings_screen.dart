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
import '../words.dart';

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
      title: tr('Ilang araw bago ulitin?', 'Repeat after how many days?'),
      body: tr(
        'Hindi muna isa-suggest ang ulam na kaluluto lang.',
        'The app will not suggest a dish you just cooked.',
      ),
      choices: {
        for (final days in _dayChoices) days: ('$days', tr('araw', 'days')),
      },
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
              return EmptyMessage(
                title: tr(
                  'Hindi mabuksan ang settings',
                  'Cannot open the settings',
                ),
                body: tr(
                  'Isara ang app at buksan ulit.',
                  'Close the app and open it again.',
                ),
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
        Inset(
          child: SectionTitle(
            tr('Itsura at wika', 'Look and language'),
            top: 8,
          ),
        ),
        Inset(child: _buildLook(settings)),
        Inset(child: SectionTitle(tr('Mga kainan sa bahay', 'Meals at home'))),
        Inset(
          child: MealSettings(settings: settings, onSave: _save),
        ),
        Inset(child: SectionTitle(tr('Pag-suggest', 'Suggestions'))),
        Inset(
          child: Group(
            children: [
              _buildRow(
                Glyph.calendar,
                tr('Pag-ulit ng ulam', 'Repeating a dish'),
                tr(
                  'Pagkatapos ng ${settings.daysBeforeRepeat} araw',
                  'After ${settings.daysBeforeRepeat} days',
                ),
                () => _chooseDays(settings.daysBeforeRepeat),
                opens: true,
              ),
              _buildRow(
                Glyph.heart,
                tr('Mga paborito', 'Favorites'),
                tr('Mas madalas silang isa-suggest', 'Suggested more often'),
                () => _openFavorites(settings),
                opens: true,
              ),
            ],
          ),
        ),
        Inset(child: SectionTitle(tr('Paalala araw-araw', 'Daily reminders'))),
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
                tr('Mag-save ng backup', 'Save a backup'),
                tr(
                  'Itabi sa Google Drive para hindi mawala',
                  'Keep it safe in Google Drive',
                ),
                () => saveBackup(context, widget.database, widget.now()),
              ),
              _buildRow(
                Glyph.folder,
                tr('Buksan ang backup', 'Open a backup'),
                tr(
                  'Papalitan nito ang laman ng app',
                  'It replaces everything in the app',
                ),
                () => openBackup(context, widget.database, widget.now()),
              ),
            ],
          ),
        ),
        Inset(child: SectionTitle(tr('Tungkol sa app', 'About the app'))),
        Inset(
          child: Group(
            children: [
              _buildRow(
                Glyph.lock,
                'Privacy policy',
                tr(
                  'Nasa phone lang ang data ninyo',
                  'Your data stays on your phone',
                ),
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

  Widget _buildLook(FamilySettings settings) {
    final phoneIsDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Group(
      children: [
        SwitchListTile(
          secondary: const RowIcon(Glyph.moon),
          title: const Text('Dark mode'),
          subtitle: Text(tr('Madilim ang kulay ng app', 'Dark colors')),
          value: settings.darkMode ?? phoneIsDark,
          // The same as the phone means following the phone again.
          onChanged: (on) => _save(
            SettingsCompanion(darkMode: Value(on == phoneIsDark ? null : on)),
          ),
        ),
        SwitchListTile(
          secondary: const RowIcon(Glyph.globe),
          title: const Text('English'),
          subtitle: Text(
            tr('Gawing English ang app', 'Turn off to use Filipino'),
          ),
          value: settings.english,
          onChanged: (on) => _save(SettingsCompanion(english: Value(on))),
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
