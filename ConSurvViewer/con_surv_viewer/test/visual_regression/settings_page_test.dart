import 'package:con_surv_viewer/app_state.dart';
import 'package:con_surv_viewer/server_edit_page.dart';
import 'package:con_surv_viewer/server_instance_page.dart';
import 'package:con_surv_viewer/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app_state.dart';
import 'visual_regression.dart';

void main() {
  testWidgets(
    'the settings-page looks like its baseline',
    (WidgetTester tester) async {
      // One server in every state which the status-indicator can show.
      final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses);
      await expectAppToLookLikeBaseline(
        tester,
        wrapWithApp(SettingsPage(state: state)),
        'settings-page',
        surfaceSize: const Size(1000, 1200),
      );
    },
    tags: visualRegressionTestTag,
  );

  testWidgets(
    'the page which adds a server looks like its baseline',
    (WidgetTester tester) async {
      final AppState state = await createTestAppState();
      await expectAppToLookLikeBaseline(
        tester,
        wrapWithApp(ServerEditPage(servers: state.servers)),
        'server-add-page',
        surfaceSize: const Size(1000, 1200),
      );
    },
    tags: visualRegressionTestTag,
  );

  testWidgets(
    'the page which changes a server looks like its baseline',
    (WidgetTester tester) async {
      final AppState state = await createTestAppState(servers: exampleServers);
      await expectAppToLookLikeBaseline(
        tester,
        wrapWithApp(ServerEditPage(servers: state.servers, server: exampleServers[0])),
        'server-edit-page',
        surfaceSize: const Size(1000, 1200),
      );
    },
    tags: visualRegressionTestTag,
  );

  testWidgets(
    'the server-instance-page looks like its baseline',
    (WidgetTester tester) async {
      final AppState state = await createTestAppState(servers: exampleServers);
      await expectAppToLookLikeBaseline(
        tester,
        wrapWithApp(ServerInstancePage(state: state, server: exampleServers[0])),
        'server-instance-page',
        surfaceSize: const Size(1000, 1200),
      );
    },
    tags: visualRegressionTestTag,
  );
}
