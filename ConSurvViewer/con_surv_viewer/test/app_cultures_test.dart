import 'package:con_surv_viewer/app_cultures.dart';
import 'package:con_surv_viewer/app_settings.dart';
import 'package:con_surv_viewer/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/test_app_state.dart';

void main() {
  test('every language the app is available in is named', () async {
    final AppLocalizations l10n = await AppLocalizations.delegate.load(const Locale('en'));

    for (final Locale locale in AppLocalizations.supportedLocales) {
      expect(namedCultureTags, contains(locale.toLanguageTag()));
      expect(getCultureDisplayName(l10n, locale), isNot(locale.toLanguageTag()), reason: 'The language ${locale.toLanguageTag()} has no name.');
    }
  });

  test('a language is named in the language which is chosen', () async {
    final AppLocalizations english = await AppLocalizations.delegate.load(const Locale('en'));
    final AppLocalizations german = await AppLocalizations.delegate.load(const Locale('de'));

    expect(getCultureDisplayName(english, const Locale('fr')), english.cultureNameFr);
    expect(getCultureDisplayName(german, const Locale('fr')), german.cultureNameFr);
  });

  test('a language with a country is restored after a restart of the app', () async {
    final AppSettings settings = (await createTestAppState()).settings;
    await settings.setLocale(const Locale('zh', 'SG'));

    final AppSettings restarted = await AppSettings.load();

    expect(restarted.locale, const Locale('zh', 'SG'));
  });

  test('following the operating-system again is restored after a restart of the app', () async {
    final AppSettings settings = (await createTestAppState()).settings;
    await settings.setLocale(const Locale('de'));
    await settings.setLocale(null);

    final AppSettings restarted = await AppSettings.load();

    expect(restarted.locale, isNull);
  });
}
