import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Design tokens that have no home in Material's [ColorScheme].
///
/// Read these through `Theme.of(context).tokens` (see [AppTokensContext]) so
/// screens never reference [AppColors] directly.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.warningSoft,
    required this.ink,
    required this.inkForeground,
    required this.inkGradient,
    required this.cardShadow,
    required this.border,
  });

  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warning;
  final Color warningSoft;
  final Color ink;
  final Color inkForeground;
  final Gradient inkGradient;
  final List<BoxShadow> cardShadow;
  final Color border;

  static const light = AppTokens(
    success: AppColors.success,
    successSoft: AppColors.successSoft,
    danger: AppColors.destructive,
    dangerSoft: AppColors.dangerSoft,
    warning: AppColors.warning,
    warningSoft: AppColors.warningSoft,
    ink: AppColors.ink,
    inkForeground: AppColors.inkForeground,
    // 145deg in CSS runs top-left to bottom-right.
    inkGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.gradientInkStart, AppColors.gradientInkEnd],
    ),
    cardShadow: [
      BoxShadow(
        color: Color(0x0F031A1B),
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x2E031A1B),
        blurRadius: 24,
        spreadRadius: -12,
        offset: Offset(0, 8),
      ),
    ],
    border: AppColors.border,
  );

  static const dark = AppTokens(
    success: AppColorsDark.success,
    successSoft: AppColorsDark.successSoft,
    danger: AppColorsDark.destructive,
    dangerSoft: AppColorsDark.dangerSoft,
    warning: AppColorsDark.warning,
    warningSoft: AppColorsDark.warningSoft,
    ink: AppColorsDark.ink,
    inkForeground: AppColorsDark.inkForeground,
    inkGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColorsDark.gradientInkStart, AppColorsDark.gradientInkEnd],
    ),
    // Heavier than the light theme's: a soft shadow is invisible on a dark
    // ground, so cards are separated by their own surface and a firmer edge.
    cardShadow: [
      BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
    border: AppColorsDark.border,
  );

  @override
  AppTokens copyWith({
    Color? success,
    Color? successSoft,
    Color? danger,
    Color? dangerSoft,
    Color? warning,
    Color? warningSoft,
    Color? ink,
    Color? inkForeground,
    Gradient? inkGradient,
    List<BoxShadow>? cardShadow,
    Color? border,
  }) {
    return AppTokens(
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      ink: ink ?? this.ink,
      inkForeground: inkForeground ?? this.inkForeground,
      inkGradient: inkGradient ?? this.inkGradient,
      cardShadow: cardShadow ?? this.cardShadow,
      border: border ?? this.border,
    );
  }

  @override
  AppTokens lerp(AppTokens? other, double t) {
    if (other == null) return this;
    return AppTokens(
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkForeground: Color.lerp(inkForeground, other.inkForeground, t)!,
      inkGradient: t < 0.5 ? inkGradient : other.inkGradient,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

/// Corner radii. The design sets `--radius: 1rem` and derives the rest from it.
abstract final class AppRadius {
  const AppRadius._();

  static const double sm = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double xl2 = 24;
  static const double xl3 = 28;

  static const card = BorderRadius.all(Radius.circular(xl2));
  static const feature = BorderRadius.all(Radius.circular(xl3));
  static const tile = BorderRadius.all(Radius.circular(xl));
  static const pill = BorderRadius.all(Radius.circular(999));
}

/// The design's spacing scale: one unit is 4dp.
abstract final class Gap {
  const Gap._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double screen = 20;
  static const double xl = 24;
}

extension AppTokensContext on ThemeData {
  AppTokens get tokens => extension<AppTokens>() ?? AppTokens.light;
}
