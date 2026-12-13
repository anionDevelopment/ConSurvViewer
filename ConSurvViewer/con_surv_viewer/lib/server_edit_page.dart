import 'package:material_ui/material_ui.dart';

import 'l10n/generated/app_localizations.dart';
import 'servers/con_surv_server.dart';
import 'servers/server_repository.dart';

/// Adds a new ConSurv-server or changes an existing one: its name, its url and the access-token with which the app
/// authenticates there.
class ServerEditPage extends StatefulWidget {
  const ServerEditPage({super.key, required this.servers, this.server});

  final ServerRepository servers;

  /// The server to change, or `null` to add a new one.
  final ConSurvServer? server;

  @override
  State<ServerEditPage> createState() => _ServerEditPageState();
}

class _ServerEditPageState extends State<ServerEditPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.server?.name ?? '');
  late final TextEditingController _url = TextEditingController(text: widget.server?.url ?? '');
  late final TextEditingController _accessToken = TextEditingController(text: widget.server?.accessToken ?? '');
  bool _accessTokenIsVisible = false;

  @override
  void dispose() {
    _name.dispose();
    _url.dispose();
    _accessToken.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(widget.server == null ? l10n.addServer : l10n.editServer)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l10n.serverName),
                validator: (String? value) => (value ?? '').trim().isEmpty ? l10n.nameRequired : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _url,
                decoration: InputDecoration(labelText: l10n.serverUrl, hintText: 'https://surveillance.example.com'),
                keyboardType: TextInputType.url,
                autocorrect: false,
                validator: (String? value) => _isHttpUrl(value) ? null : l10n.urlRequired,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _accessToken,
                decoration: InputDecoration(
                  labelText: l10n.accessToken,
                  helperText: l10n.accessTokenHelp,
                  suffixIcon: IconButton(
                    icon: Icon(_accessTokenIsVisible ? Icons.visibility_off : Icons.visibility),
                    tooltip: _accessTokenIsVisible ? l10n.hideAccessToken : l10n.showAccessToken,
                    onPressed: () => setState(() => _accessTokenIsVisible = !_accessTokenIsVisible),
                  ),
                ),
                obscureText: !_accessTokenIsVisible,
                autocorrect: false,
                enableSuggestions: false,
                validator: (String? value) => (value ?? '').trim().isEmpty ? l10n.accessTokenRequired : null,
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(onPressed: _save, child: Text(l10n.save)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static bool _isHttpUrl(String? value) {
    final Uri? uri = Uri.tryParse((value ?? '').trim());
    return uri != null && (uri.isScheme('http') || uri.isScheme('https')) && uri.host.isNotEmpty;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final String name = _name.text.trim();
    final String url = _url.text.trim();
    final String accessToken = _accessToken.text.trim();
    final ConSurvServer? server = widget.server;
    if (server == null) {
      await widget.servers.add(name: name, url: url, accessToken: accessToken);
    } else {
      await widget.servers.update(server.copyWith(name: name, url: url, accessToken: accessToken));
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
