import '../entities/theme_preference.dart';
import '../repositories/settings_repository.dart';

class SettingsUseCase {
  const SettingsUseCase(this._repository);

  final SettingsRepository _repository;

  ThemePreference readThemePreference() => _repository.readThemePreference();

  Future<void> writeThemePreference(ThemePreference preference) => _repository.writeThemePreference(preference);
}
