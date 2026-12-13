import 'package:con_surv_viewer/app_state.dart';
import 'package:con_surv_viewer/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app_state.dart';
import 'visual_regression.dart';

void main() {
  testWidgets(
    'the home-page looks like its baseline',
    (WidgetTester tester) async {
      // One server in every state which the status-indicator can show.
      final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses);
      await expectAppToLookLikeBaseline(
        tester,
        wrapWithApp(HomePage(state: state)),
        'home-page',
        surfaceSize: const Size(1000, 1200),
      );
    },
    tags: visualRegressionTestTag,
  );

  testWidgets(
    'the home-page without servers looks like its baseline',
    (WidgetTester tester) async {
      final AppState state = await createTestAppState();
      await expectAppToLookLikeBaseline(
        tester,
        wrapWithApp(HomePage(state: state)),
        'home-page-without-servers',
        surfaceSize: const Size(1000, 1200),
      );
    },
    tags: visualRegressionTestTag,
  );
}
