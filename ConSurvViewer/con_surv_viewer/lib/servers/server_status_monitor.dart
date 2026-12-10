import 'package:flutter/foundation.dart';

import 'con_surv_server.dart';
import 'server_repository.dart';
import 'server_status.dart';
import 'server_status_checker.dart';

/// Knows the current [ServerStatus] of every configured server and notifies its listeners whenever one of them
/// changes.
///
/// A server is checked when it is added and again when it is changed, so that for example a corrected access-token
/// takes effect immediately; [refresh] checks all servers again.
class ServerStatusMonitor extends ChangeNotifier {
  ServerStatusMonitor(this._repository, this._checker) {
    _repository.addListener(_onServersChanged);
    _onServersChanged();
  }

  final ServerRepository _repository;
  final ServerStatusChecker _checker;

  /// The state of every server at the moment at which its check was started. A result whose server differs from the
  /// one stored here belongs to an outdated state of the server and is dropped.
  final Map<String, ConSurvServer> _checkedServers = <String, ConSurvServer>{};
  final Map<String, ServerStatus> _statuses = <String, ServerStatus>{};
  bool _isDisposed = false;

  ServerStatus statusOf(String serverId) => _statuses[serverId] ?? ServerStatus.checking;

  /// Checks all servers again.
  Future<void> refresh() async {
    await Future.wait(_repository.servers.map(_check));
  }

  void _onServersChanged() {
    final Set<String> idsOfServers = _repository.servers.map((ConSurvServer server) => server.id).toSet();
    _checkedServers.removeWhere((String id, ConSurvServer _) => !idsOfServers.contains(id));
    _statuses.removeWhere((String id, ServerStatus _) => !idsOfServers.contains(id));
    for (final ConSurvServer server in _repository.servers) {
      if (_checkedServers[server.id] != server) {
        _check(server);
      }
    }
  }

  Future<void> _check(ConSurvServer server) async {
    _checkedServers[server.id] = server;
    _statuses[server.id] = ServerStatus.checking;
    notifyListeners();
    final ServerStatus status = await _checker.check(server);
    if (_isDisposed || _checkedServers[server.id] != server) {
      return;
    }
    _statuses[server.id] = status;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _repository.removeListener(_onServersChanged);
    super.dispose();
  }
}
