import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../servers/con_surv_server.dart';
import 'camera.dart';
import 'onvif_controls.dart';

/// Shows the live stream of a camera and, if the camera supports it, the buttons to move and zoom it via ONVIF.
class CameraViewPage extends StatelessWidget {
  const CameraViewPage({super.key, required this.state, required this.server, required this.camera});

  final AppState state;

  final ConSurvServer server;

  final Camera camera;

  @override
  Widget build(BuildContext context) {
    final api = state.cameraApis(server);
    return Scaffold(
      appBar: AppBar(title: Text(camera.name)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(child: state.liveStreamBuilder(context, api.liveStreamOf(camera.id))),
            if (camera.supportsPtzViaOnvif) OnvifControls(runCommand: (command) => api.runOnvifCommand(camera.id, command)),
          ],
        ),
      ),
    );
  }
}
