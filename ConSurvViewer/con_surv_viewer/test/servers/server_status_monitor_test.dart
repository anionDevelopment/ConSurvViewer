import 'package:con_surv_viewer/servers/con_surv_server.dart';
import 'package:con_surv_viewer/servers/server_repository.dart';
import 'package:con_surv_viewer/servers/server_status.dart';
import 'package:con_surv_viewer/servers/server_status_monitor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app_state.dart';

void main() {
  test('every server gets the status of its check', () async {
    final ServerRepository repository = await ServerRepository.load(InMemoryServerStorage(exampleServers));
    final ServerStatusMonitor monitor = ServerStatusMonitor(repository, FixedServerStatusChecker(exampleStatuses));
    await pumpEventQueue();

    expect(monitor.statusOf('server1').state, ServerState.available);
    expect(monitor.statusOf('server2').state, ServerState.accessFailed);
    expect(monitor.statusOf('server3').state, ServerState.unreachable);
    expect(monitor.statusOf('server4').state, ServerState.checking);
  });

  test('a changed server is checked again', () async {
    final ServerRepository repository = await ServerRepository.load(InMemoryServerStorage(<ConSurvServer>[exampleServers[1]]));
    final FixedServerStatusChecker checker = FixedServerStatusChecker(exampleStatuses);
    final ServerStatusMonitor monitor = ServerStatusMonitor(repository, checker);
    await pumpEventQueue();
    expect(monitor.statusOf('server2').state, ServerState.accessFailed);

    // The user corrected the access-token, and the server accepts it now.
    checker.statusesByServerName['Office'] = ServerStatus.available;
    await repository.update(exampleServers[1].copyWith(accessToken: 'consurv_corrected'));
    await pumpEventQueue();

    expect(monitor.statusOf('server2').state, ServerState.available);
  });

  test('a removed server has no status anymore', () async {
    final ServerRepository repository = await ServerRepository.load(InMemoryServerStorage(exampleServers));
    final ServerStatusMonitor monitor = ServerStatusMonitor(repository, FixedServerStatusChecker(exampleStatuses));
    await pumpEventQueue();

    await repository.remove('server1');

    expect(monitor.statusOf('server1').state, ServerState.checking);
  });

  test('refresh checks all servers again', () async {
    final ServerRepository repository = await ServerRepository.load(InMemoryServerStorage(<ConSurvServer>[exampleServers[2]]));
    final FixedServerStatusChecker checker = FixedServerStatusChecker(exampleStatuses);
    final ServerStatusMonitor monitor = ServerStatusMonitor(repository, checker);
    await pumpEventQueue();
    expect(monitor.statusOf('server3').state, ServerState.unreachable);

    // The server is reachable again.
    checker.statusesByServerName['Holiday home'] = ServerStatus.available;
    await monitor.refresh();

    expect(monitor.statusOf('server3').state, ServerState.available);
  });
}
