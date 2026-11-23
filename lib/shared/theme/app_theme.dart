import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

/// The application theme.
///
/// Light only, deliberately: the reference design's dark palette is incomplete
/// (it drops the success/warning/ink tokens and inverts the brand colour), so
/// shipping it as-is would break every semantic signal in the UI.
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

  static ThemeData light() {
    final textTheme = buildTextTheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: _scheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      fontFamily: AppFonts.sans,
      textTheme: textTheme,
      extensions: const [AppTokens.light],
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.foreground, size: 20),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppText.display(24, color: AppColors.foreground),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.secondary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: AppText.sm.copyWith(color: AppColors.inkForeground),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.tile),
      ),
    );
  }
}
