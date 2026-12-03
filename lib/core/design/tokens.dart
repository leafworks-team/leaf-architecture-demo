import 'package:flutter/material.dart';

/// Semantic color tokens shared across light and dark themes.
///
/// Domain-agnostic by design: widgets that need to map domain values to these tokens live in `presentation/common/`.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.subtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.favoriteActive,
    required this.favoriteBackdrop,
  });

  final Color canvas;
  final Color surface;
  final Color subtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color favoriteActive;
  final Color favoriteBackdrop;

  static const light = AppColors(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFF6F6F5),
    subtle: Color(0xFFECECE9),
    textPrimary: Color(0xFF18181B),
    textSecondary: Color(0xFF52525B),
    border: Color(0xFFE4E4E7),
    favoriteActive: Color(0xFFE11D48),
    favoriteBackdrop: Color(0x99000000),
  );

  static const dark = AppColors(
    canvas: Color(0xFF121212),
    surface: Color(0xFF1E1E1E),
    subtle: Color(0xFF27272A),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFA1A1AA),
    border: Color(0xFF2E2E32),
    favoriteActive: Color(0xFFFB7185),
    favoriteBackdrop: Color(0xB3000000),
  );

  @override
  AppColors copyWith({
    Color? canvas,
    Color? surface,
    Color? subtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? favoriteActive,
    Color? favoriteBackdrop,
  }) => AppColors(
    canvas: canvas ?? this.canvas,
    surface: surface ?? this.surface,
    subtle: subtle ?? this.subtle,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    border: border ?? this.border,
    favoriteActive: favoriteActive ?? this.favoriteActive,
    favoriteBackdrop: favoriteBackdrop ?? this.favoriteBackdrop,
  );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      favoriteActive: Color.lerp(favoriteActive, other.favoriteActive, t)!,
      favoriteBackdrop: Color.lerp(favoriteBackdrop, other.favoriteBackdrop, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
