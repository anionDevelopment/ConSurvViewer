import 'package:con_surv_viewer/cameras/camera.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> json(String? recordState) => <String, dynamic>{
        'cameraId': '1FFD84',
        'name': 'Camera01',
        'videoInformationDTO': <String, dynamic>{'streamURL': 'rtsp://user:secret@192.168.1.141/stream1'},
        'recordStateDTO': recordState == null ? null : <String, dynamic>{'recordState': recordState},
      };

  test('the id, the name and the state are read', () {
    final Camera camera = Camera.fromJson(json('CurrentlyRecording'));

    expect(camera.id, '1FFD84');
    expect(camera.name, 'Camera01');
    expect(camera.state, CameraState.currentlyRecording);
  });

  test('every state which the server reports is mapped', () {
    expect(Camera.fromJson(json('Idle')).state, CameraState.idle);
    expect(Camera.fromJson(json('Unavailable')).state, CameraState.unavailable);
  });

  test('an unknown or missing state is mapped to unknown', () {
    expect(Camera.fromJson(json('Something')).state, CameraState.unknown);
    expect(Camera.fromJson(json(null)).state, CameraState.unknown);
  });
}
