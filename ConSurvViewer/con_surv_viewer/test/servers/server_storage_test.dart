import 'package:con_surv_viewer/servers/con_surv_server.dart';
import 'package:con_surv_viewer/servers/server_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late Map<String, String> secureValues;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    secureValues = <String, String>{};
    FlutterSecureStorage.setMockInitialValues(secureValues);
  });

  const ConSurvServer home = ConSurvServer(id: 'a', name: 'Home', url: 'https://a.example.com', accessToken: 'consurv_secret_a');
  const ConSurvServer office = ConSurvServer(id: 'b', name: 'Office', url: 'https://b.example.com', accessToken: 'consurv_secret_b');

  test('nothing is loaded when nothing was stored', () async {
    expect(await DeviceServerStorage().load(), isEmpty);
  });

  test('stored servers are loaded again with their access-tokens', () async {
    await DeviceServerStorage().save(<ConSurvServer>[home, office]);

    expect(await DeviceServerStorage().load(), <ConSurvServer>[home, office]);
  });

  test('the access-tokens are not stored in the shared-preferences', () async {
    await DeviceServerStorage().save(<ConSurvServer>[home]);

    final String serversAsJson = (await SharedPreferencesAsync().getString('servers'))!;
    expect(serversAsJson, isNot(contains(home.accessToken)));
  });

  test('the access-token of a removed server is deleted', () async {
    final DeviceServerStorage storage = DeviceServerStorage();
    await storage.save(<ConSurvServer>[home, office]);

    await storage.save(<ConSurvServer>[office]);

    expect(await storage.load(), <ConSurvServer>[office]);
    expect(await const FlutterSecureStorage().readAll(), isNot(containsValue(home.accessToken)));
  });
}
