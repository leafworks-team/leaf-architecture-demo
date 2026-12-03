import 'package:leaf_architecture/leaf_architecture.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/theme_preference.dart';
import '../../domain/repositories/settings_repository.dart';

part 'settings_repository_impl.g.dart';

@riverpod
SettingsRepository settingsRepository(Ref ref) => SettingsRepositoryImpl(ref.watch(storageServiceProvider));

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._storage);

  static const themePreferenceKey = 'theme_preference';

  final StorageService _storage;

  @override
  ThemePreference readThemePreference() {
    final stored = _storage.read<String>(themePreferenceKey);
    for (final value in ThemePreference.values) {
      if (value.name == stored) return value;
    }
    return ThemePreference.system;
  }

  @override
  Future<void> writeThemePreference(ThemePreference preference) => _storage.write(themePreferenceKey, preference.name);
}
