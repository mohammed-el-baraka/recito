import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'screens/app_shell.dart';
import 'services/database_service.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsService = SettingsService();
  await settingsService.init();

  final databaseService = DatabaseService();

  runApp(
    RecitoApp(
      databaseService: databaseService,
      settingsService: settingsService,
    ),
  );
}

/// Root widget for Recito, opening directly to the expenses dashboard.
class RecitoApp extends StatelessWidget {
  const RecitoApp({
    super.key,
    required this.databaseService,
    required this.settingsService,
  });

  final DatabaseService databaseService;
  final SettingsService settingsService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsService,
      builder: (context, _) {
        return MaterialApp(
          title: 'Recito',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsService.themeMode,
          locale: settingsService.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AppShell(
            databaseService: databaseService,
            settingsService: settingsService,
          ),
        );
      },
    );
  }
}
