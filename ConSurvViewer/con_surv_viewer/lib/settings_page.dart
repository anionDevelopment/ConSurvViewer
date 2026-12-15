import 'package:material_ui/material_ui.dart';

import 'app_cultures.dart';
import 'app_drawer.dart';
import 'app_state.dart';
import 'l10n/generated/app_localizations.dart';
import 'server_edit_page.dart';
import 'servers/con_surv_server.dart';
import 'servers/server_status_indicator.dart';

/// The settings-page of the app. It offers the theme-mode (following the system, light or dark, see
/// [AppSettings.setThemeMode]), the choice of the language and the management of the ConSurv-servers: adding, changing and deleting them. Every
/// server is shown with its status, so that the user sees immediately whether the entered values work.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[state.settings, state.servers, state.serverStatuses]),
      builder: (BuildContext context, Widget? child) {
        final AppLocalizations l10n = AppLocalizations.of(context)!;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.settings)),
          drawer: AppDrawer(state: state, currentDestination: AppDrawerDestination.settings),
          // Keeps the content out of the area the system draws its own bars into (the app is drawn edge-to-edge,
          // which is what Flutter does by default and what recent Android-versions enforce).
          body: SafeArea(
            child: ListView(
              children: <Widget>[
                _buildHeading(context, l10n.theme),
                RadioGroup<ThemeMode>(
                  groupValue: state.settings.themeMode,
                  onChanged: (ThemeMode? value) => state.settings.setThemeMode(value ?? ThemeMode.system),
                  child: Column(
                    children: <Widget>[
                      RadioListTile<ThemeMode>(title: Text(l10n.themeSystem), value: ThemeMode.system),
                      RadioListTile<ThemeMode>(title: Text(l10n.themeLight), value: ThemeMode.light),
                      RadioListTile<ThemeMode>(title: Text(l10n.themeDark), value: ThemeMode.dark),
                    ],
                  ),
                ),
                _buildHeading(context, l10n.language),
                _buildLanguage(context),
                _buildHeading(context, l10n.servers),
                ...state.servers.servers.map((ConSurvServer server) => _buildServer(context, server)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      onPressed: () => _openServerEditPage(context, null),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addServer),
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

  /// The chosen language. Tapping it opens the list of every language the app is available in.
  Widget _buildLanguage(BuildContext context) {
    final Locale? locale = state.settings.locale;
    return ListTile(
      leading: const Icon(Icons.language),
      title: Text(locale == null ? AppLocalizations.of(context)!.languageSystem : getCultureDisplayName(AppLocalizations.of(context)!, locale)),
      onTap: () => _chooseLanguage(context),
    );
  }

  Future<void> _chooseLanguage(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) => SimpleDialog(
        title: Text(l10n.language),
        children: <Widget>[
          RadioGroup<Locale?>(
            groupValue: state.settings.locale,
            onChanged: (Locale? value) {
              state.settings.setLocale(value);
              Navigator.of(context).pop();
            },
            child: Column(
              children: <Widget>[
                RadioListTile<Locale?>(title: Text(l10n.languageSystem), value: null),
                for (final Locale locale in AppLocalizations.supportedLocales)
                  RadioListTile<Locale?>(title: Text(getCultureDisplayName(l10n, locale)), value: locale),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServer(BuildContext context, ConSurvServer server) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: ServerStatusIndicator(status: state.serverStatuses.statusOf(server.id)),
      title: Text(server.name),
      subtitle: Text(server.url),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: l10n.editServer,
            onPressed: () => _openServerEditPage(context, server),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: l10n.deleteServer,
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
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.deleteServer),
        content: Text('${l10n.deleteServerQuestion}\n\n${server.name}'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (confirmed == true) {
      await state.servers.remove(server.id);
    }
  }
}
