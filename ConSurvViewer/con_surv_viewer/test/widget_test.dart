import 'package:con_surv_viewer/app_state.dart';
import 'package:con_surv_viewer/cameras/onvif_command.dart';
import 'package:con_surv_viewer/codeunit_commit_id.dart';
import 'package:con_surv_viewer/codeunit_version.dart';
import 'package:con_surv_viewer/l10n/generated/app_localizations.dart';
import 'package:con_surv_viewer/main.dart';
import 'package:con_surv_viewer/servers/con_surv_server.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app_state.dart';

void main() {
  Future<void> openPageInTheHamburgerMenu(WidgetTester tester, String page) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(NavigationDrawer), matching: find.text(page)));
    await tester.pumpAndSettle();
  }

  testWidgets('the hamburger-menu opens the settings-page with the theme-switch and leads back home', (WidgetTester tester) async {
    final AppState state = await createTestAppState();
    await tester.pumpWidget(ConSurvViewer(state: state));
    expect(find.text('ConSurv viewer'), findsOneWidget);

    await openPageInTheHamburgerMenu(tester, 'Settings');

    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Follow system'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Servers'), findsOneWidget);

    await openPageInTheHamburgerMenu(tester, 'Home');

    expect(find.text('Theme'), findsNothing);
    expect(find.text('No server is configured yet. Add one on the settings-page.'), findsOneWidget);
  });

  testWidgets('a server is added on the settings-page and shown on the home-page', (WidgetTester tester) async {
    final AppState state = await createTestAppState(statuses: exampleStatuses);
    await tester.pumpWidget(ConSurvViewer(state: state));
    await openPageInTheHamburgerMenu(tester, 'Settings');

    await tester.tap(find.text('Add server'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Home');
    await tester.enterText(find.widgetWithText(TextFormField, 'Url'), 'https://surveillance.example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Access-token'), 'consurv_0123456789abcdef');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final ConSurvServer added = state.servers.servers.single;
    expect(added.name, 'Home');
    expect(added.url, 'https://surveillance.example.com');
    expect(added.accessToken, 'consurv_0123456789abcdef');
    expect(find.text('Home'), findsOneWidget);

    await openPageInTheHamburgerMenu(tester, 'Home');

    expect(find.text('https://surveillance.example.com'), findsOneWidget);
  });

  testWidgets('a server is not saved without valid values', (WidgetTester tester) async {
    final AppState state = await createTestAppState();
    await tester.pumpWidget(ConSurvViewer(state: state));
    await openPageInTheHamburgerMenu(tester, 'Settings');
    await tester.tap(find.text('Add server'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Url'), 'surveillance.example.com');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('A name is required.'), findsOneWidget);
    expect(find.text('An url which begins with "https://" or "http://" is required.'), findsOneWidget);
    expect(find.text('An access-token is required.'), findsOneWidget);
    expect(state.servers.servers, isEmpty);
  });

  testWidgets('a server is changed on the settings-page', (WidgetTester tester) async {
    final AppState state = await createTestAppState(servers: <ConSurvServer>[exampleServers[0]], statuses: exampleStatuses);
    await tester.pumpWidget(ConSurvViewer(state: state));
    await openPageInTheHamburgerMenu(tester, 'Settings');

    await tester.tap(find.byTooltip('Edit server'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Main house');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(state.servers.servers.single, exampleServers[0].copyWith(name: 'Main house'));
  });

  testWidgets('a server is deleted after the deletion was confirmed', (WidgetTester tester) async {
    final AppState state = await createTestAppState(servers: <ConSurvServer>[exampleServers[0]], statuses: exampleStatuses);
    await tester.pumpWidget(ConSurvViewer(state: state));
    await openPageInTheHamburgerMenu(tester, 'Settings');

    await tester.tap(find.byTooltip('Delete server'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(state.servers.servers, hasLength(1));

    await tester.tap(find.byTooltip('Delete server'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(state.servers.servers, isEmpty);
  });

  testWidgets('the chosen language is applied to the app', (WidgetTester tester) async {
    final AppState state = await createTestAppState();
    await tester.pumpWidget(ConSurvViewer(state: state));
    await openPageInTheHamburgerMenu(tester, 'Settings');

    await tester.tap(find.text('System default'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('German'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('German'));
    await tester.pumpAndSettle();

    final AppLocalizations german = await AppLocalizations.delegate.load(const Locale('de'));
    expect(state.settings.locale, const Locale('de'));
    expect(find.text(german.cultureNameDe), findsOneWidget);
  });

  testWidgets('the hamburger-menu shows the version', (WidgetTester tester) async {
    final AppState state = await createTestAppState();
    await tester.pumpWidget(ConSurvViewer(state: state));

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('v$codeunitVersion ($codeunitCommitId)'), findsOneWidget);
  });

  testWidgets('pressing the icon of a failed check shows the error, which can be copied', (WidgetTester tester) async {
    final List<String> copiedTexts = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (MethodCall call) async {
      if (call.method == 'Clipboard.setData') {
        copiedTexts.add((call.arguments as Map<Object?, Object?>)['text']! as String);
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses);
    await tester.pumpWidget(ConSurvViewer(state: state));
    await tester.pumpAndSettle();
    const String message = 'The server did not accept the access-token: 401';

    await tester.tap(find.byIcon(Icons.warning));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(SelectableText, message), findsOneWidget);
    await tester.tap(find.text('Copy'));
    expect(copiedTexts, <String>[message]);
  });

  testWidgets('only an available server opens its server-instance-page', (WidgetTester tester) async {
    final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses);
    await tester.pumpWidget(ConSurvViewer(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Office'));
    await tester.pumpAndSettle();
    expect(find.text('Office (https://office.example.com): Available'), findsNothing);
    // The server is not opened, but the reason is shown instead.
    expect(find.widgetWithText(SelectableText, 'The server did not accept the access-token: 401'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('https://surveillance.example.com'), findsWidgets);
    expect(find.text('Address'), findsOneWidget);
    expect(find.text('List cameras'), findsOneWidget);
  });

  testWidgets('the main-menu of a server lists the cameras and a camera opens its live stream', (WidgetTester tester) async {
    final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses);
    await tester.pumpWidget(ConSurvViewer(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('List cameras'));
    await tester.pumpAndSettle();

    expect(find.text('Cameras'), findsOneWidget);
    expect(find.text('Front door'), findsOneWidget);
    expect(find.text('State: Recording'), findsOneWidget);
    expect(find.text('Garden'), findsOneWidget);
    expect(find.text('State: Idle'), findsOneWidget);
    expect(find.text('State: Unavailable'), findsOneWidget);
    // One preview per camera; the one which can not be loaded is replaced by an icon.
    expect(find.byType(Image), findsNWidgets(2));
    expect(find.byIcon(Icons.videocam_off), findsOneWidget);

    await tester.tap(find.text('Garden'));
    await tester.pumpAndSettle();

    expect(find.text('Live stream: https://surveillance.example.com/stream/c2.m3u8'), findsOneWidget);
    expect(find.byTooltip('Move up'), findsNothing);
  });

  Future<void> openLiveStreamOfFrontDoor(WidgetTester tester, FakeCameraApi api) async {
    final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses, cameraApi: api);
    await tester.pumpWidget(ConSurvViewer(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('List cameras'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Front door'));
    await tester.pumpAndSettle();
  }

  testWidgets('a camera which supports ONVIF shows buttons which run the commands', (WidgetTester tester) async {
    final FakeCameraApi api = FakeCameraApi();
    await openLiveStreamOfFrontDoor(tester, api);

    await tester.tap(find.byTooltip('Move left'));
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();

    expect(api.runCommands, <OnvifCommand>[OnvifCommand.moveLeft, OnvifCommand.zoomIn]);
  });

  testWidgets('a command which the server does not accept is reported', (WidgetTester tester) async {
    final FakeCameraApi api = FakeCameraApi()..commandError = 'Unexpected status 500';
    await openLiveStreamOfFrontDoor(tester, api);

    await tester.tap(find.byTooltip('Move up'));
    await tester.pumpAndSettle();

    expect(find.text('The command could not be sent to the camera: Unexpected status 500'), findsOneWidget);
  });

  testWidgets('the camera-list shows why the cameras could not be loaded and loads them again on request', (WidgetTester tester) async {
    final FakeCameraApi failing = FakeCameraApi(listingError: 'Unexpected status 500');
    final AppState state = await createTestAppState(servers: exampleServers, statuses: exampleStatuses, cameraApi: failing);
    await tester.pumpWidget(ConSurvViewer(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('List cameras'));
    await tester.pumpAndSettle();

    expect(find.text('The cameras could not be loaded: Unexpected status 500'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
