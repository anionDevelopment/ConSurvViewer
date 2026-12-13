import 'dart:io';

import 'package:con_surv_viewer/servers/con_surv_server.dart';
import 'package:con_surv_viewer/servers/server_status.dart';
import 'package:con_surv_viewer/servers/server_status_checker.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests the check against a local http-server which plays the role of a ConSurv-server.
void main() {
  late HttpServer server;
  late int answeredStatus;
  late List<HttpRequest> receivedRequests;

  setUp(() async {
    // The test-binding (see "test/flutter_test_config.dart") replaces every HttpClient by one which answers every
    // request with 400, so that a widget-test never uses the network. This test needs a real HttpClient, because it
    // talks to a local server.
    final HttpOverrides? overridesOfTheTestBinding = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overridesOfTheTestBinding);
    answeredStatus = HttpStatus.ok;
    receivedRequests = <HttpRequest>[];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((HttpRequest request) {
      receivedRequests.add(request);
      request.response.statusCode = answeredStatus;
      request.response.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
  });

  ConSurvServer serverAt(String url) {
    return ConSurvServer(id: 'a', name: 'Home', url: url, accessToken: 'consurv_0123456789abcdef');
  }

  String urlOfTheServer() => 'http://${server.address.host}:${server.port}';

  test('a server which accepts the access-token is available', () async {
    final ServerStatus status = await ConSurvServerStatusChecker().check(serverAt(urlOfTheServer()));

    expect(status.state, ServerState.available);
    expect(receivedRequests.single.uri.path, '/API/v3/CameraController/Cameras');
    expect(receivedRequests.single.headers.value('X-AccessToken'), 'consurv_0123456789abcdef');
  });

  test('the path of the url is kept and a trailing slash does not matter', () async {
    await ConSurvServerStatusChecker().check(serverAt('${urlOfTheServer()}/consurv/'));

    expect(receivedRequests.single.uri.path, '/consurv/API/v3/CameraController/Cameras');
  });

  for (final int status in <int>[HttpStatus.unauthorized, HttpStatus.forbidden]) {
    test('a server which answers with $status does not accept the access-token', () async {
      answeredStatus = status;

      final ServerStatus result = await ConSurvServerStatusChecker().check(serverAt(urlOfTheServer()));

      expect(result.state, ServerState.accessFailed);
    });
  }

  test('a server which answers with another status is not usable', () async {
    answeredStatus = HttpStatus.notFound;

    final ServerStatus result = await ConSurvServerStatusChecker().check(serverAt(urlOfTheServer()));

    expect(result.state, ServerState.unreachable);
    expect(result.problem, ServerProblem.unexpectedStatus);
    expect(result.detail, '404');
  });

  test('a server which does not listen is unreachable', () async {
    final String url = urlOfTheServer();
    await server.close(force: true);

    final ServerStatus result = await ConSurvServerStatusChecker().check(serverAt(url));

    expect(result.state, ServerState.unreachable);
  });

  for (final String url in <String>['', 'surveillance.example.com', 'ftp://surveillance.example.com', 'https://']) {
    test('the invalid url "$url" is unreachable without any request', () async {
      final ServerStatus result = await ConSurvServerStatusChecker().check(serverAt(url));

      expect(result.state, ServerState.unreachable);
      expect(receivedRequests, isEmpty);
    });
  }
}
