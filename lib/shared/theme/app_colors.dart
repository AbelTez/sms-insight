import 'package:material_ui/material_ui.dart';

/// Raw design tokens, converted once from the oklch values in the
/// reference design's `styles.css` to sRGB.
///
/// Do not hand-edit these: they are the single source of truth for colour and
/// are derived from the design system, not chosen here. Only the light palette
/// is defined — the reference design's dark block is incomplete (it never
/// defines success/warning/ink or their soft variants), so dark mode is a
/// separate design pass.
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
