import 'package:flutter/material.dart';

import '../../domain/entities/theme_preference.dart';

/// Maps the domain [ThemePreference] to Flutter's [ThemeMode] and icon.
///
/// Placed in `presentation/common/` because `core/design/` must not import `domain/`.
extension ThemePreferenceUi on ThemePreference {
  ThemeMode toThemeMode() => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  IconData get icon => switch (this) {
    ThemePreference.system => Icons.brightness_auto,
    ThemePreference.light => Icons.light_mode,
    ThemePreference.dark => Icons.dark_mode,
  };
}
