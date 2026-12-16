import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';
import 'export_settings_screen.dart';
import 'home_screen.dart';

/// Top-level 2-tab shell connecting Expenses (Home) and Export & Settings.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.databaseService,
    required this.settingsService,
  });

  final DatabaseService databaseService;
  final SettingsService settingsService;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  int _refreshSignal = 0;
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  void _onMonthChanged(DateTime month) {
    setState(() {
      _selectedMonth = DateTime(month.year, month.month);
    });
  }

  void _notifyReceiptsMutated() {
    setState(() => _refreshSignal++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(
            databaseService: widget.databaseService,
            settingsService: widget.settingsService,
            selectedMonth: _selectedMonth,
            onMonthChanged: _onMonthChanged,
            onReceiptsMutated: _notifyReceiptsMutated,
            refreshSignal: _refreshSignal,
          ),
          ExportSettingsScreen(
            databaseService: widget.databaseService,
            settingsService: widget.settingsService,
            selectedMonth: _selectedMonth,
            onMonthChanged: _onMonthChanged,
            refreshSignal: _refreshSignal,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: l10n.tabExpenses,
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune_outlined),
            selectedIcon: const Icon(Icons.tune_rounded),
            label: l10n.tabExportSettings,
          ),
        ],
      ),
    );
  }
}
