import 'dart:math';

import 'package:flutter/foundation.dart';

import 'con_surv_server.dart';
import 'server_storage.dart';

/// Holds the ConSurv-servers which the user configured, persists every change via a [ServerStorage] and notifies its
/// listeners about every change, so that every page which shows servers (the home-page and the settings-page) is
/// updated without having its own copy of the list.
class ServerRepository extends ChangeNotifier {
  ServerRepository._(this._storage, this._servers);

  /// Loads the servers which were stored by a previous run of the app.
  static Future<ServerRepository> load(ServerStorage storage) async {
    return ServerRepository._(storage, await storage.load());
  }

  final ServerStorage _storage;

  final List<ConSurvServer> _servers;

  /// The configured servers in the order in which they were added.
  List<ConSurvServer> get servers => List<ConSurvServer>.unmodifiable(_servers);

  /// Returns the server with the given [id], or `null` if there is none (anymore).
  ConSurvServer? getServer(String id) {
    for (final ConSurvServer server in _servers) {
      if (server.id == id) {
        return server;
      }
    }
    return null;
  }

  /// Adds a new server and returns it.
  Future<ConSurvServer> add({required String name, required String url, required String accessToken}) async {
    final ConSurvServer server = ConSurvServer(id: _generateId(), name: name, url: url, accessToken: accessToken);
    _servers.add(server);
    await _saveAndNotify();
    return server;
  }

  /// Replaces the stored server which has the same id as [server].
  Future<void> update(ConSurvServer server) async {
    final int index = _servers.indexWhere((ConSurvServer existing) => existing.id == server.id);
    if (index < 0) {
      throw ArgumentError('No server with the id "${server.id}" exists.');
    }
    _servers[index] = server;
    await _saveAndNotify();
  }

  /// Removes the server with the given [id]. Its access-token is removed from the device as well.
  Future<void> remove(String id) async {
    _servers.removeWhere((ConSurvServer server) => server.id == id);
    await _saveAndNotify();
  }

  Future<void> _saveAndNotify() async {
    notifyListeners();
    await _storage.save(List<ConSurvServer>.unmodifiable(_servers));
  }

  /// A random id of 16 bytes. The secure random-generator is used, because the id is used in the key under which the
  /// access-token is stored, and nothing which belongs to a secret should be predictable.
  static String _generateId() {
    final Random random = Random.secure();
    return List<String>.generate(16, (int _) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }
}
