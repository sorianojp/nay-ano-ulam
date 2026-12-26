import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/database.dart';
import 'data/phone.dart';
import 'dishes/dishes_screen.dart';
import 'plan/plan_screen.dart';
import 'reminders/reminder_keeper.dart';
import 'report/report_screen.dart';
import 'today/today_screen.dart';
import 'welcome/welcome_screen.dart';
import 'widgets/bottom_bar.dart';
import 'widgets/empty_message.dart';
import 'widgets/line_icon.dart';
import 'words.dart';

/// Shows the first-open screens once, then the tabs of the app.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.database, required this.now});

  final AppDatabase database;
  final DateTime Function() now;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _settings = widget.database.watchSettings();
  late final _reminders = ReminderKeeper(widget.database, widget.now);
  late final StreamSubscription<void> _reminderTaps;

  int _tab = 0;

  /// A tab starts when it is first opened, then keeps its place and what was
  /// typed in it.
  final _opened = {0};
  final _scrolls = List.generate(_tabs.length, (_) => ScrollController());

  static List<BottomTab> get _tabs => [
    (icon: Glyph.cutlery, label: tr('Ngayon', 'Today')),
    (icon: Glyph.calendar, label: tr('Plano', 'Plan')),
    (icon: Glyph.bowl, label: tr('Mga ulam', 'Dishes')),
    (icon: Glyph.bars, label: 'Report'),
  ];

  @override
  void initState() {
    super.initState();
    _reminders.start();
    _reminderTaps = phone.reminderTaps.listen((_) => _openToday());
  }

  @override
  void dispose() {
    _reminderTaps.cancel();
    _reminders.dispose();
    for (final scroll in _scrolls) {
      scroll.dispose();
    }
    super.dispose();
  }

  /// Closes other screens, but not a dish form with unsaved changes.
  void _openToday() {
    Navigator.of(context).popUntil(
      (route) =>
          route.isFirst || route.popDisposition == RoutePopDisposition.doNotPop,
    );
    _openTab(0);
  }

  /// Tapping the open tab again goes back to its top.
  void _openTab(int tab) {
    if (tab == _tab) {
      for (final position in _scrolls[tab].positions) {
        position.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _tab = tab;
      _opened.add(tab);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _settings,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: EmptyMessage(
                title: tr('Hindi mabuksan ang app', 'Cannot open the app'),
                body: tr(
                  'Isara ang app at buksan ulit.',
                  'Close the app and open it again.',
                ),
              ),
            ),
          );
        }
        final settings = snapshot.data;
        if (settings == null) return const Scaffold();
        if (!settings.welcomed) {
          return WelcomeScreen(
            database: widget.database,
            now: widget.now,
            settings: settings,
          );
        }
        return _buildTabs(settings);
      },
    );
  }

  Widget _buildTabs(FamilySettings settings) {
    return Scaffold(
      // The page goes on behind the floating bar.
      extendBody: true,
      body: Builder(
        builder: (context) {
          final phone = MediaQuery.of(context);
          return MediaQuery(
            // Buttons and messages of a tab stay above the bar.
            data: phone.copyWith(
              viewPadding: phone.viewPadding.copyWith(
                bottom: phone.padding.bottom,
              ),
            ),
            child: IndexedStack(
              index: _tab,
              children: [
                for (var tab = 0; tab < _tabs.length; tab++)
                  if (_opened.contains(tab))
                    PrimaryScrollController(
                      controller: _scrolls[tab],
                      // A tab's messages stay in that tab.
                      child: ScaffoldMessenger(child: _buildTab(tab, settings)),
                    )
                  else
                    const SizedBox.shrink(),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomBar(
        tabs: _tabs,
        selected: _tab,
        onSelected: _openTab,
      ),
    );
  }

  Widget _buildTab(int tab, FamilySettings settings) => switch (tab) {
    0 => TodayScreen(
      database: widget.database,
      now: widget.now,
      settings: settings,
      onReport: () => _openTab(3),
    ),
    1 => PlanScreen(
      database: widget.database,
      now: widget.now,
      settings: settings,
    ),
    2 => DishesScreen(database: widget.database),
    _ => ReportScreen(database: widget.database, now: widget.now),
  };
}
