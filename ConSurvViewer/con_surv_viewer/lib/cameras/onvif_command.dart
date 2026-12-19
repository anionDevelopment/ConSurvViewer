/// An ONVIF-command which ConSurv runs on a camera. [commandType] and [direction] are the values which the ConSurv-API
/// expects.
enum OnvifCommand {
  moveUp('Move', 'MoveUp'),
  moveDown('Move', 'MoveDown'),
  moveLeft('Move', 'MoveLeft'),
  moveRight('Move', 'MoveRight'),
  zoomIn('Zoom', 'ZoomIn'),
  zoomOut('Zoom', 'ZoomOut');

  const OnvifCommand(this.commandType, this.direction);

  final String commandType;

  final String direction;

  /// The body of the request to "CameraController/RunONVIFCommand".
  Map<String, String> toJson() => <String, String>{'commandType': commandType, 'direction': direction};
}
