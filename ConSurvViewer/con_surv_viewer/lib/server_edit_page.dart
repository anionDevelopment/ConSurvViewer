import 'package:material_ui/material_ui.dart';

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
    return Scaffold(
      appBar: AppBar(title: Text(widget.server == null ? 'Add server' : 'Edit server')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (String? value) => (value ?? '').trim().isEmpty ? 'A name is required.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _url,
                decoration: const InputDecoration(labelText: 'Url', hintText: 'https://surveillance.example.com'),
                keyboardType: TextInputType.url,
                autocorrect: false,
                validator: _validateUrl,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _accessToken,
                decoration: InputDecoration(
                  labelText: 'Access-token',
                  helperText: 'Generate it on the settings-page of the web-ui of the server.',
                  suffixIcon: IconButton(
                    icon: Icon(_accessTokenIsVisible ? Icons.visibility_off : Icons.visibility),
                    tooltip: _accessTokenIsVisible ? 'Hide access-token' : 'Show access-token',
                    onPressed: () => setState(() => _accessTokenIsVisible = !_accessTokenIsVisible),
                  ),
                ),
                obscureText: !_accessTokenIsVisible,
                autocorrect: false,
                enableSuggestions: false,
                validator: (String? value) => (value ?? '').trim().isEmpty ? 'An access-token is required.' : null,
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(onPressed: _save, child: const Text('Save')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _validateUrl(String? value) {
    final Uri? uri = Uri.tryParse((value ?? '').trim());
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https')) || uri.host.isEmpty) {
      return 'An url which begins with "https://" or "http://" is required.';
    }
    return null;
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
