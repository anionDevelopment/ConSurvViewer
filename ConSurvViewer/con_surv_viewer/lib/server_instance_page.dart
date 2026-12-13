import 'package:material_ui/material_ui.dart';

import 'l10n/generated/app_localizations.dart';
import 'servers/con_surv_server.dart';

/// Shows a single ConSurv-server. It is opened from the home-page for a server which is available, and it is the place
/// where everything which belongs to that server (for example its cameras) will be shown.
class ServerInstancePage extends StatelessWidget {
  const ServerInstancePage({super.key, required this.server});

  final ConSurvServer server;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(server.name)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('${server.name} (${server.url}): ${AppLocalizations.of(context)!.serverAvailable}'),
        ),
      ),
    );
  }
}
