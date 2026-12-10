import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'con_surv_server.dart';

/// Stores the configured ConSurv-servers.
///
/// This is an interface so that the tests can replace the storage of the device (which needs the platform) by one in
/// memory.
abstract interface class ServerStorage {
  /// Returns the stored servers in the order in which they were stored.
  Future<List<ConSurvServer>> load();

  /// Replaces all stored servers by [servers].
  Future<void> save(List<ConSurvServer> servers);
}

/// Stores the servers on the device.
///
/// The name and the url of the servers are stored via [SharedPreferencesAsync], like the other settings of the app.
/// The access-tokens are secrets, so they are stored via [FlutterSecureStorage] instead, which encrypts them with a
/// key of the Android-keystore: whoever gets a copy of the files of the app does not get usable access-tokens.
class DeviceServerStorage implements ServerStorage {
  DeviceServerStorage({SharedPreferencesAsync? preferences, FlutterSecureStorage? secureStorage})
      : _preferences = preferences ?? SharedPreferencesAsync(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const String _serversKey = 'servers';
  static const String _accessTokenKeyPrefix = 'accessTokenOfServer.';

  final SharedPreferencesAsync _preferences;
  final FlutterSecureStorage _secureStorage;

  @override
  Future<List<ConSurvServer>> load() async {
    final String? serversAsJson = await _preferences.getString(_serversKey);
    if (serversAsJson == null) {
      return <ConSurvServer>[];
    }
    final List<ConSurvServer> result = <ConSurvServer>[];
    for (final dynamic entry in jsonDecode(serversAsJson) as List<dynamic>) {
      final Map<String, dynamic> server = entry as Map<String, dynamic>;
      final String id = server['id'] as String;
      result.add(ConSurvServer(
        id: id,
        name: server['name'] as String,
        url: server['url'] as String,
        accessToken: await _secureStorage.read(key: _accessTokenKeyOf(id)) ?? '',
      ));
    }
    return result;
  }

  @override
  Future<void> save(List<ConSurvServer> servers) async {
    final Set<String> idsOfRemovedServers = (await load()).map((ConSurvServer server) => server.id).toSet()
      ..removeAll(servers.map((ConSurvServer server) => server.id));
    for (final ConSurvServer server in servers) {
      await _secureStorage.write(key: _accessTokenKeyOf(server.id), value: server.accessToken);
    }
    await _preferences.setString(
      _serversKey,
      jsonEncode(servers
          .map((ConSurvServer server) => <String, String>{'id': server.id, 'name': server.name, 'url': server.url})
          .toList()),
    );
    for (final String id in idsOfRemovedServers) {
      await _secureStorage.delete(key: _accessTokenKeyOf(id));
    }
  }

  static String _accessTokenKeyOf(String id) => '$_accessTokenKeyPrefix$id';
}
