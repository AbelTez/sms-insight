import 'package:material_ui/material_ui.dart';

/// Raw design tokens, converted once from oklch to sRGB.
///
/// The light palette comes from the reference design. The dark one is derived
/// here rather than taken from it: the design's dark block never defined
/// success, warning or ink, and inverted the brand colour to near-white,
/// which would have left every semantic signal in the app meaningless.
///
/// It is derived by keeping each colour's hue, inverting lightness and easing
/// chroma, because a saturation that reads as confident on white glows on
/// black.
abstract final class AppColors {
  const AppColors._();

  // Surfaces
  static const background = Color(0xFFF2F9F6);
  static const foreground = Color(0xFF071F20);
  static const card = Color(0xFFFFFFFF);
  static const cardForeground = Color(0xFF071F20);
  static const popover = Color(0xFFFFFFFF);
  static const popoverForeground = Color(0xFF071F20);

  // Brand
  static const primary = Color(0xFF005B53);
  static const primaryForeground = Color(0xFFF2FBF7);
  static const secondary = Color(0xFFDFF0E9);
  static const secondaryForeground = Color(0xFF033633);
  static const muted = Color(0xFFE8F1ED);
  static const mutedForeground = Color(0xFF596E6F);
  static const accent = Color(0xFFEFCA61);
  static const accentForeground = Color(0xFF2C1F09);

  // Semantic signals. Each is always paired with an icon and a text label in
  // the UI so colour is never the only indicator (doc section 6.1).
  static const destructive = Color(0xFFD73337);
  static const destructiveForeground = Color(0xFFF8F8F8);
  static const success = Color(0xFF00986C);
  static const successSoft = Color(0xFFCDF6E3);
  static const dangerSoft = Color(0xFFFFE6E3);
  static const warning = Color(0xFFDF911A);
  static const warningSoft = Color(0xFFFFECC1);

  // "Ink" is the dark feature surface used by the money-flow card and the
  // onboarding icon tile.
  static const ink = Color(0xFF012527);
  static const inkForeground = Color(0xFFEFF7F4);
  static const gradientInkStart = Color(0xFF003737);
  static const gradientInkEnd = Color(0xFF001A1F);

  // Lines
  static const border = Color(0xFFD9E4E1);
  static const input = Color(0xFFD9E4E1);
  static const ring = Color(0xFF005B53);

  // Shadow base, used at low opacity.
  static const shadowBase = Color(0xFF031A1B);
}

/// The same roles, for a dark ground.
abstract final class AppColorsDark {
  const AppColorsDark._();

  static const background = Color(0xFF060F10);
  static const foreground = Color(0xFFEAF0EE);
  static const card = Color(0xFF0E1B1C);
  static const cardForeground = Color(0xFFEAF0EE);
  static const popover = Color(0xFF0E1B1C);
  static const popoverForeground = Color(0xFFEAF0EE);

  // Lighter than the light theme's teal: the same colour on a dark ground
  // would read as almost black.
  static const primary = Color(0xFF55BFB3);
  static const primaryForeground = Color(0xFF001313);
  static const secondary = Color(0xFF172E2B);
  static const secondaryForeground = Color(0xFFCBE5DD);
  static const muted = Color(0xFF1C2627);
  static const mutedForeground = Color(0xFF91A2A3);
  static const accent = Color(0xFFDCBA5C);
  static const accentForeground = Color(0xFF241803);

  static const destructive = Color(0xFFEF6661);
  static const destructiveForeground = Color(0xFF1B0A09);
  static const success = Color(0xFF3FBE90);
  static const successSoft = Color(0xFF003221);
  static const dangerSoft = Color(0xFF451E1C);
  static const warning = Color(0xFFECA851);
  static const warningSoft = Color(0xFF3D2A02);

  // Still a distinct surface, but lifted off the background rather than
  // darker than it, which is what "ink" means on a dark theme.
  static const ink = Color(0xFF10282A);
  static const inkForeground = Color(0xFFE8F1ED);
  static const gradientInkStart = Color(0xFF023536);
  static const gradientInkEnd = Color(0xFF071E22);

  static const border = Color(0xFF2A3535);
  static const input = Color(0xFF2A3535);
  static const ring = Color(0xFF55BFB3);

  static const shadowBase = Color(0xFF000000);
}
