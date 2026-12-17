import 'app_settings.dart';
import 'cameras/camera_api.dart';
import 'cameras/live_stream_player.dart';
import 'servers/server_repository.dart';
import 'servers/server_status_monitor.dart';

/// The state which the whole app shares: the settings, the configured servers and their current status. It is
/// created once when the app starts (see "main.dart") and handed to every page, so that every page works on the same
/// state and a test can hand over a state with fixed values.
class AppState {
  const AppState({
    required this.settings,
    required this.servers,
    required this.serverStatuses,
    required this.cameraApis,
    required this.liveStreamBuilder,
  });

  final AppSettings settings;

  final ServerRepository servers;

  final ServerStatusMonitor serverStatuses;

  /// Creates the access to the cameras of a server.
  final CameraApiFactory cameraApis;

  /// Creates the widget which plays a live stream.
  final LiveStreamBuilder liveStreamBuilder;
}
