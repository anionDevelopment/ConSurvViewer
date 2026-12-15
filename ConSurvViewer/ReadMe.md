# ConSurvViewer

ConSurvViewer is an android-app for ConSurv. It is a flutter-app; the flutter-package is located in `con_surv_viewer`.

## Translations

The English texts are maintained in `con_surv_viewer/lib/l10n/app_en.arb`; a translatable text contains no placeholder.
Which languages the app is available in is defined by the call of `organize_translations` in `Other/CommonTasks.py`;
English is the fallback and always has to be contained, and a language with a region (for example `zh-SG`) requires its
language (`zh`). Every build generates the other `app_<locale>.arb`-files out of `app_en.arb` and the xlf-files in
`Other/Resources/Translations`. A text which is not translated yet falls back to the language (for a language with a
region) and then to English; `task t` translates the missing texts. A language which is added also needs its name
(`cultureName<Locale>` in `app_en.arb`, for example `cultureNameDe`) and an entry in
`con_surv_viewer/lib/app_cultures.dart`, under which the settings offer it. The names are translated like every other
text, so every language is shown in the language which is currently chosen.

See the [hints](./Other/Reference/ReferenceContent/Hints.md) for the requirements to build this codeunit.
