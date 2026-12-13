import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_cultures.dart';

/// Holds the user-configurable settings of the app (theme-mode and language), persists them via
/// [SharedPreferencesAsync] - the standard way to persist small, simple values in a Flutter app - and notifies its
/// listeners whenever one of them changes, so that both the root [MaterialApp] (which applies them) and the
/// settings-page itself react to a change without every widget needing its own copy of the state.
class AppSettings extends ChangeNotifier {
  static const String _themeModeKey = 'themeMode';
  static const String _languageTagKey = 'languageTag';

  final SharedPreferencesAsync _preferences;

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  AppSettings._(this._preferences);

  /// Loads the settings which were persisted by a previous run of the app, falling back to the default
  /// (theme: [ThemeMode.system], language: the one of the operating-system) for whichever of them was never set yet.
  static Future<AppSettings> load() async {
    final SharedPreferencesAsync preferences = SharedPreferencesAsync();
    final AppSettings settings = AppSettings._(preferences);
    final String? themeModeName = await preferences.getString(_themeModeKey);
    settings._themeMode = ThemeMode.values.firstWhere(
      (ThemeMode mode) => mode.name == themeModeName,
      orElse: () => ThemeMode.system,
    );
    final String? languageTag = await preferences.getString(_languageTagKey);
    settings._locale = languageTag == null ? null : localeOfLanguageTag(languageTag);
    return settings;
  }

  ThemeMode get themeMode => _themeMode;

  /// The chosen language, or null if the language of the operating-system should be used.
  Locale? get locale => _locale;

  Future<void> setLocale(Locale? value) async {
    if (_locale == value) {
      return;
    }
    _locale = value;
    notifyListeners();
    if (value == null) {
      await _preferences.remove(_languageTagKey);
    } else {
      await _preferences.setString(_languageTagKey, value.toLanguageTag());
    }
  }

  Future<void> setThemeMode(ThemeMode value) async {
    if (_themeMode == value) {
      return;
    }
    _themeMode = value;
    notifyListeners();
    await _preferences.setString(_themeModeKey, value.name);
  }
}
