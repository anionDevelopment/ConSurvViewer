import 'package:con_surv_viewer/app_state.dart';
import 'package:con_surv_viewer/codeunit_commit_id.dart';
import 'package:con_surv_viewer/codeunit_version.dart';
import 'package:con_surv_viewer/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app_state.dart';
import 'visual_regression.dart';

void main() {
  testWidgets(
    'the opened hamburger-menu looks like its baseline',
    (WidgetTester tester) async {
      final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses);
      await expectAppToLookLikeBaseline(
        tester,
        wrapWithApp(HomePage(state: state)),
        'hamburger-menu',
        surfaceSize: const Size(1000, 1200),
        prepare: (WidgetTester tester) async => tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer(),
        // The version and the commit-id change with every build, so they must not be part of the baseline.
        coveredFinders: () => <Finder>[find.text('v$codeunitVersion ($codeunitCommitId)')],
      );
    },
    tags: visualRegressionTestTag,
  );
}
