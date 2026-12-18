import 'dart:convert';

import 'package:con_surv_viewer/cameras/camera.dart';
import 'package:con_surv_viewer/cameras/camera_api.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests how the body of an answer is read. These tests need neither a server nor the network.
void main() {
  final Matcher throwsUnexpectedAnswer = throwsA(
    isA<ConSurvApiException>().having((ConSurvApiException exception) => exception.message, 'message', startsWith('Unexpected answer: ')),
  );

  group('readCamerasFromAnswer', () {
    test('the cameras of a valid answer are read', () {
      final List<int> body = utf8.encode('[{"cameraId":"c1","name":"Front d\u00f6or","recordStateDTO":{"recordState":"Idle"}}]');

      final List<Camera> cameras = readCamerasFromAnswer(body);

      expect(cameras.single.id, 'c1');
      expect(cameras.single.name, 'Front d\u00f6or');
      expect(cameras.single.state, CameraState.idle);
    });

    test('an empty list is read as no cameras', () {
      expect(readCamerasFromAnswer(utf8.encode('[]')), isEmpty);
    });

    test('an answer which is not json is reported without its content', () {
      const String page = '<html><body>Sign in to the proxy</body></html>';

      expect(
        () => readCamerasFromAnswer(utf8.encode(page)),
        throwsA(isA<ConSurvApiException>().having((ConSurvApiException exception) => exception.message, 'message', isNot(contains('Sign in')))),
      );
      expect(() => readCamerasFromAnswer(utf8.encode(page)), throwsUnexpectedAnswer);
    });

    test('an answer which is not a list is reported', () {
      expect(() => readCamerasFromAnswer(utf8.encode('{"message":"error"}')), throwsUnexpectedAnswer);
    });

    test('an entry which is not an object is reported', () {
      expect(() => readCamerasFromAnswer(utf8.encode('["c1"]')), throwsUnexpectedAnswer);
    });

    test('an entry without name is reported', () {
      expect(() => readCamerasFromAnswer(utf8.encode('[{"cameraId":"c1"}]')), throwsUnexpectedAnswer);
    });

    test('an answer which is not valid utf-8 is reported', () {
      expect(() => readCamerasFromAnswer(<int>[0xff, 0xfe, 0xfd]), throwsUnexpectedAnswer);
    });
  });

  group('readPreviewFromAnswer', () {
    test('the image of a valid answer is decoded', () {
      final List<int> body = utf8.encode(jsonEncode(base64.encode(<int>[1, 2, 3, 4])));

      expect(readPreviewFromAnswer(body), <int>[1, 2, 3, 4]);
    });

    test('an answer which is not json is reported', () {
      expect(() => readPreviewFromAnswer(utf8.encode('<html></html>')), throwsUnexpectedAnswer);
    });

    test('an answer which is not a text is reported', () {
      expect(() => readPreviewFromAnswer(utf8.encode('{"image":"AQID"}')), throwsUnexpectedAnswer);
    });

    test('a text which is not base64 is reported', () {
      expect(() => readPreviewFromAnswer(utf8.encode('"not base64!"')), throwsUnexpectedAnswer);
    });
  });
}
