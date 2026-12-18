import 'package:con_surv_viewer/app_state.dart';
import 'package:con_surv_viewer/cameras/camera_list_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app_state.dart';
import 'visual_regression.dart';

void main() {
  testWidgets(
    'the camera-list-page looks like its baseline',
    (WidgetTester tester) async {
      final AppState state = await createTestAppState(servers: exampleServers);
      await expectAppToLookLikeBaseline(
        tester,
        wrapWithApp(CameraListPage(state: state, server: exampleServers[0])),
        'camera-list-page',
        surfaceSize: const Size(1000, 1200),
        // Decoding an image happens outside of the fake-async-zone of the test, so it has to be given real time.
        prepare: (WidgetTester tester) async {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
          await tester.pumpAndSettle();
        },
      );
    },
    tags: visualRegressionTestTag,
  );
}
