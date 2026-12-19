import 'dart:convert';
import 'dart:io';

import 'package:con_surv_viewer/cameras/camera.dart';
import 'package:con_surv_viewer/cameras/camera_api.dart';
import 'package:con_surv_viewer/cameras/onvif_command.dart';
import 'package:con_surv_viewer/servers/con_surv_server.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests the api against a local http-server which plays the role of a ConSurv-server.
void main() {
  late HttpServer server;
  late int answeredStatus;
  late String answeredBody;
  late List<HttpRequest> receivedRequests;
  late List<String> receivedBodies;

  setUp(() async {
    // See "server_status_checker_test.dart": the test-binding replaces every HttpClient.
    final HttpOverrides? overridesOfTheTestBinding = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overridesOfTheTestBinding);
    answeredStatus = HttpStatus.ok;
    answeredBody = '[]';
    receivedRequests = <HttpRequest>[];
    receivedBodies = <String>[];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((HttpRequest request) async {
      receivedRequests.add(request);
      receivedBodies.add(await utf8.decoder.bind(request).join());
      request.response.statusCode = answeredStatus;
      request.response.write(answeredBody);
      await request.response.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
  });

  ConSurvCameraApi apiOfTheServer([String path = '']) {
    return ConSurvCameraApi(
      ConSurvServer(id: 'a', name: 'Home', url: 'http://${server.address.host}:${server.port}$path', accessToken: 'consurv_0123456789abcdef'),
    );
  }

  test('the cameras are requested with the access-token and read', () async {
    answeredBody = jsonEncode(<Object>[
      <String, Object>{
        'cameraId': 'c1',
        'name': 'Front door',
        'recordStateDTO': <String, String>{'recordState': 'Idle'},
      },
    ]);

    final List<Camera> cameras = await apiOfTheServer().listCameras();

    expect(receivedRequests.single.uri.path, '/API/v3/CameraController/Cameras');
    expect(receivedRequests.single.headers.value('X-AccessToken'), 'consurv_0123456789abcdef');
    expect(cameras.single.name, 'Front door');
    expect(cameras.single.state, CameraState.idle);
  });

  test('the support of ONVIF is read from the video-information of a camera', () async {
    answeredBody = jsonEncode(<Object>[
      <String, Object>{
        'cameraId': 'c1',
        'name': 'Front door',
        'videoInformationDTO': <String, Object>{'supportsPTZViaONVIF': true},
      },
      <String, Object>{'cameraId': 'c2', 'name': 'Garden'},
    ]);

    final List<Camera> cameras = await apiOfTheServer().listCameras();

    expect(cameras.map((Camera camera) => camera.supportsPtzViaOnvif), <bool>[true, false]);
  });

  test('an ONVIF-command is posted as json with the access-token', () async {
    await apiOfTheServer().runOnvifCommand('c1', OnvifCommand.zoomOut);

    expect(receivedRequests.single.method, 'POST');
    expect(receivedRequests.single.uri.path, '/API/v3/CameraController/RunONVIFCommand/c1');
    expect(receivedRequests.single.headers.value('X-AccessToken'), 'consurv_0123456789abcdef');
    expect(jsonDecode(receivedBodies.single), <String, String>{'commandType': 'Zoom', 'direction': 'ZoomOut'});
  });

  test('the preview is decoded from the base64-string of the answer', () async {
    answeredBody = jsonEncode(base64.encode(<int>[1, 2, 3, 4]));

    final List<int> preview = await apiOfTheServer('/consurv').loadPreview('c1');

    expect(receivedRequests.single.uri.path, '/consurv/API/v3/CameraController/GetPreview/c1');
    expect(preview, <int>[1, 2, 3, 4]);
  });

  test('a camera-id with path-characters stays a single segment of the requested path', () async {
    answeredBody = jsonEncode(base64.encode(<int>[1]));

    await apiOfTheServer().loadPreview('../../UserController/Users');

    expect(receivedRequests.single.uri.pathSegments, <String>['API', 'v3', 'CameraController', 'GetPreview', '../../UserController/Users']);
  });

  test('a camera-id with path-characters stays a single segment of the path of the live stream', () {
    final LiveStreamSource source = apiOfTheServer().liveStreamOf('../../UserController/Users');

    expect(source.uri.pathSegments, <String>['API', 'v3', 'StreamingController', 'Stream', '../../UserController/Users', 'stream.m3u8']);
  });

  test('an unexpected status is reported', () async {
    answeredStatus = HttpStatus.unauthorized;

    await expectLater(apiOfTheServer().listCameras(), throwsA(isA<ConSurvApiException>().having((e) => e.message, 'message', contains('401'))));
  });

  test('a server which is not reachable is reported', () async {
    final ConSurvCameraApi api = apiOfTheServer();
    await server.close(force: true);

    await expectLater(api.listCameras(), throwsA(isA<ConSurvApiException>()));
  });

  test('the live stream is played from the playlist of the camera with the access-token', () {
    final LiveStreamSource source = apiOfTheServer().liveStreamOf('c1');

    expect(source.uri.path, '/API/v3/StreamingController/Stream/c1/stream.m3u8');
    expect(source.headers, <String, String>{'X-AccessToken': 'consurv_0123456789abcdef'});
  });
}
