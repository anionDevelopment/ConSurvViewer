import 'package:con_surv_viewer/app_cultures.dart';
import 'package:con_surv_viewer/app_settings.dart';
import 'package:con_surv_viewer/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app_state.dart';

void main() {
  test('every language the app is available in has a name of its own', () {
    final Set<String> languageTags = AppLocalizations.supportedLocales.map((Locale locale) => locale.toLanguageTag()).toSet();

    final Set<String> namedLanguageTags = cultureDisplayNames.keys.toSet();

    expect(namedLanguageTags, languageTags);
  });

  test('a language with a country is restored after a restart of the app', () async {
    final AppSettings settings = (await createTestAppState()).settings;
    await settings.setLocale(const Locale('zh', 'CN'));

    final AppSettings restarted = await AppSettings.load();

    expect(restarted.locale, const Locale('zh', 'CN'));
  });

  test('following the operating-system again is restored after a restart of the app', () async {
    final AppSettings settings = (await createTestAppState()).settings;
    await settings.setLocale(const Locale('de'));
    await settings.setLocale(null);

    final AppSettings restarted = await AppSettings.load();

    expect(restarted.locale, isNull);
  });
}
