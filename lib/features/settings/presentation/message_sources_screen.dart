import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_providers.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_view.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../../shared/widgets/soft_banner.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../parsing/domain/parser_result.dart';
import '../../parsing/domain/provider_directory.dart';
import '../data/trusted_sender_repository.dart';

/// Which addresses the app treats as a provider.
///
/// The built-in list cannot cover every short code, and people bank in
/// different places, so the user can add their own. Addresses are never
/// inferred from message wording: anyone can write "CBE" in a text, so a
/// sender becomes trusted only because the user says it is theirs.
class MessageSourcesScreen extends ConsumerWidget {
  const MessageSourcesScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl * 2),
      children: [
        ScreenHeader(
          title: 'Message sources',
          subtitle: 'Which senders count',
          onBack: onBack,
          trailing: TextButton(
            onPressed: () => _addByHand(context, ref),
            child: Text(
              'Add',
              style: AppText.xs.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        SoftBanner(
          icon: AppIcons.shieldCheck,
          iconColor: theme.colorScheme.onSecondary,
          background: theme.colorScheme.secondary,
          title: 'Only these addresses build your history',
          subtitle: 'Messages from anything else are kept and readable, but '
              'never counted.',
        ),
        const SectionTitle(title: 'Seen on this phone'),
        AsyncView(
          value: ref.watch(unknownSendersProvider),
          builder: (unknown) => _UnknownSenders(
            senders: unknown,
            onAdd: (entry) => _askProvider(context, ref, entry),
          ),
        ),
        const SectionTitle(title: 'Your sources'),
        AsyncView(
          value: ref.watch(trustedSendersProvider),
          builder: (trusted) => _TrustedSenders(
            senders: trusted,
            onRemove: (address) =>
                ref.read(trustedSenderRepositoryProvider).revoke(address),
          ),
        ),
        const SectionTitle(title: 'Built in'),
        _BuiltInSenders(),
      ],
    );
  }

  /// Asks which provider writes from an address. A sender is only useful once
  /// the app knows whose templates to read it with.
  Future<void> _askProvider(
    BuildContext context,
    WidgetRef ref,
    UnknownSenderEntry entry,
  ) async {
    final provider = await showDialog<ProviderType>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Who sends from ${entry.address}?'),
        children: [
          for (final option in const [
            ProviderType.cbe,
            ProviderType.cbeBirr,
            ProviderType.telebirr,
            ProviderType.ethioTelecom,
            ProviderType.boa,
            ProviderType.dashen,
            ProviderType.enat,
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(option),
              child: Text(
                option == entry.suggestedProvider
                    // A guess from the wording, offered for confirmation
                    // rather than acted on.
                    ? '${_providerLabel(option)} · looks like this'
                    : _providerLabel(option),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.screen, Gap.sm, Gap.screen, Gap.md),
            child: Text(
              'Pick the provider whose message wording this sender uses. If it '
              'is none of these, the app has no parser for it yet and its '
              'messages stay in the archive only.',
              style: AppText.xs.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );

    if (provider == null) return;
    await ref
        .read(trustedSenderRepositoryProvider)
        .trust(address: entry.address, provider: provider);
  }

  /// Adds an address the user types in.
  ///
  /// Typed by hand on purpose: there is no contact picker, because a contact
  /// name is something anyone can choose. Only the address decides anything.
  Future<void> _addByHand(BuildContext context, WidgetRef ref) async {
    final entry = await showDialog<({String address, ProviderType provider})>(
      context: context,
      builder: (context) => const _AddSourceDialog(),
    );
    if (entry == null) return;
    await ref
        .read(trustedSenderRepositoryProvider)
        .trust(address: entry.address, provider: entry.provider);
  }
}

/// Collects an address and who sends from it, warning when the address looks
/// like somebody's phone rather than a provider's short code.
class _AddSourceDialog extends StatefulWidget {
  const _AddSourceDialog();

  @override
  State<_AddSourceDialog> createState() => _AddSourceDialogState();
}

class _AddSourceDialogState extends State<_AddSourceDialog> {
  final TextEditingController _address = TextEditingController();
  ProviderType? _provider;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kind = ProviderDirectory.classify(_address.text);
    final canSubmit = kind != SenderAddressKind.invalid && _provider != null;

    return AlertDialog(
      title: const Text('Add a source'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _address,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Sender address',
              hintText: '127, CBE, 8294',
            ),
          ),
          if (kind == SenderAddressKind.personalNumber)
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: Text(
                'This looks like a personal phone number rather than a '
                'provider short code. Every message from it will be believed, '
                'so only add it if you are certain your provider writes from '
                'this number.',
                style: AppText.xs.copyWith(height: 1.4, color: theme.tokens.warning),
              ),
            ),
          const SizedBox(height: Gap.lg),
          Text(
            'Whose message wording does it use?',
            style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          RadioGroup<ProviderType>(
            groupValue: _provider,
            onChanged: (value) => setState(() => _provider = value),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in const [
                  ProviderType.cbe,
                  ProviderType.cbeBirr,
                  ProviderType.telebirr,
                  ProviderType.ethioTelecom,
                  ProviderType.boa,
                  ProviderType.dashen,
                  ProviderType.enat,
                ])
                  RadioListTile<ProviderType>(
                    value: option,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(_providerLabel(option), style: AppText.sm),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: canSubmit
              ? () => Navigator.of(context).pop((
                  address: _address.text,
                  provider: _provider!,
                ))
              : null,
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _UnknownSenders extends StatelessWidget {
  const _UnknownSenders({required this.senders, required this.onAdd});

  final List<UnknownSenderEntry> senders;
  final ValueChanged<UnknownSenderEntry> onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (senders.isEmpty) {
      return const EmptyState(
        icon: AppIcons.archive,
        title: 'Nothing unrecognised',
        message: 'Senders the app does not recognise will be listed here, so '
            'you can add the ones you know.',
      );
    }

    return AppCard.flush(
      margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
      child: DividedColumn(
        children: [
          for (final sender in senders)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          sender.address,
                          style: AppText.sm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          '${sender.messageCount} message'
                          '${sender.messageCount == 1 ? '' : 's'} · not counted',
                          style: AppText.xs.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => onAdd(sender),
                    child: Text(
                      'Trust',
                      style: AppText.xs.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TrustedSenders extends StatelessWidget {
  const _TrustedSenders({required this.senders, required this.onRemove});

  final List<TrustedSenderEntry> senders;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (senders.isEmpty) {
      return const EmptyState(
        icon: AppIcons.provider,
        title: 'No sources added',
        message: 'The built-in addresses below are already trusted.',
      );
    }

    return AppCard.flush(
      margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
      child: DividedColumn(
        children: [
          for (final sender in senders)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          sender.label ?? sender.address,
                          style: AppText.sm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          '${sender.address} · ${_providerLabel(sender.provider)}',
                          style: AppText.xs.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => onRemove(sender.address),
                    tooltip: 'Remove ${sender.address}',
                    icon: Icon(AppIcons.delete, size: 20, color: theme.tokens.danger),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BuiltInSenders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard.flush(
      margin: const EdgeInsets.symmetric(horizontal: Gap.screen),
      child: DividedColumn(
        children: [
          for (final entry in ProviderDirectory.senderAddresses.entries)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _providerLabel(entry.key),
                          style: AppText.sm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          entry.value.join(', '),
                          style: AppText.xs.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppTag(
                    label: 'Built in',
                    foreground: theme.colorScheme.onSecondary,
                    background: theme.colorScheme.secondary,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _providerLabel(ProviderType provider) {
  return switch (provider) {
    ProviderType.cbe => 'CBE',
    ProviderType.cbeBirr => 'CBE Birr',
    ProviderType.telebirr => 'Telebirr',
    ProviderType.ethioTelecom => 'Ethio Telecom',
    ProviderType.boa => 'Bank of Abyssinia',
    ProviderType.dashen => 'Dashen Bank',
    ProviderType.enat => 'Enat Bank',
    ProviderType.unknown => 'Unknown',
  };
}
