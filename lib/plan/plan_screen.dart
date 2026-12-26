import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../widgets/bar_title.dart';
import 'week_tab.dart';
import '../words.dart';

/// The plan for the next days.
class PlanScreen extends StatefulWidget {
  const PlanScreen({
    super.key,
    required this.database,
    required this.now,
    required this.settings,
  });

  final AppDatabase database;
  final DateTime Function() now;
  final FamilySettings settings;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late final AppLifecycleListener _lifecycle;
  late DateTime _now = widget.now();

  @override
  void initState() {
    super.initState();
    // The app may stay open in the background until the next day.
    _lifecycle = AppLifecycleListener(
      onResume: () => setState(() => _now = widget.now()),
    );
  }

  /// Also when the family comes back from another tab.
  @override
  void didUpdateWidget(PlanScreen old) {
    super.didUpdateWidget(old);
    _now = widget.now();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = dayOf(_now);
    return Scaffold(
      appBar: AppBar(title: BarTitle(tr('Plano ng linggo', 'Week plan'))),
      // A new day starts new streams.
      body: WeekTab(
        key: ValueKey(today),
        database: widget.database,
        now: _now,
        settings: widget.settings,
      ),
    );
  }
}
