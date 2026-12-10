import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'app_state.dart';
import 'app_theme.dart';
import 'home_page.dart';
import 'servers/server_repository.dart';
import 'servers/server_status_checker.dart';
import 'servers/server_status_monitor.dart';
import 'servers/server_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppSettings settings = await AppSettings.load();
  final ServerRepository servers = await ServerRepository.load(DeviceServerStorage());
  final ServerStatusMonitor serverStatuses = ServerStatusMonitor(servers, ConSurvServerStatusChecker());
  runApp(ConSurvViewer(state: AppState(settings: settings, servers: servers, serverStatuses: serverStatuses)));
}

/// The app itself. It rebuilds (via the [ListenableBuilder] on the settings) whenever a setting changes, so switching
/// the theme-mode on the settings-page re-applies the theme to the whole app immediately.
///
/// On Android the app is drawn edge-to-edge (below the status- and the navigation-bar), which is what Flutter does by
/// default; the content of every page is kept out of those areas by a [SafeArea] around the body of its [Scaffold].
class ConSurvViewer extends StatelessWidget {
  const ConSurvViewer({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state.settings,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'ConSurvViewer',
          theme: buildThemeOfTheApp(Brightness.light),
          darkTheme: buildThemeOfTheApp(Brightness.dark),
          themeMode: state.settings.themeMode,
          home: HomePage(state: state),
        );
      },
    );
  }
}
