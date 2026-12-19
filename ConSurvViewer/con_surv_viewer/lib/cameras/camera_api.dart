import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../servers/con_surv_api.dart';
import '../servers/con_surv_server.dart';
import 'camera.dart';
import 'onvif_command.dart';

/// Where and how a live stream can be played.
class LiveStreamSource {
  const LiveStreamSource({required this.uri, required this.headers});

  final Uri uri;

  /// The headers which every request of the player (playlist and segments) needs, because the stream requires
  /// authentication.
  final Map<String, String> headers;
}

/// A request to a ConSurv-server failed. [message] is not translated; it is shown as the technical reason.
class ConSurvApiException implements Exception {
  const ConSurvApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Reads the cameras from the body of the answer of "CameraController/Cameras". Throws a [ConSurvApiException] if the
/// body is not the expected json (for example because a reverse-proxy answered instead of ConSurv). The body itself is
/// not part of the message, because it can be large and is not written by ConSurv in that case.
List<Camera> readCamerasFromAnswer(List<int> body) {
  try {
    final Object? json = jsonDecode(utf8.decode(body));
    if (json is! List<dynamic>) {
      throw const FormatException('The answer is not a list');
    }
    return json.map((Object? entry) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('An entry of the list is not an object');
      }
      return Camera.fromJson(entry);
    }).toList();
  } on FormatException catch (exception) {
    throw ConSurvApiException('Unexpected answer: ${exception.message}');
  }
}

/// Reads the preview-image from the body of the answer of "CameraController/GetPreview", which is the image as a
/// base64-encoded json-string. Throws a [ConSurvApiException] if the body is not the expected json.
Uint8List readPreviewFromAnswer(List<int> body) {
  try {
    final Object? json = jsonDecode(utf8.decode(body));
    if (json is! String) {
      throw const FormatException('The answer is not a text');
    }
    return base64.decode(json);
  } on FormatException catch (exception) {
    throw ConSurvApiException('Unexpected answer: ${exception.message}');
  }
}

/// The cameras of one ConSurv-server. This is an interface so that the tests can replace it by fixed answers (which
/// need no network).
abstract interface class CameraApi {
  /// Throws a [ConSurvApiException] if the cameras can not be loaded.
  Future<List<Camera>> listCameras();

  /// The latest preview-image of a camera (jpeg or png). Throws a [ConSurvApiException] if it can not be loaded.
  Future<Uint8List> loadPreview(String cameraId);

  /// Where the live stream of a camera is played from.
  LiveStreamSource liveStreamOf(String cameraId);

  /// Runs an ONVIF-command (for example moving or zooming) on a camera. Throws a [ConSurvApiException] if the server
  /// does not accept it.
  Future<void> runOnvifCommand(String cameraId, OnvifCommand command);
}

/// Creates the [CameraApi] of a server.
typedef CameraApiFactory = CameraApi Function(ConSurvServer server);

/// Requests the cameras of a ConSurv-server with the access-token of the server.
class ConSurvCameraApi implements CameraApi {
  ConSurvCameraApi(this.server, {this.timeout = const Duration(seconds: 20)});

  final ConSurvServer server;

  final Duration timeout;

  late final HttpClient _client = HttpClient()..connectionTimeout = timeout;

  @override
  Future<List<Camera>> listCameras() async {
    return readCamerasFromAnswer(await _get('CameraController/Cameras'));
  }

  @override
  Future<Uint8List> loadPreview(String cameraId) async {
    return readPreviewFromAnswer(await _get('CameraController/GetPreview/${Uri.encodeComponent(cameraId)}'));
  }

  @override
  LiveStreamSource liveStreamOf(String cameraId) {
    return LiveStreamSource(
      uri: _uriOf('StreamingController/Stream/${Uri.encodeComponent(cameraId)}/stream.m3u8'),
      headers: <String, String>{accessTokenHeaderName: server.accessToken},
    );
  }

  @override
  Future<void> runOnvifCommand(String cameraId, OnvifCommand command) async {
    await _send('POST', 'CameraController/RunONVIFCommand/${Uri.encodeComponent(cameraId)}', body: command.toJson());
  }

  Uri _uriOf(String relativePath) {
    final Uri? uri = conSurvApiUri(server, relativePath);
    if (uri == null) {
      throw ConSurvApiException('Invalid url: ${server.url}');
    }
    return uri;
  }

  Future<Uint8List> _get(String relativePath) => _send('GET', relativePath);

  Future<Uint8List> _send(String method, String relativePath, {Map<String, Object?>? body}) async {
    try {
      final HttpClientRequest request = await _client.openUrl(method, _uriOf(relativePath)).timeout(timeout);
      request.headers.set(accessTokenHeaderName, server.accessToken);
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
      }
      final HttpClientResponse response = await request.close().timeout(timeout);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        throw ConSurvApiException('Unexpected status ${response.statusCode}');
      }
      final BytesBuilder answer = BytesBuilder(copy: false);
      await for (final List<int> chunk in response.timeout(timeout)) {
        answer.add(chunk);
      }
      return answer.takeBytes();
    } on TimeoutException {
      throw ConSurvApiException('No answer within ${timeout.inSeconds} s');
    } on IOException catch (exception) {
      throw ConSurvApiException('$exception');
    }
  }
}
