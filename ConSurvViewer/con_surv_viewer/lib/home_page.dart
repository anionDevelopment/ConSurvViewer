import 'package:material_ui/material_ui.dart';

import 'app_drawer.dart';
import 'app_state.dart';
import 'l10n/generated/app_localizations.dart';
import 'server_instance_page.dart';
import 'servers/con_surv_server.dart';
import 'servers/server_status.dart';
import 'servers/server_status_indicator.dart';

/// The first page of the app. It lists the configured servers with their status; a server which is available opens
/// its [ServerInstancePage]. Pulling the list down checks all servers again.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: const Text('ConSurv viewer')),
      drawer: AppDrawer(state: state, currentDestination: AppDrawerDestination.home),
      // Keeps the content out of the area the system draws its own bars into (the app is drawn edge-to-edge).
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[state.servers, state.serverStatuses]),
          builder: (BuildContext context, Widget? child) {
            final List<ConSurvServer> servers = state.servers.servers;
            return RefreshIndicator(
              onRefresh: state.serverStatuses.refresh,
              child: ListView(
                // Allows pulling down also when the list is shorter than the page.
                physics: const AlwaysScrollableScrollPhysics(),
                children: servers.isEmpty
                    ? <Widget>[
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(l10n.noServerConfigured),
                        ),
                      ]
                    : servers.map((ConSurvServer server) => _buildServer(context, server)).toList(),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildServer(BuildContext context, ConSurvServer server) {
    final ServerStatus status = state.serverStatuses.statusOf(server.id);
    return ListTile(
      leading: ServerStatusIndicator(status: status),
      title: Text(server.name),
      subtitle: Text(server.url),
      // A server which is not available is not opened; tapping it shows why instead.
      onTap: () => status.isAvailable
          ? Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (BuildContext context) => ServerInstancePage(state: state, server: server)),
            )
          : ServerStatusIndicator.showError(context, status),
    );
  }
}
