import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/progress_ring.dart';
import '../../../shared/widgets/screen_header.dart';
import 'models/resource_view.dart';
import 'widgets/resource_meta.dart';

/// One resource in full: the latest reported figure, when it was reported,
/// when it expires, and every earlier reading.
class ResourceDetailScreen extends StatefulWidget {
  const ResourceDetailScreen({super.key, required this.resource, this.onBack});

  final ResourceView resource;
  final VoidCallback? onBack;

  @override
  State<ResourceDetailScreen> createState() => _ResourceDetailScreenState();
}

class _ResourceDetailScreenState extends State<ResourceDetailScreen> {
  bool _showSms = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resource = widget.resource;
    final expiresAt = resource.expiresAt;
    final sourceSms = resource.sourceSms;

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl * 2),
      children: [
        ScreenHeader(
          title: resource.kind.label,
          subtitle: resource.name,
          onBack: widget.onBack,
        ),
        AppCard(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          padding: const EdgeInsets.symmetric(vertical: Gap.xl, horizontal: Gap.lg),
          child: Column(
            children: [
              ProgressRing(
                fraction: resource.fraction,
                size: 160,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Centre content stays within the ring whatever the
                    // magnitude of the figure.
                    Icon(
                      resourceIcon(resource.kind),
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: Gap.xs),
                    SizedBox(
                      width: 110,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatQuantity(resource.remaining),
                          style: AppText.number(36, color: theme.colorScheme.onSurface),
                        ),
                      ),
                    ),
                    Text(
                      resource.total != null
                          ? '${resource.unit} left of ${formatQuantity(resource.total!)}'
                          : '${resource.unit} left',
                      style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.screen),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: 'Expires',
                      value: expiresAt != null ? formatExpiry(expiresAt) : 'Not reported',
                      valueColor: expiresAt != null
                          ? expiryTone(theme, daysUntil(expiresAt))
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Container(width: 1, height: 36, color: theme.tokens.border),
                  Expanded(
                    child: _Stat(
                      label: 'Last reported',
                      value: formatSmsDate(resource.observedAt),
                      valueColor: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SectionTitle(title: 'Reported history'),
        AppCard(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          padding: const EdgeInsets.symmetric(vertical: Gap.sm, horizontal: Gap.lg),
          child: resource.history.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.md),
                  child: Text(
                    'Only one report so far',
                    style: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, entry) in resource.history.indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: index == 0
                                    ? theme.colorScheme.primary
                                    : theme.tokens.border,
                              ),
                            ),
                            const SizedBox(width: Gap.md),
                            Expanded(
                              child: Text(
                                formatSmsDate(entry.observedAt),
                                style: AppText.sm.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Text(
                              '${formatQuantity(entry.remaining)} ${resource.unit}',
                              style: AppText.number(
                                14,
                                weight: FontWeight.w600,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        if (sourceSms != null) ...[
          const SizedBox(height: Gap.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: OutlineAction(
              icon: AppIcons.sourceMessage,
              label: '${_showSms ? 'Hide' : 'View'} source SMS',
              onPressed: () => setState(() => _showSms = !_showSms),
              trailing: Icon(
                _showSms ? Icons.expand_less_rounded : AppIcons.forward,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (_showSms)
            Padding(
              padding: const EdgeInsets.only(
                left: Gap.screen,
                right: Gap.screen,
                top: Gap.sm,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: AppRadius.card,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Gap.lg),
                  child: Text(
                    sourceSms,
                    style: AppText.xs.copyWith(
                      fontFamily: 'monospace',
                      height: 1.6,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.valueColor});

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          label,
          style: AppText.xxs.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          textAlign: TextAlign.center,
          style: AppText.sm.copyWith(fontWeight: FontWeight.w700, color: valueColor),
        ),
      ],
    );
  }
}
