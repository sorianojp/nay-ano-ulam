import 'package:material_ui/material_ui.dart';

import 'data/database.dart';
import 'home_screen.dart';
import 'reminders/alarm_screen.dart';
import 'theme.dart';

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

class NayAnoUlamApp extends StatelessWidget {
  const NayAnoUlamApp({
    super.key,
    required this.database,
    this.now = DateTime.now,
  });

  final AppDatabase database;

  /// Tests replace this to choose the date.
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      // Follows the phone's own light or dark setting.
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      builder: (context, child) => AnnotatedRegion(
        value: systemBars(Theme.of(context).colorScheme),
        child: child!,
      ),
      home: HomeScreen(database: database, now: now),
    );
  }
}
