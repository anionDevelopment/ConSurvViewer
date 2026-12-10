import 'dart:async';
import 'dart:io';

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

  /// The major-version of the api of ConSurv which the app uses.
  static const int apiMajorVersion = 3;

  /// The name of the http-header in which ConSurv expects the access-token.
  static const String accessTokenHeaderName = 'X-AccessToken';

  /// How long the check waits for the server.
  final Duration timeout;

  @override
  Future<ServerStatus> check(ConSurvServer server) async {
    final Uri? baseUri = Uri.tryParse(server.url);
    if (baseUri == null || !(baseUri.isScheme('http') || baseUri.isScheme('https')) || baseUri.host.isEmpty) {
      return ServerStatus.unreachable('The url "${server.url}" is not a valid http- or https-url.');
    }
    final Uri uri = baseUri.replace(
      path: '${_withoutTrailingSlash(baseUri.path)}/API/v$apiMajorVersion/CameraController/Cameras',
    );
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
        return ServerStatus.accessFailed('The server did not accept the access-token (status ${response.statusCode}).');
      }
      return ServerStatus.unreachable('The server answered with the unexpected status ${response.statusCode}.');
    } on TlsException catch (exception) {
      return ServerStatus.accessFailed('The tls-connection could not be established: ${exception.message}');
    } on TimeoutException {
      return ServerStatus.unreachable('The server did not answer within ${timeout.inSeconds} seconds.');
    } on SocketException catch (exception) {
      return ServerStatus.unreachable('The server is not reachable: ${exception.message}');
    } on HttpException catch (exception) {
      return ServerStatus.unreachable('The request failed: ${exception.message}');
    } finally {
      client.close(force: true);
    }
  }

  static String _withoutTrailingSlash(String path) {
    return path.endsWith('/') ? path.substring(0, path.length - 1) : path;
  }
}
