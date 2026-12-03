import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

/// The application themes.
///
/// The dark palette is derived rather than taken from the reference design,
/// whose dark block dropped the success, warning and ink tokens and inverted
/// the brand colour. Shipping that would have left every semantic signal in
/// the app meaningless on a dark ground.
abstract final class AppTheme {
  const AppTheme._();

  static const ColorScheme _scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.primaryForeground,
    primaryContainer: AppColors.secondary,
    onPrimaryContainer: AppColors.secondaryForeground,
    secondary: AppColors.secondary,
    onSecondary: AppColors.secondaryForeground,
    secondaryContainer: AppColors.secondary,
    onSecondaryContainer: AppColors.secondaryForeground,
    tertiary: AppColors.accent,
    onTertiary: AppColors.accentForeground,
    error: AppColors.destructive,
    onError: AppColors.destructiveForeground,
    errorContainer: AppColors.dangerSoft,
    onErrorContainer: AppColors.destructive,
    surface: AppColors.card,
    onSurface: AppColors.foreground,
    surfaceContainerLowest: AppColors.background,
    surfaceContainerLow: AppColors.background,
    surfaceContainer: AppColors.muted,
    surfaceContainerHigh: AppColors.muted,
    surfaceContainerHighest: AppColors.muted,
    onSurfaceVariant: AppColors.mutedForeground,
    outline: AppColors.border,
    outlineVariant: AppColors.border,
    shadow: AppColors.shadowBase,
    scrim: AppColors.shadowBase,
    inverseSurface: AppColors.ink,
    onInverseSurface: AppColors.inkForeground,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColorsDark.primary,
    onPrimary: AppColorsDark.primaryForeground,
    primaryContainer: AppColorsDark.secondary,
    onPrimaryContainer: AppColorsDark.secondaryForeground,
    secondary: AppColorsDark.secondary,
    onSecondary: AppColorsDark.secondaryForeground,
    secondaryContainer: AppColorsDark.secondary,
    onSecondaryContainer: AppColorsDark.secondaryForeground,
    tertiary: AppColorsDark.accent,
    onTertiary: AppColorsDark.accentForeground,
    error: AppColorsDark.destructive,
    onError: AppColorsDark.destructiveForeground,
    errorContainer: AppColorsDark.dangerSoft,
    onErrorContainer: AppColorsDark.destructive,
    surface: AppColorsDark.card,
    onSurface: AppColorsDark.foreground,
    surfaceContainerLowest: AppColorsDark.background,
    surfaceContainerLow: AppColorsDark.background,
    surfaceContainer: AppColorsDark.muted,
    surfaceContainerHigh: AppColorsDark.muted,
    surfaceContainerHighest: AppColorsDark.muted,
    onSurfaceVariant: AppColorsDark.mutedForeground,
    outline: AppColorsDark.border,
    outlineVariant: AppColorsDark.border,
    shadow: AppColorsDark.shadowBase,
    scrim: AppColorsDark.shadowBase,
    inverseSurface: AppColorsDark.foreground,
    onInverseSurface: AppColorsDark.background,
  );

  static ThemeData dark() => _build(
    scheme: _darkScheme,
    tokens: AppTokens.dark,
    background: AppColorsDark.background,
    overlayStyle: SystemUiOverlayStyle.light,
  );

  static ThemeData light() => _build(
    scheme: _scheme,
    tokens: AppTokens.light,
    background: AppColors.background,
    overlayStyle: SystemUiOverlayStyle.dark,
  );

  static ThemeData _build({
    required ColorScheme scheme,
    required AppTokens tokens,
    required Color background,
    required SystemUiOverlayStyle overlayStyle,
  }) {
    final textTheme = buildTextTheme(
      onSurface: scheme.onSurface,
      muted: scheme.onSurfaceVariant,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      fontFamily: AppFonts.sans,
      textTheme: textTheme,
      extensions: [tokens],
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(color: tokens.border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: scheme.onSurface, size: 20),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.display(24, color: scheme.onSurface),
        systemOverlayStyle: overlayStyle,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.secondary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.ink,
        contentTextStyle: AppText.sm.copyWith(color: tokens.inkForeground),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.tile),
      ),
    );
  }
}
