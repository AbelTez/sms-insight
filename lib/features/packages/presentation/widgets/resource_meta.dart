import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/app_icons.dart';
import '../../../../shared/theme/app_tokens.dart';
import '../models/resource_view.dart';

IconData resourceIcon(ResourceKind kind) {
  return switch (kind) {
    ResourceKind.internet => AppIcons.internet,
    ResourceKind.voice => AppIcons.voice,
    ResourceKind.sms => AppIcons.sms,
    ResourceKind.nightData => AppIcons.nightData,
    ResourceKind.other => AppIcons.provider,
  };
}

/// Expiry urgency colour: red on the last day, amber within three days,
/// otherwise the brand colour. Always accompanied by the day count in text.
Color expiryTone(ThemeData theme, int daysLeft) {
  final tokens = theme.tokens;
  if (daysLeft <= 1) return tokens.danger;
  if (daysLeft <= 3) return tokens.warning;
  return theme.colorScheme.primary;
}
