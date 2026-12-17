import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'codeunit_commit_id.dart';
import 'codeunit_version.dart';
import 'l10n/generated/app_localizations.dart';
import 'settings_page.dart';

/// The logo of the product, see the "assets"-section of pubspec.yaml.
const String logoAsset = 'assets/ConSurvViewerLogo.png';

/// The pages which the hamburger-menu leads to.
enum AppDrawerDestination { home, settings }

/// The hamburger-menu of the app. Every page which is reachable from it shows it, so that the user can switch between
/// these pages from everywhere.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.state, required this.currentDestination});

  final AppState state;

  /// The page which shows this menu. Choosing it again only closes the menu.
  final AppDrawerDestination currentDestination;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return NavigationDrawer(
      footer: _buildVersion(context),
      selectedIndex: currentDestination.index,
      onDestinationSelected: (int index) => _open(context, AppDrawerDestination.values[index]),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
          child: Row(
            children: <Widget>[
              // The logo is a picture without a meaning of its own next to the name, so screen-readers skip it.
              const ExcludeSemantics(child: Image(image: AssetImage(logoAsset), width: 40, height: 40)),
              const SizedBox(width: 12),
              Text('ConSurv viewer', style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
        ),
        NavigationDrawerDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: Text(l10n.home)),
        NavigationDrawerDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings), label: Text(l10n.settings)),
      ],
    );
  }

  Widget _buildVersion(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    // The inset of the system-bars is read from the view, because the drawer or an ancestor may already have removed
    // it from the MediaQuery; the version must not be covered by the navigation-bar (home-button, back-button).
    final EdgeInsets systemInsets = EdgeInsets.fromViewPadding(View.of(context).viewPadding, View.of(context).devicePixelRatio);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: EdgeInsets.fromLTRB(28, 8, 16, 12 + systemInsets.bottom),
        child: Text('v$codeunitVersion ($codeunitCommitId)', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ),
    );
  }

  void _open(BuildContext context, AppDrawerDestination destination) {
    final NavigatorState navigator = Navigator.of(context);
    navigator.pop();
    if (destination == currentDestination) {
      return;
    }
    // The home-page is the first page of the app, so going there means going back to it.
    navigator.popUntil((Route<dynamic> route) => route.isFirst);
    if (destination == AppDrawerDestination.settings) {
      navigator.push(MaterialPageRoute<void>(builder: (BuildContext context) => SettingsPage(state: state)));
    }
  }
}
