import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class AppTheme {
  static final ThemeData lightTheme = _build(Brightness.light, AppColors.light);
  static final ThemeData darkTheme = _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final scheme = ColorScheme.fromSeed(
      seedColor: brightness == Brightness.light ? const Color(0xFF18181B) : const Color(0xFFFAFAFA),
      brightness: brightness,
      surface: colors.canvas,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.canvas,
      dividerColor: colors.border,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: colors.canvas,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: colors.surface, indicatorColor: colors.subtle),
      extensions: [colors],
    );
  }
}
