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
  const Camera({required this.id, required this.name, required this.state, this.supportsPtzViaOnvif = false});

  /// Reads a camera from an entry of the answer of "CameraController/Cameras". Throws a [FormatException] if the entry
  /// has no id or no name; a state which is missing or not known is read as [CameraState.unknown].
  factory Camera.fromJson(Map<String, dynamic> json) {
    final Object? id = json['cameraId'];
    final Object? name = json['name'];
    if (id is! String || name is! String) {
      throw const FormatException('A camera has no id or no name');
    }
    final Object? recordStateDto = json['recordStateDTO'];
    final Object? recordState = recordStateDto is Map<String, dynamic> ? recordStateDto['recordState'] : null;
    final Object? videoInformation = json['videoInformationDTO'];
    final Object? supportsPtz = videoInformation is Map<String, dynamic> ? videoInformation['supportsPTZViaONVIF'] : null;
    return Camera(
      id: id,
      name: name,
      supportsPtzViaOnvif: supportsPtz == true,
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

  /// Whether the camera can be moved and zoomed via ONVIF. The video-information of the camera is read only for this
  /// flag; its source stays unread.
  final bool supportsPtzViaOnvif;
}
