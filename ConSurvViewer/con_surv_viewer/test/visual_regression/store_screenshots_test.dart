import 'package:con_surv_viewer/app_state.dart';
import 'package:con_surv_viewer/home_page.dart';
import 'package:con_surv_viewer/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app_state.dart';
import 'visual_regression.dart';

/// Captures the screenshots for the store-listings of the app (Google Play and F-Droid). They are visual-regression-tests
/// (see [expectAppToLookLikeStoreScreenshot]), so they are verified in every build. At the end of the build they are
/// copied into the artifact "PlayStore" and into the fastlane-metadata which F-Droid uses (see
/// "Other/OnBuildingFinished.py"). The number in the name of a screenshot defines its position in the store-listing.
///
/// Both screenshots show the same example-servers in every state which the status-indicator can show.
void main() {
  testWidgets(
    'the home-page looks like its store-screenshot',
    (WidgetTester tester) async {
      final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses);
      await expectAppToLookLikeStoreScreenshot(tester, wrapWithAppForStoreScreenshot(HomePage(state: state)), '1-home-page');
    },
    tags: visualRegressionTestTag,
  );

  testWidgets(
    'the settings-page looks like its store-screenshot',
    (WidgetTester tester) async {
      final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses);
      await expectAppToLookLikeStoreScreenshot(tester, wrapWithAppForStoreScreenshot(SettingsPage(state: state)), '2-settings-page');
    },
    tags: visualRegressionTestTag,
  );
}
