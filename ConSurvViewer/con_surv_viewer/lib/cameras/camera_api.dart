import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../servers/con_surv_api.dart';
import '../servers/con_surv_server.dart';
import 'camera.dart';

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

/// The cameras of one ConSurv-server. This is an interface so that the tests can replace it by fixed answers (which
/// need no network).
abstract interface class CameraApi {
  /// Throws a [ConSurvApiException] if the cameras can not be loaded.
  Future<List<Camera>> listCameras();

  /// The latest preview-image of a camera (jpeg or png). Throws a [ConSurvApiException] if it can not be loaded.
  Future<Uint8List> loadPreview(String cameraId);

  /// Where the live stream of a camera is played from.
  LiveStreamSource liveStreamOf(String cameraId);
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
    final Object? json = jsonDecode(utf8.decode(await _get('CameraController/Cameras')));
    return (json as List<dynamic>).map((Object? entry) => Camera.fromJson(entry as Map<String, dynamic>)).toList();
  }

  @override
  Future<Uint8List> loadPreview(String cameraId) async {
    // The server answers with the image as a base64-encoded json-string.
    final Object? json = jsonDecode(utf8.decode(await _get('CameraController/GetPreview/${Uri.encodeComponent(cameraId)}')));
    return base64.decode(json as String);
  }

  @override
  LiveStreamSource liveStreamOf(String cameraId) {
    return LiveStreamSource(
      uri: _uriOf('StreamingController/Stream/${Uri.encodeComponent(cameraId)}/stream.m3u8'),
      headers: <String, String>{accessTokenHeaderName: server.accessToken},
    );
  }

  Uri _uriOf(String relativePath) {
    final Uri? uri = conSurvApiUri(server, relativePath);
    if (uri == null) {
      throw ConSurvApiException('Invalid url: ${server.url}');
    }
    return uri;
  }

  Future<Uint8List> _get(String relativePath) async {
    try {
      final HttpClientRequest request = await _client.getUrl(_uriOf(relativePath)).timeout(timeout);
      request.headers.set(accessTokenHeaderName, server.accessToken);
      final HttpClientResponse response = await request.close().timeout(timeout);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        throw ConSurvApiException('Unexpected status ${response.statusCode}');
      }
      final BytesBuilder body = BytesBuilder(copy: false);
      await for (final List<int> chunk in response.timeout(timeout)) {
        body.add(chunk);
      }
      return body.takeBytes();
    } on TimeoutException {
      throw ConSurvApiException('No answer within ${timeout.inSeconds} s');
    } on IOException catch (exception) {
      throw ConSurvApiException('$exception');
    }
  }
}
