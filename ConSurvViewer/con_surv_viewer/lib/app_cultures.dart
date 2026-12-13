import 'package:flutter/widgets.dart' show Locale;

/// The name of every language the app is available in, written in that language itself: a user who does not understand
/// the language which is currently shown still has to be able to find their own one. Which languages the app is
/// available in is not decided here but by "Other/CommonTasks.py" of the codeunit, so every language which is added
/// there needs an entry here as well (a testcase asserts that).
const Map<String, String> cultureDisplayNames = <String, String>{
  'de': 'Deutsch',
  'en': 'English',
  'es': 'Español',
  'fr': 'Français',
  'he': 'עברית',
  'ja': '日本語',
  'ko': '한국어',
  'ru': 'Русский',
  'zh': '中文',
  'zh-CN': '中文（中国）',
};

/// The name under which [locale] is offered to the user. A language without a name is shown with its language-tag.
String getCultureDisplayName(Locale locale) => cultureDisplayNames[locale.toLanguageTag()] ?? locale.toLanguageTag();

/// The locale of a language-tag like "de" or "zh-CN", as [Locale.toLanguageTag] writes it for the languages the app is
/// available in.
Locale localeOfLanguageTag(String languageTag) {
  final List<String> parts = languageTag.split('-');
  return parts.length == 1 ? Locale(parts.first) : Locale(parts.first, parts.last);
}
