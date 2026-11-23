import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/filter_chip_row.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/status_pill.dart';
import 'models/message_view.dart';

enum _MessageFilter {
  all('All'),
  recognized('Recognized'),
  unrecognized('Unrecognized');

  const _MessageFilter(this.label);

  final String label;
}

/// The original SMS archive.
///
/// Unrecognized messages are listed here and kept: they are never discarded,
/// and they are the queue of templates the parsers still need to learn.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key, required this.messages, this.onBack});

  final List<MessageView> messages;
  final VoidCallback? onBack;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  _MessageFilter _filter = _MessageFilter.all;
  String? _expandedId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = widget.messages.where((message) {
      return switch (_filter) {
        _MessageFilter.all => true,
        _MessageFilter.recognized => message.state.isRecognized,
        _MessageFilter.unrecognized => !message.state.isRecognized,
      };
    }).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        ScreenHeader(
          title: 'Messages',
          subtitle: 'Original SMS archive',
          onBack: widget.onBack,
        ),
        FilterChipRow<_MessageFilter>(
          options: _MessageFilter.values,
          selected: _filter,
          onSelected: (value) => setState(() => _filter = value),
          labelOf: (value) => value.label,
        ),
        const SizedBox(height: Gap.md),
        AppCard.flush(
          margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: visible.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(Gap.xl),
                  child: Center(
                    child: Text(
                      'No messages here',
                      style: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                )
              : DividedColumn(
                  children: [
                    for (final message in visible)
                      _MessageTile(
                        message: message,
                        isExpanded: _expandedId == message.id,
                        onTap: () => setState(() {
                          _expandedId = _expandedId == message.id ? null : message.id;
                        }),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({
    required this.message,
    required this.isExpanded,
    required this.onTap,
  });

  final MessageView message;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    final (stateForeground, stateBackground) = switch (message.state) {
      MessageParseState.parsed => (tokens.success, tokens.successSoft),
      MessageParseState.partial => (tokens.warning, tokens.warningSoft),
      MessageParseState.unrecognized => (
        theme.colorScheme.onSurfaceVariant,
        theme.colorScheme.surfaceContainerHighest,
      ),
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(Gap.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: message.sender,
                      style: AppText.sm.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                      children: [
                        TextSpan(
                          text: ' · ${message.provider}',
                          style: AppText.sm.copyWith(
                            fontWeight: FontWeight.w400,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  formatSmsDate(message.receivedAt),
                  style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: Gap.xs),
            Text(
              message.body,
              maxLines: isExpanded ? null : 2,
              overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: AppText.xs.copyWith(
                height: isExpanded ? 1.6 : null,
                fontFamily: isExpanded ? 'monospace' : null,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.sm),
            Row(
              children: [
                AppTag(
                  label: message.state.label,
                  foreground: stateForeground,
                  background: stateBackground,
                ),
                const SizedBox(width: 6),
                AppTag(
                  label: message.category,
                  foreground: theme.colorScheme.onSecondary,
                  background: theme.colorScheme.secondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
