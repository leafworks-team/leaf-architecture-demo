import '../entities/theme_preference.dart';

abstract class SettingsRepository {
  ThemePreference readThemePreference();
  Future<void> writeThemePreference(ThemePreference preference);
}
