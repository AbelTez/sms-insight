import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography mirroring the reference design: Manrope for text, Space Grotesk
/// for headings and for every number.
abstract final class AppFonts {
  const AppFonts._();

  static const String sans = 'Manrope';
  static const String display = 'SpaceGrotesk';
}

abstract final class AppText {
  const AppText._();

  /// Tailwind `tracking-tight`.
  static const double _tight = -0.025;

  /// Headings set in Space Grotesk.
  static TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: AppFonts.display,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: size * _tight,
      height: height,
      color: color,
    );
  }

  /// The design's `.num` utility: Space Grotesk with tabular figures, so
  /// columns of amounts stay aligned and digits never shift while updating.
  static TextStyle number(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: AppFonts.display,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: size * -0.02,
      height: height,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  // Body styles. Sizes and line heights follow the design's Tailwind scale.
  static const TextStyle base = TextStyle(fontSize: 16, height: 24 / 16);
  static const TextStyle sm = TextStyle(fontSize: 14, height: 20 / 14);
  static const TextStyle xs = TextStyle(fontSize: 12, height: 16 / 12);
  static const TextStyle xxs = TextStyle(fontSize: 11, height: 1.25);
  static const TextStyle micro = TextStyle(fontSize: 10, height: 1.3);
}

TextTheme buildTextTheme({Color onSurface = AppColors.foreground, Color? muted}) {
  final mutedColour = muted ?? AppColors.mutedForeground;
  return TextTheme(
    displayLarge: AppText.display(36, color: onSurface),
    displayMedium: AppText.display(30, height: 1.25, color: onSurface),
    displaySmall: AppText.display(24, color: onSurface),
    headlineMedium: AppText.display(24, color: onSurface),
    headlineSmall: AppText.display(20, color: onSurface),
    titleLarge: AppText.display(18, color: onSurface),
    titleMedium: AppText.sm.copyWith(fontWeight: FontWeight.w700, color: onSurface),
    titleSmall: AppText.xs.copyWith(fontWeight: FontWeight.w700, color: onSurface),
    bodyLarge: AppText.base.copyWith(color: onSurface),
    bodyMedium: AppText.sm.copyWith(color: onSurface),
    bodySmall: AppText.xs.copyWith(color: mutedColour),
    labelLarge: AppText.sm.copyWith(fontWeight: FontWeight.w600, color: onSurface),
    labelMedium: AppText.xs.copyWith(fontWeight: FontWeight.w600, color: onSurface),
    labelSmall: AppText.xxs.copyWith(fontWeight: FontWeight.w600, color: mutedColour),
  ).apply(fontFamily: AppFonts.sans);
}
