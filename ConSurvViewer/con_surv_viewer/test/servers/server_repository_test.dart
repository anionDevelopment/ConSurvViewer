import 'package:con_surv_viewer/servers/con_surv_server.dart';
import 'package:con_surv_viewer/servers/server_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app_state.dart';

void main() {
  test('an added server is stored and gets an id of its own', () async {
    final InMemoryServerStorage storage = InMemoryServerStorage();
    final ServerRepository repository = await ServerRepository.load(storage);

    final ConSurvServer first = await repository.add(name: 'Home', url: 'https://a.example.com', accessToken: 'consurv_1');
    final ConSurvServer second = await repository.add(name: 'Office', url: 'https://b.example.com', accessToken: 'consurv_2');

    expect(first.id, isNot(second.id));
    expect(repository.servers, <ConSurvServer>[first, second]);
    expect(storage.storedServers, <ConSurvServer>[first, second]);
  });

  test('a changed server keeps its id and its position', () async {
    final InMemoryServerStorage storage = InMemoryServerStorage(exampleServers);
    final ServerRepository repository = await ServerRepository.load(storage);
    final ConSurvServer changed = exampleServers[1].copyWith(name: 'Headquarters', accessToken: 'consurv_new');

    await repository.update(changed);

    expect(repository.servers[1], changed);
    expect(repository.getServer(changed.id)!.name, 'Headquarters');
    expect(storage.storedServers[1], changed);
  });

  test('changing a server which does not exist is refused', () async {
    final ServerRepository repository = await ServerRepository.load(InMemoryServerStorage());

    expect(() => repository.update(exampleServers[0]), throwsArgumentError);
  });

  test('a removed server is not stored anymore', () async {
    final InMemoryServerStorage storage = InMemoryServerStorage(exampleServers);
    final ServerRepository repository = await ServerRepository.load(storage);

    await repository.remove(exampleServers[0].id);

    expect(repository.getServer(exampleServers[0].id), isNull);
    expect(storage.storedServers, exampleServers.sublist(1));
  });

  test('every change notifies the listeners', () async {
    final ServerRepository repository = await ServerRepository.load(InMemoryServerStorage());
    int amountOfNotifications = 0;
    repository.addListener(() => amountOfNotifications++);

    final ConSurvServer server = await repository.add(name: 'Home', url: 'https://a.example.com', accessToken: 'consurv_1');
    await repository.update(server.copyWith(name: 'Office'));
    await repository.remove(server.id);

    expect(amountOfNotifications, 3);
  });
}
