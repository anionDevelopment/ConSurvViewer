import 'package:material_ui/material_ui.dart';

import 'app_drawer.dart';
import 'app_state.dart';
import 'server_edit_page.dart';
import 'servers/con_surv_server.dart';
import 'servers/server_status_indicator.dart';

/// The settings-page of the app. It offers the theme-mode (following the system, light or dark, see
/// [AppSettings.setThemeMode]) and the management of the ConSurv-servers: adding, changing and deleting them. Every
/// server is shown with its status, so that the user sees immediately whether the entered values work.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[state.settings, state.servers, state.serverStatuses]),
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          drawer: AppDrawer(state: state, currentDestination: AppDrawerDestination.settings),
          // Keeps the content out of the area the system draws its own bars into (the app is drawn edge-to-edge,
          // which is what Flutter does by default and what recent Android-versions enforce).
          body: SafeArea(
            child: ListView(
              children: <Widget>[
                _buildHeading(context, 'Theme'),
                RadioGroup<ThemeMode>(
                  groupValue: state.settings.themeMode,
                  onChanged: (ThemeMode? value) => state.settings.setThemeMode(value ?? ThemeMode.system),
                  child: const Column(
                    children: <Widget>[
                      RadioListTile<ThemeMode>(title: Text('Follow system'), value: ThemeMode.system),
                      RadioListTile<ThemeMode>(title: Text('Light'), value: ThemeMode.light),
                      RadioListTile<ThemeMode>(title: Text('Dark'), value: ThemeMode.dark),
                    ],
                  ),
                ),
                _buildHeading(context, 'Servers'),
                ...state.servers.servers.map((ConSurvServer server) => _buildServer(context, server)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () => _openServerEditPage(context, null),
                      icon: const Icon(Icons.add),
                      label: const Text('Add server'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeading(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  Widget _buildServer(BuildContext context, ConSurvServer server) {
    return ListTile(
      leading: ServerStatusIndicator(status: state.serverStatuses.statusOf(server.id)),
      title: Text(server.name),
      subtitle: Text(server.url),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit server',
            onPressed: () => _openServerEditPage(context, server),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete server',
            onPressed: () => _deleteServer(context, server),
          ),
        ],
      ),
    );
  }

  void _openServerEditPage(BuildContext context, ConSurvServer? server) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext context) => ServerEditPage(servers: state.servers, server: server)),
    );
  }

  Future<void> _deleteServer(BuildContext context, ConSurvServer server) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete server'),
        content: Text('Delete the server "${server.name}" and its access-token from this device?'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      await state.servers.remove(server.id);
    }
  }
}
