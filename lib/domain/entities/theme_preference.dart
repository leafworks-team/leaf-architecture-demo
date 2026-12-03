/// User-selected appearance preference, independent of Flutter's `ThemeMode`.
enum ThemePreference {
  system,
  light,
  dark;

  ThemePreference get next => switch (this) {
    ThemePreference.system => ThemePreference.light,
    ThemePreference.light => ThemePreference.dark,
    ThemePreference.dark => ThemePreference.system,
  };
}
