import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import 'camera_api.dart';
import 'onvif_command.dart';

/// The buttons which move and zoom a camera via ONVIF. A command which the server does not accept is reported in a
/// snack-bar.
class OnvifControls extends StatelessWidget {
  const OnvifControls({super.key, required this.runCommand});

  /// Runs a command on the camera; it throws a [ConSurvApiException] if the server does not accept it.
  final Future<void> Function(OnvifCommand command) runCommand;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations texts = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          _buildPad(context, texts),
          const SizedBox(width: 24),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _button(context, OnvifCommand.zoomIn, Icons.zoom_in, texts.cameraZoomIn),
              _button(context, OnvifCommand.zoomOut, Icons.zoom_out, texts.cameraZoomOut),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPad(BuildContext context, AppLocalizations texts) {
    const double cell = 48;
    return SizedBox(
      width: cell * 3,
      height: cell * 3,
      child: Stack(
        children: <Widget>[
          Positioned(left: cell, top: 0, child: _button(context, OnvifCommand.moveUp, Icons.arrow_upward, texts.cameraMoveUp)),
          Positioned(left: 0, top: cell, child: _button(context, OnvifCommand.moveLeft, Icons.arrow_back, texts.cameraMoveLeft)),
          Positioned(left: cell * 2, top: cell, child: _button(context, OnvifCommand.moveRight, Icons.arrow_forward, texts.cameraMoveRight)),
          Positioned(left: cell, top: cell * 2, child: _button(context, OnvifCommand.moveDown, Icons.arrow_downward, texts.cameraMoveDown)),
        ],
      ),
    );
  }

  Widget _button(BuildContext context, OnvifCommand command, IconData icon, String tooltip) {
    return IconButton(icon: Icon(icon), tooltip: tooltip, onPressed: () => _run(context, command));
  }

  Future<void> _run(BuildContext context, OnvifCommand command) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String failedText = AppLocalizations.of(context)!.cameraCommandFailed;
    try {
      await runCommand(command);
    } on ConSurvApiException catch (exception) {
      messenger.showSnackBar(SnackBar(content: Text('$failedText: ${exception.message}')));
    }
  }
}
