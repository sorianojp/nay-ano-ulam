import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/meal_times.dart';
import '../theme.dart';
import '../widgets/pot.dart';
import '../words.dart';

const _channel = MethodChannel('nay_ano_ulam/alarm_screen');

/// The alarm on the whole screen, also when the phone is locked. The phone
/// opens it by itself, without the rest of the app.
class AlarmApp extends StatelessWidget {
  const AlarmApp({super.key, required this.route, this.now = DateTime.now});

  /// What AlarmActivity.kt sends, with the title and body of the alarm and
  /// the [AlarmLook].
  final String route;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final text = Uri.parse(route).queryParameters;
    final time = now();
    isEnglish = text['english'] == 'true';
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeModeFor(bool.tryParse(text['dark'] ?? '')),
      // Not the route above, which is only a way to send the text.
      initialRoute: '/',
      builder: (context, child) => AnnotatedRegion(
        value: systemBars(Theme.of(context).colorScheme),
        child: child!,
      ),
      home: AlarmScreen(
        time: clockLabel(time.hour * 60 + time.minute),
        title: text['title'] ?? '',
        body: text['body'] ?? '',
      ),
    );
  }
}

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({
    super.key,
    required this.time,
    required this.title,
    required this.body,
  });

  final String time;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          time,
                          style: theme.textTheme.displayMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Pot(
                        size: MediaQuery.sizeOf(context).height < 700
                            ? 112
                            : 168,
                        happy: true,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        body,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                spacing: 8,
                children: [
                  // Easy to press with wet hands or half asleep.
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(72),
                      textStyle: theme.textTheme.titleLarge,
                    ),
                    onPressed: () => _channel.invokeMethod<void>('stop'),
                    child: Text(tr('Itigil', 'Stop')),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => _channel.invokeMethod<void>('openApp'),
                    child: Text(tr('Buksan ang app', 'Open the app')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
