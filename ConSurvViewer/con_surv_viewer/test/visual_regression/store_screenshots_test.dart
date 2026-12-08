import 'package:con_surv_viewer/app_settings.dart';
import 'package:con_surv_viewer/main.dart';
import 'package:con_surv_viewer/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'visual_regression.dart';

/// Captures the screenshots for the store-listings of the app (Google Play and F-Droid). They are visual-regression-tests
/// (see [expectAppToLookLikeStoreScreenshot]), so they are verified in every build. At the end of the build they are
/// copied into the artifact "PlayStore" and into the fastlane-metadata which F-Droid uses (see
/// "Other/OnBuildingFinished.py"). The number in the name of a screenshot defines its position in the store-listing.
void main() {
  setUp(() {
    // Fakes the platform-side of "shared_preferences", so that AppSettings.load() does not need a real
    // platform-channel in a test (see lib/app_settings.dart).
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  });

  testWidgets(
    'the home-page looks like its store-screenshot',
    (WidgetTester tester) async {
      final AppSettings settings = await AppSettings.load();
      await expectAppToLookLikeStoreScreenshot(tester, wrapWithAppForStoreScreenshot(HomePage(settings: settings)), '1-home-page');
    },
    tags: visualRegressionTestTag,
  );

  testWidgets(
    'the settings-page looks like its store-screenshot',
    (WidgetTester tester) async {
      final AppSettings settings = await AppSettings.load();
      await expectAppToLookLikeStoreScreenshot(tester, wrapWithAppForStoreScreenshot(SettingsPage(settings: settings)), '2-settings-page');
    },
    tags: visualRegressionTestTag,
  );
}
