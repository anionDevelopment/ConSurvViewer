---
name: product-knowledge
description: What ConSurvViewer is, how this repository is structured and which mechanisms exist for building, testing and visual-regression-testing it. Use this before fixing a defect or developing a feature in this repository, to know where things belong and how to verify a change.
---

# ConSurvViewer

ConSurvViewer is an android-app for ConSurv (short for "continuous surveillance"), an ip-camera-management-system.
ConSurv itself (its backend, its web-application and its container-images) is not part of this repository.

## Structure of the repository

The repository follows the "common project structure": all sourcecode lives in code-units, and every code-unit
has its own `Other`-folder with its build-, quality-check- and reference-files. Use the
`common-project-structure`-skill when you need the details of that structure.

The only code-unit is `ConSurvViewer`, a flutter-app. The flutter-package is located in
`ConSurvViewer/con_surv_viewer`. The app is built for the target android only (app-bundle and apk); the build runs
on an android-task-runner, which is why the build needs the environment-variables `Runner_Android_URL`,
`Runner_Android_Username` and `Runner_Android_Password`.

## Structure of the app

- **`lib/app_state.dart`** holds the state which every page shares: the settings, the configured servers and their
  status. It is created once in `main.dart` and handed to every page, so that a test can hand over a state with fixed
  values (see `test/support/test_app_state.dart`).
- **`lib/app_drawer.dart`** is the hamburger-menu (home-page and settings-page).
- **`lib/servers`** contains everything about the configured ConSurv-servers:
  - `ServerRepository` holds the servers and stores them via a `ServerStorage`. On the device that is
    `DeviceServerStorage`: name and url via `shared_preferences`, the access-token via `flutter_secure_storage`
    (encrypted with a key of the Android-keystore). Never store an access-token anywhere else.
  - `ServerStatusMonitor` keeps the status of every server and checks a server again when it changes;
    `ConSurvServerStatusChecker` does the check by requesting `API/v3/CameraController/Cameras` with the header
    `X-AccessToken`. An access-token of ConSurv is not accepted by the `UserController` of ConSurv, so never check a
    server with a request of that controller.
  - `ServerStatusIndicator` shows the status like Grafmon does: green check-mark (available), yellow warning
    (access-token not accepted or tls-problem), red cross (not reachable), grey clock (checking).
- The tests never use the network or the platform: they use `InMemoryServerStorage` and `FixedServerStatusChecker`
  from `test/support/test_app_state.dart`, whose example-servers show every status.

The folder `fastlane/metadata/android/en-US` in the root of the repository contains the metadata of the
store-listing which F-Droid reads. Its texts are maintained by hand, its folder `images` is synchronized by
`ConSurvViewer/Other/OnBuildingFinished.py` and must not be edited by hand.

## Building

`scbuildcodeunits` builds everything: compile, unit-tests, linting, security-checks and the visual-regression-
tests. The task `task bb` (`BaseBuildAllCodeunits`) does the same.

For a single code-unit, run the scripts in `<code-unit>/Other/Build` and `<code-unit>/Other/QualityCheck`, and
run them from the folder they are located in.

## Testing

- **Unit-tests** live in `ConSurvViewer/con_surv_viewer/test`. They are executed by `RunTestcases.py`.
- **Visual-regression-tests** live in `ConSurvViewer/con_surv_viewer/test/visual_regression` and check that the
  rendered pages do not change unintentionally.

### Visual-regression-tests

- **They always run in a container** (the "SCBuilder"-image, the version is defined in
  `.ScriptCollection/OCIImages/ImageDefinition.csv`). A rendered image depends on the flutter-sdk and its fonts, so
  the baselines are only reproducible in that image. The exact flutter- and dart-version of that image is pinned in
  `pubspec.yaml`.
- **They are tagged `visual-regression`** and are skipped by a plain `flutter test` (see `dart_test.yaml`).
- **The baselines** are located in `ConSurvViewer/Other/Resources/VisualRegressionBaselines`. Every page is
  covered in the light- and in the dark-theme (prefix `light-` respectively `dark-`).
- **Generate baselines**: run `task UpdateVisualRegressionBaselines` (or `UpdateVisualRegressionBaselines.py` in
  `ConSurvViewer/Other/QualityCheck`). Always run `RunTestcases.py` afterwards: newly generated baselines say
  nothing about whether the page is rendered reproducibly, and only the comparison shows that.
- **When a testcase fails**, the actual screenshot and a visualization of the difference are stored in
  `ConSurvViewer/Other/Artifacts/VisualRegressionTestResults`.

### Screenshots for the store-listings

The screenshots for the store-listings (Google Play and F-Droid) are visual-regression-tests as well
(`test/visual_regression/store_screenshots_test.dart`): their baselines start with `playstore-screenshot-`, have
1080x1920 pixels and are rendered in the light-theme without the debug-banner. At the end of the build they are
copied together with the store-graphics into the artifact `PlayStore` and into the fastlane-metadata.

The store-graphics (`AppIcon.png`, `FeatureGraphic.png` in `ConSurvViewer/Other/Resources/PlayStore`) are generated
by the scripts in `ConSurvViewer/Other/Resources/PictureGenerationScripts`. Change the scripts and regenerate them
instead of editing the images by hand.
