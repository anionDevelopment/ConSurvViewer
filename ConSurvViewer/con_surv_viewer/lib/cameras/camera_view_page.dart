import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../servers/con_surv_server.dart';
import 'camera.dart';

/// Shows the live stream of a camera.
class CameraViewPage extends StatelessWidget {
  const CameraViewPage({super.key, required this.state, required this.server, required this.camera});

  final AppState state;

  final ConSurvServer server;

  final Camera camera;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(camera.name)),
      body: SafeArea(child: state.liveStreamBuilder(context, state.cameraApis(server).liveStreamOf(camera.id))),
    );
  }
}
