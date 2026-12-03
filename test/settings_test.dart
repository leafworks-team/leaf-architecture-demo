import 'package:architecture_sample/data/repositories/settings_repository_impl.dart';
import 'package:architecture_sample/domain/entities/theme_preference.dart';
import 'package:architecture_sample/presentation/settings/viewmodels/theme_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_architecture/leaf_architecture.dart';

import 'support/fakes.dart';

void main() {
  group('SettingsRepositoryImpl', () {
    test('defaults to system and ignores invalid stored values', () {
      final storage = MemoryStorageService();
      final repo = SettingsRepositoryImpl(storage);

      expect(repo.readThemePreference(), ThemePreference.system);

      storage.plain[SettingsRepositoryImpl.themePreferenceKey] = 'invalid';
      expect(repo.readThemePreference(), ThemePreference.system);
    });

    test('persists and reads back theme preference', () async {
      final storage = MemoryStorageService();
      final repo = SettingsRepositoryImpl(storage);

      await repo.writeThemePreference(ThemePreference.dark);
      expect(repo.readThemePreference(), ThemePreference.dark);
    });
  });

  group('ThemeViewModel', () {
    test('cycles system -> light -> dark -> system and persists each step', () async {
      final storage = MemoryStorageService();
      final container = ProviderContainer(overrides: [storageServiceProvider.overrideWithValue(storage)]);
      addTearDown(container.dispose);

      expect(container.read(themeViewModelProvider), ThemePreference.system);

      await container.read(themeViewModelProvider.notifier).cycle();
      expect(container.read(themeViewModelProvider), ThemePreference.light);
      expect(storage.read<String>(SettingsRepositoryImpl.themePreferenceKey), 'light');

      await container.read(themeViewModelProvider.notifier).cycle();
      expect(container.read(themeViewModelProvider), ThemePreference.dark);
      expect(storage.read<String>(SettingsRepositoryImpl.themePreferenceKey), 'dark');

      await container.read(themeViewModelProvider.notifier).cycle();
      expect(container.read(themeViewModelProvider), ThemePreference.system);
      expect(storage.read<String>(SettingsRepositoryImpl.themePreferenceKey), 'system');
    });
  });
}
