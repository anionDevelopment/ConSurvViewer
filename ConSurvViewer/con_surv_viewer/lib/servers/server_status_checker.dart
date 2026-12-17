import 'dart:async';
import 'dart:io';

import 'con_surv_api.dart';
import 'con_surv_server.dart';
import 'server_status.dart';

/// Checks whether a configured ConSurv-server can be used by the app.
///
/// This is an interface so that the tests can replace the check (which needs the network) by fixed results.
abstract interface class ServerStatusChecker {
  Future<ServerStatus> check(ConSurvServer server);
}

/// Checks a ConSurv-server by requesting the list of its cameras with the access-token of the server.
///
/// That request is used because it requires authentication and is allowed for an access-token, so it answers both
/// questions at once: whether the server is reachable and whether it accepts the access-token. (The requests of the
/// "UserController" of ConSurv are not allowed for an access-token, so none of them could answer the second question.)
class ConSurvServerStatusChecker implements ServerStatusChecker {
  ConSurvServerStatusChecker({this.timeout = const Duration(seconds: 10)});

  /// How long the check waits for the server.
  final Duration timeout;

  @override
  Future<ServerStatus> check(ConSurvServer server) async {
    final Uri? uri = conSurvApiUri(server, 'CameraController/Cameras');
    if (uri == null) {
      return ServerStatus.unreachable(ServerProblem.invalidUrl, server.url);
    }
    final HttpClient client = HttpClient()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request = await client.getUrl(uri).timeout(timeout);
      request.headers.set(accessTokenHeaderName, server.accessToken);
      final HttpClientResponse response = await request.close().timeout(timeout);
      await response.drain<void>();
      if (response.statusCode == HttpStatus.ok) {
        return ServerStatus.available;
      }
      if (response.statusCode == HttpStatus.unauthorized || response.statusCode == HttpStatus.forbidden) {
        return ServerStatus.accessFailed(ServerProblem.accessTokenNotAccepted, '${response.statusCode}');
      }
      return ServerStatus.unreachable(ServerProblem.unexpectedStatus, '${response.statusCode}');
    } on TlsException catch (exception) {
      return ServerStatus.accessFailed(ServerProblem.tls, '$exception');
    } on TimeoutException {
      return ServerStatus.unreachable(ServerProblem.timeout, '${timeout.inSeconds} s');
    } on SocketException catch (exception) {
      return ServerStatus.unreachable(ServerProblem.notReachable, '$exception');
    } on HttpException catch (exception) {
      return ServerStatus.unreachable(ServerProblem.requestFailed, '$exception');
    } finally {
      client.close(force: true);
    }
  }
}
