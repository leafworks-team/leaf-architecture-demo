import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../di/usecase_providers.dart';
import '../../../domain/entities/theme_preference.dart';

part 'theme_viewmodel.g.dart';

/// App-wide appearance setting persisted in `StorageService`.
@Riverpod(keepAlive: true)
class ThemeViewModel extends _$ThemeViewModel {
  @override
  ThemePreference build() => ref.read(settingsUseCaseProvider).readThemePreference();

  Future<void> setPreference(ThemePreference preference) async {
    state = preference;
    await ref.read(settingsUseCaseProvider).writeThemePreference(preference);
  }

  Future<void> cycle() => setPreference(state.next);
}
