import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'cameras/camera_list_page.dart';
import 'l10n/generated/app_localizations.dart';
import 'servers/con_surv_server.dart';

/// The main-menu of a single ConSurv-server: its address and the list of the actions which are available for it. It is
/// opened from the home-page for a server which is available.
class ServerInstancePage extends StatelessWidget {
  const ServerInstancePage({super.key, required this.state, required this.server});

  final AppState state;

  final ConSurvServer server;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(server.name)),
      body: SafeArea(
        child: ListView(
          children: <Widget>[
            ListTile(leading: const Icon(Icons.dns), title: Text(l10n.serverAddress), subtitle: SelectableText(server.url)),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: Text(l10n.actionListCameras),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (BuildContext context) => CameraListPage(state: state, server: server)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
