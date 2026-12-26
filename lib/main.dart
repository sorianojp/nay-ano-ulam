import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/database.dart';
import 'home_screen.dart';
import 'reminders/alarm_screen.dart';
import 'theme.dart';
import 'words.dart';

void main() {
  runApp(NayAnoUlamApp(database: AppDatabase()));
}

/// Started by AlarmActivity.kt when a meal alarm rings.
@pragma('vm:entry-point')
void alarmMain() {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  runApp(AlarmApp(route: binding.platformDispatcher.defaultRouteName));
}

const appName = 'Nay, Ano Ulam?';

class NayAnoUlamApp extends StatefulWidget {
  const NayAnoUlamApp({
    super.key,
    required this.database,
    this.now = DateTime.now,
  });

  final AppDatabase database;

  /// Tests replace this to choose the date.
  final DateTime Function() now;

  @override
  State<NayAnoUlamApp> createState() => _NayAnoUlamAppState();
}

class _NayAnoUlamAppState extends State<NayAnoUlamApp> {
  late final StreamSubscription<FamilySettings> _settings;
  bool? _dark;

  @override
  void initState() {
    super.initState();
    isEnglish = false;
    _settings = widget.database.watchSettings().listen(
      _follow,
      // HomeScreen shows the problem.
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    _settings.cancel();
    super.dispose();
  }

  void _follow(FamilySettings settings) {
    final isNewLanguage = settings.english != isEnglish;
    if (!isNewLanguage && settings.darkMode == _dark) return;
    setState(() {
      _dark = settings.darkMode;
      isEnglish = settings.english;
    });
    if (isNewLanguage) (context as Element).visitChildren(_rebuild);
  }

  /// Every open page changes its words but stays where it is.
  void _rebuild(Element element) {
    element
      ..markNeedsBuild()
      ..visitChildren(_rebuild);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeModeFor(_dark),
      builder: (context, child) => AnnotatedRegion(
        value: systemBars(Theme.of(context).colorScheme),
        child: child!,
      ),
      home: HomeScreen(database: widget.database, now: widget.now),
    );
  }
}
