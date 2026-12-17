import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'app_settings.dart';
import 'app_state.dart';
import 'app_theme.dart';
import 'cameras/camera_api.dart';
import 'cameras/live_stream_player.dart';
import 'home_page.dart';
import 'l10n/generated/app_localizations.dart';
import 'security/user_certificates.dart';
import 'servers/server_repository.dart';
import 'servers/server_status_checker.dart';
import 'servers/server_status_monitor.dart';
import 'servers/server_storage.dart';

/// The texts of the app ([AppLocalizations]) together with the texts of the widgets of "material_ui". The delegates of
/// the generated [AppLocalizations.localizationsDelegates] are not usable for the latter, because they belong to the
/// widgets of "package:flutter/material.dart".
const List<LocalizationsDelegate<dynamic>> localizationsDelegatesOfTheApp = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Applies to every connection of the app and has to happen before the first one is opened.
  await trustUserCertificates(SecurityContext.defaultContext);
  final AppSettings settings = await AppSettings.load();
  final ServerRepository servers = await ServerRepository.load(DeviceServerStorage());
  final ServerStatusMonitor serverStatuses = ServerStatusMonitor(servers, ConSurvServerStatusChecker());
  runApp(
    ConSurvViewer(
      state: AppState(
        settings: settings,
        servers: servers,
        serverStatuses: serverStatuses,
        cameraApis: ConSurvCameraApi.new,
        liveStreamBuilder: LiveStreamPlayer.build,
      ),
    ),
  );
}

/// The app itself. It rebuilds (via the [ListenableBuilder] on the settings) whenever a setting changes, so switching
/// the theme-mode or the language on the settings-page applies it to the whole app immediately.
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
          title: 'ConSurv viewer',
          theme: buildThemeOfTheApp(Brightness.light),
          darkTheme: buildThemeOfTheApp(Brightness.dark),
          themeMode: state.settings.themeMode,
          locale: state.settings.locale,
          localizationsDelegates: localizationsDelegatesOfTheApp,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomePage(state: state),
        );
      },
    );
  }
}
