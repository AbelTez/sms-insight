import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/widgets/async_view.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/card_list_sliver.dart';
import '../../../shared/widgets/filter_chip_row.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/status_pill.dart';
import 'models/message_view.dart';

enum _MessageFilter {
  all('All', null),
  recognized('Recognized', true),
  unrecognized('Unrecognized', false);

  const _MessageFilter(this.label, this.recognizedOnly);

  final String label;

  /// Null asks for everything.
  final bool? recognizedOnly;
}

/// The original SMS archive.
///
/// Unrecognized messages are listed here and kept: they are never discarded,
/// and they are the queue of templates the parsers still need to learn.
class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  _MessageFilter _filter = _MessageFilter.all;
  String? _expandedId;

  /// Non-null once the user has long-pressed something. Selection is a mode
  /// rather than a permanent row of checkboxes: the archive is for reading,
  /// and most visits are not about deleting anything.
  Set<String>? _selected;

  bool get _selecting => _selected != null;

  void _toggle(String id) {
    final current = _selected;
    if (current == null) return;
    setState(() {
      current.contains(id) ? current.remove(id) : current.add(id);
      // Unselecting the last one leaves the mode, so there is always a way
      // out without a separate cancel.
      if (current.isEmpty) _selected = null;
    });
  }

  Future<void> _deleteSelected() async {
    final chosen = _selected;
    if (chosen == null || chosen.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          chosen.length == 1
              ? 'Delete this message?'
              : 'Delete ${chosen.length} messages?',
        ),
        content: const Text(
          'The text is removed and the space it took is returned. Any '
          'transactions read from these messages stay in your history and '
          'your totals — only the original wording goes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep them'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final removed = await ref.read(messageRepositoryProvider).forget(chosen);
    if (!mounted) return;
    setState(() => _selected = null);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          removed == 1 ? 'Message deleted.' : '$removed messages deleted.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final messages = ref.watch(messagesProvider(_filter.recognizedOnly));
    final selected = _selected;

    // A sliver list rather than a column of tiles: the archive keeps every
    // message ever received, so the rows are built as they are scrolled to.
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ScreenHeader(
            title: _selecting ? '${selected!.length} selected' : 'Messages',
            subtitle: _selecting
                ? 'Long press another, or delete these'
                : 'Original SMS archive',
            onBack: _selecting
                ? () => setState(() => _selected = null)
                : widget.onBack,
            trailing: _selecting
                ? IconButton(
                    onPressed: _deleteSelected,
                    tooltip: 'Delete selected',
                    icon: Icon(AppIcons.delete, color: theme.tokens.danger),
                  )
                : null,
          ),
        ),
        SliverToBoxAdapter(
          child: FilterChipRow<_MessageFilter>(
            options: _MessageFilter.values,
            selected: _filter,
            onSelected: (value) => setState(() => _filter = value),
            labelOf: (value) => value.label,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: Gap.md)),
        SliverAsyncView(
          value: messages,
          builder: (visible) => visible.isEmpty
              ? SliverToBoxAdapter(
                  child: EmptyState(
                    icon: AppIcons.archive,
                    title: 'No messages stored',
                    message: _filter == _MessageFilter.all
                        ? 'Every message the app receives is kept here, '
                              'including ones no parser understood.'
                        : 'Nothing matches this filter.',
                  ),
                )
              : CardListSliver(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final message = visible[index];
                    final isSelected = selected?.contains(message.id) ?? false;
                    return _MessageTile(
                      message: message,
                      isExpanded: !_selecting && _expandedId == message.id,
                      isSelected: isSelected,
                      selecting: _selecting,
                      onTap: () {
                        if (_selecting) {
                          _toggle(message.id);
                          return;
                        }
                        setState(() {
                          _expandedId = _expandedId == message.id
                              ? null
                              : message.id;
                        });
                      },
                      onLongPress: () => setState(
                        () => _selected = {...?_selected, message.id},
                      ),
                    );
                  },
                ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: Gap.xl)),
      ],
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({
    required this.message,
    required this.isExpanded,
    required this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.selecting = false,
  });

  final MessageView message;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final bool selecting;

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
      onLongPress: onLongPress,
      // Tinted rather than ticked: a checkbox column would be present on
      // every visit to a screen that is mostly for reading.
      child: ColoredBox(
        color: isSelected
            ? theme.colorScheme.primary.withValues(alpha: 0.10)
            : Colors.transparent,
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
                    style: AppText.xs.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.xs),
              Text(
                message.body,
                maxLines: isExpanded ? null : 2,
                overflow: isExpanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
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
      ),
    );
  }
}
