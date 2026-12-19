import 'dart:async';
import 'dart:typed_data';

import 'package:con_surv_viewer/app_settings.dart';
import 'package:con_surv_viewer/app_state.dart';
import 'package:con_surv_viewer/cameras/camera.dart';
import 'package:con_surv_viewer/cameras/camera_api.dart';
import 'package:con_surv_viewer/cameras/onvif_command.dart';
import 'package:con_surv_viewer/servers/con_surv_server.dart';
import 'package:con_surv_viewer/servers/server_repository.dart';
import 'package:con_surv_viewer/servers/server_status.dart';
import 'package:con_surv_viewer/servers/server_status_checker.dart';
import 'package:con_surv_viewer/servers/server_status_monitor.dart';
import 'package:con_surv_viewer/servers/server_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Stores the servers in memory instead of on the device.
class InMemoryServerStorage implements ServerStorage {
  InMemoryServerStorage([List<ConSurvServer> servers = const <ConSurvServer>[]]) : storedServers = List<ConSurvServer>.of(servers);

  List<ConSurvServer> storedServers;

  @override
  Future<List<ConSurvServer>> load() async => List<ConSurvServer>.of(storedServers);

  @override
  Future<void> save(List<ConSurvServer> servers) async => storedServers = List<ConSurvServer>.of(servers);
}

/// Answers the check of a server with the status which is defined for the name of the server, without any network.
/// A server whose name has no status stays in the state "checking", because its check never ends.
class FixedServerStatusChecker implements ServerStatusChecker {
  FixedServerStatusChecker(this.statusesByServerName);

  final Map<String, ServerStatus> statusesByServerName;

  @override
  Future<ServerStatus> check(ConSurvServer server) {
    final ServerStatus? status = statusesByServerName[server.name];
    return status == null ? Completer<ServerStatus>().future : Future<ServerStatus>.value(status);
  }
}

/// A server in every state which the status-indicator can show, with fixed values, so that screenshots which show
/// them are identical in every testrun.
const List<ConSurvServer> exampleServers = <ConSurvServer>[
  ConSurvServer(id: 'server1', name: 'Home', url: 'https://surveillance.example.com', accessToken: 'consurv_0123456789abcdef'),
  ConSurvServer(id: 'server2', name: 'Office', url: 'https://office.example.com', accessToken: 'consurv_fedcba9876543210'),
  ConSurvServer(id: 'server3', name: 'Holiday home', url: 'https://holiday-home.example.com', accessToken: 'consurv_00112233aabbccdd'),
  ConSurvServer(id: 'server4', name: 'Garage', url: 'http://192.168.1.20', accessToken: 'consurv_99887766ffeeddcc'),
];

/// The statuses of [exampleServers]: available, access failed, unreachable and checking.
final Map<String, ServerStatus> exampleStatuses = <String, ServerStatus>{
  'Home': ServerStatus.available,
  'Office': ServerStatus.accessFailed(ServerProblem.accessTokenNotAccepted, '401'),
  'Holiday home': ServerStatus.unreachable(ServerProblem.notReachable, 'SocketException: Connection refused'),
};

/// The cameras which [FakeCameraApi] reports: one in every state which the camera-list can show.
const List<Camera> exampleCameras = <Camera>[
  Camera(id: 'c1', name: 'Front door', state: CameraState.currentlyRecording, supportsPtzViaOnvif: true),
  Camera(id: 'c2', name: 'Garden', state: CameraState.idle),
  Camera(id: 'c3', name: 'Garage', state: CameraState.unavailable),
];

/// Answers the requests for the cameras with fixed values, without any network. The preview of a camera is a plain
/// image whose color depends on the camera, except for the camera "c3", whose preview can not be loaded.
class FakeCameraApi implements CameraApi {
  FakeCameraApi({this.cameras = exampleCameras, this.listingError});

  final List<Camera> cameras;

  /// If set, listing the cameras fails with this message.
  final String? listingError;

  @override
  Future<List<Camera>> listCameras() async {
    if (listingError != null) {
      throw ConSurvApiException(listingError!);
    }
    return cameras;
  }

  @override
  Future<Uint8List> loadPreview(String cameraId) async {
    if (cameraId == 'c3') {
      throw const ConSurvApiException('Unexpected status 404');
    }
    final img.Image image = img.Image(width: 160, height: 90);
    img.fill(image, color: cameraId == 'c1' ? img.ColorRgb8(70, 110, 160) : img.ColorRgb8(110, 150, 90));
    return img.encodePng(image);
  }

  @override
  LiveStreamSource liveStreamOf(String cameraId) {
    return LiveStreamSource(uri: Uri.parse('https://surveillance.example.com/stream/$cameraId.m3u8'), headers: const <String, String>{});
  }

  /// The commands which were run, in the order of their execution.
  final List<OnvifCommand> runCommands = <OnvifCommand>[];

  /// If set, running a command fails with this message.
  String? commandError;

  @override
  Future<void> runOnvifCommand(String cameraId, OnvifCommand command) async {
    if (commandError != null) {
      throw ConSurvApiException(commandError!);
    }
    runCommands.add(command);
  }
}

/// Replaces the video-player of the live stream, which needs the platform, by a text which names the stream.
Widget fakeLiveStreamBuilder(BuildContext context, LiveStreamSource source) {
  return Center(child: Text('Live stream: ${source.uri}', textDirection: TextDirection.ltr));
}

/// Creates the state of the app with the given servers and the statuses which their checks report. The settings are
/// stored in memory, so that no platform-channel is needed.
Future<AppState> createTestAppState({
  List<ConSurvServer> servers = const <ConSurvServer>[],
  Map<String, ServerStatus> statuses = const <String, ServerStatus>{},
  CameraApi? cameraApi,
}) async {
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  final AppSettings settings = await AppSettings.load();
  final ServerRepository repository = await ServerRepository.load(InMemoryServerStorage(servers));
  return AppState(
    settings: settings,
    servers: repository,
    serverStatuses: ServerStatusMonitor(repository, FixedServerStatusChecker(statuses)),
    cameraApis: (ConSurvServer server) => cameraApi ?? FakeCameraApi(),
    liveStreamBuilder: fakeLiveStreamBuilder,
  );
}
