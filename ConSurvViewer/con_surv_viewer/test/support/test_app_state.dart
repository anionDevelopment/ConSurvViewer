import 'dart:async';

import 'package:con_surv_viewer/app_settings.dart';
import 'package:con_surv_viewer/app_state.dart';
import 'package:con_surv_viewer/servers/con_surv_server.dart';
import 'package:con_surv_viewer/servers/server_repository.dart';
import 'package:con_surv_viewer/servers/server_status.dart';
import 'package:con_surv_viewer/servers/server_status_checker.dart';
import 'package:con_surv_viewer/servers/server_status_monitor.dart';
import 'package:con_surv_viewer/servers/server_storage.dart';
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

/// Creates the state of the app with the given servers and the statuses which their checks report. The settings are
/// stored in memory, so that no platform-channel is needed.
Future<AppState> createTestAppState({
  List<ConSurvServer> servers = const <ConSurvServer>[],
  Map<String, ServerStatus> statuses = const <String, ServerStatus>{},
}) async {
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  final AppSettings settings = await AppSettings.load();
  final ServerRepository repository = await ServerRepository.load(InMemoryServerStorage(servers));
  return AppState(
    settings: settings,
    servers: repository,
    serverStatuses: ServerStatusMonitor(repository, FixedServerStatusChecker(statuses)),
  );
}
