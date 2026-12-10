import 'app_settings.dart';
import 'servers/server_repository.dart';
import 'servers/server_status_monitor.dart';

/// The state which the whole app shares: the settings, the configured servers and their current status. It is
/// created once when the app starts (see "main.dart") and handed to every page, so that every page works on the same
/// state and a test can hand over a state with fixed values.
class AppState {
  const AppState({required this.settings, required this.servers, required this.serverStatuses});

  final AppSettings settings;

  final ServerRepository servers;

  final ServerStatusMonitor serverStatuses;
}
