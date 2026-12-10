import 'package:material_ui/material_ui.dart';

/// Material equivalents for the Lucide icons used by the reference design.
///
/// Kept in one place so the icon vocabulary stays consistent and a swap only
/// has to happen here.
abstract final class AppIcons {
  const AppIcons._();

  // Navigation
  static const home = Icons.home_outlined;
  static const money = Icons.swap_horiz_rounded;
  static const packages = Icons.wifi_rounded;
  static const alerts = Icons.notifications_outlined;
  static const settings = Icons.settings_outlined;
  static const back = Icons.chevron_left_rounded;
  static const forward = Icons.chevron_right_rounded;

  // Transactions
  static const incoming = Icons.south_west_rounded;
  static const outgoing = Icons.north_east_rounded;
  static const payment = Icons.shopping_bag_outlined;

  // Resources
  static const internet = Icons.wifi_rounded;
  static const voice = Icons.call_outlined;
  static const sms = Icons.sms_outlined;
  static const nightData = Icons.nightlight_round;

  // Signals
  static const critical = Icons.gpp_maybe_outlined;
  static const warning = Icons.warning_amber_rounded;
  static const info = Icons.info_outline_rounded;
  static const parsed = Icons.check_circle_outline_rounded;
  static const partial = Icons.pending_outlined;

  // Actions and settings
  static const search = Icons.search_rounded;
  static const filter = Icons.tune_rounded;
  static const add = Icons.add_rounded;
  static const paste = Icons.content_paste_rounded;
  static const sourceMessage = Icons.description_outlined;
  static const archive = Icons.forum_outlined;
  static const shieldCheck = Icons.verified_user_outlined;
  static const lock = Icons.lock_outline;
  static const hideAmounts = Icons.visibility_off_outlined;
  static const reveal = Icons.visibility_outlined;
  static const conceal = Icons.visibility_off_outlined;
  static const provider = Icons.account_balance_outlined;
  static const device = Icons.smartphone_rounded;
  static const quietHours = Icons.nightlight_round;
  static const delete = Icons.delete_outline_rounded;

  /// The month's summary and the advice built from it.
  static const insights = Icons.auto_graph_rounded;
  static const onboardingIntro = Icons.auto_awesome_rounded;
}
