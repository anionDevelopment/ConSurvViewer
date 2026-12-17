/// What a camera of a ConSurv-server is doing, as the server reports it.
enum CameraState {
  /// The camera is available and does not record at the moment.
  idle,

  /// The camera is recording.
  currentlyRecording,

  /// The server can not reach the camera.
  unavailable,

  /// The server reported a state which this version of the app does not know.
  unknown,
}

/// A camera of a ConSurv-server, reduced to what the app shows. The video-source of the camera (its address and its
/// credentials) is part of the answer of the server but deliberately not read, because the app never needs it.
class Camera {
  const Camera({required this.id, required this.name, required this.state});

  /// Reads a camera from an entry of the answer of "CameraController/Cameras".
  factory Camera.fromJson(Map<String, dynamic> json) {
    final Object? recordState = (json['recordStateDTO'] as Map<String, dynamic>?)?['recordState'];
    return Camera(
      id: json['cameraId'] as String,
      name: json['name'] as String,
      state: switch (recordState) {
        'Idle' => CameraState.idle,
        'CurrentlyRecording' => CameraState.currentlyRecording,
        'Unavailable' => CameraState.unavailable,
        _ => CameraState.unknown,
      },
    );
  }

  final String id;

  final String name;

  final CameraState state;
}
