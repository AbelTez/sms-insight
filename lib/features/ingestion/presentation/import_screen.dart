import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/formatting/formatters.dart';
import '../../../shared/theme/app_icons.dart';
import '../../../shared/theme/app_tokens.dart';
import '../../../shared/theme/app_typography.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/detail_row.dart';
import '../../../shared/widgets/screen_header.dart';
import '../../messages/domain/sms_message.dart';
import '../../packages/domain/package_model.dart';
import '../../parsing/domain/normalization_utils.dart';
import '../../parsing/domain/parser_registry.dart';
import '../../parsing/domain/parser_result.dart';
import '../../parsing/domain/provider_directory.dart';
import '../../transactions/domain/transaction_model.dart';

/// Check a message: paste one, see exactly what the parser extracted.
///
/// Nothing here is ever recorded. A pasted message has no originating
/// address, so the app cannot know who really sent it or whether the text was
/// edited; treating it as a transaction would put unverifiable figures into
/// history and totals. History and totals come only from messages the app
/// receives itself, from an address that matches a known provider.
///
/// The preview runs the real provider parsers rather than a mock, so what is
/// shown is exactly what the engine understood.
class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key, this.onBack, this.registry});

  final VoidCallback? onBack;

  /// Injectable for tests; defaults to the three supported providers.
  final ParserRegistry? registry;

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final TextEditingController _controller = TextEditingController();
  late final ParserRegistry _registry = widget.registry ?? ParserRegistry();
  static const _uuid = Uuid();

  ParseResult? _result;

  /// A redacted Telebirr template, so the example exercises a real parser
  /// path rather than placeholder text.
  static const _exampleSms =
      'Dear Customer, You have received ETB 4,500.00 from Abebe Kebede'
      '(2519****4521) on 23/11/2026 09:42:11. Your transaction number is '
      'CKN7H2LQ9P. Your current E-Money Account balance is ETB 18,230.50. '
      'Thank you for using telebirr Ethio telecom';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _read() {
    final body = _controller.text.trim();
    if (body.isEmpty) return;

    final receivedAt = DateTime.now();
    final message = SmsMessage(
      id: _uuid.v4(),
      // A pasted message carries no sender, so provider identification has to
      // come from the body alone.
      body: body,
      receivedAt: receivedAt,
      fingerprint: NormalizationUtils.generateFingerprint(null, receivedAt, body),
      createdAt: receivedAt,
    );

    setState(() => _result = _registry.parse(message));
  }

  void _discard() {
    setState(() {
      _controller.clear();
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = _result;

    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl * 2),
      children: [
        ScreenHeader(
          title: 'Check a message',
          subtitle: 'Nothing pasted here is saved',
          onBack: widget.onBack,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: TextField(
            controller: _controller,
            maxLines: 6,
            minLines: 6,
            onChanged: (_) {
              if (_result != null) setState(() => _result = null);
            },
            style: AppText.sm.copyWith(color: theme.colorScheme.onSurface),
            decoration: InputDecoration(
              hintText: 'Paste a CBE, Telebirr or Ethio Telecom message here…',
              hintStyle: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
              filled: true,
              fillColor: theme.colorScheme.surface,
              contentPadding: const EdgeInsets.all(Gap.lg),
              border: OutlineInputBorder(
                borderRadius: AppRadius.card,
                borderSide: BorderSide(color: theme.tokens.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.card,
                borderSide: BorderSide(color: theme.tokens.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.card,
                borderSide: BorderSide(color: theme.colorScheme.primary),
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: theme.colorScheme.secondary,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.pill),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  _controller.text = _exampleSms;
                  setState(() => _result = null);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: 6),
                  child: Text(
                    'Use example',
                    style: AppText.xs.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
          child: ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => PrimaryButton(
              label: 'Read message',
              onPressed: _controller.text.trim().isEmpty ? null : _read,
            ),
          ),
        ),
        if (result != null) ...[
          const SizedBox(height: Gap.screen),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.screen),
            child: _ResultCard(result: result, onDiscard: _discard),
          ),
        ],
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.onDiscard});

  final ParseResult result;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    final (icon, tone, headline) = switch (result.status) {
      ParseStatus.parsed => (
        AppIcons.parsed,
        tokens.success,
        'Recognized · ${_providerLabel(result.provider)} ${_typeLabel(result.messageType)}',
      ),
      ParseStatus.partial => (
        AppIcons.partial,
        tokens.warning,
        'Partly recognized · ${_providerLabel(result.provider)}',
      ),
      ParseStatus.unrecognized => (
        AppIcons.info,
        theme.colorScheme.onSurfaceVariant,
        'Not recognized',
      ),
      ParseStatus.failed => (AppIcons.critical, tokens.danger, 'Could not be read'),
    };

    final rows = _rows(result);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: tone),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  headline,
                  style: AppText.xs.copyWith(fontWeight: FontWeight.w700, color: tone),
                ),
              ),
            ],
          ),
          if (result.provider != ProviderType.unknown)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                result.providerConfidence == ProviderConfidence.verifiedSender
                    ? 'Sender address verified'
                    : 'Sender unknown · provider guessed from the wording',
                style: AppText.micro.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: Gap.sm),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Gap.sm),
              child: Text(
                result.warnings.isEmpty
                    ? 'No supported template matched this message. It would be kept '
                          'in the archive so the parser can learn it later.'
                    : result.warnings.first,
                style: AppText.sm.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            DividedColumn(children: rows),
          const SizedBox(height: Gap.md),
          // There is deliberately no save action. See the class comment.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AppIcons.info, size: 15, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Not added to history or totals. Those come only from messages '
                  'the app receives from a verified provider address.',
                  style: AppText.xs.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          OutlineAction(icon: AppIcons.delete, label: 'Clear', onPressed: onDiscard),
        ],
      ),
    );
  }

  List<Widget> _rows(ParseResult result) {
    final transaction = result.transaction;
    final rows = <Widget>[];

    if (transaction != null) {
      rows.addAll(_transactionRows(transaction));
    }

    for (final package in result.packages) {
      rows.add(
        DetailRow(
          label: _resourceLabel(package.resourceType),
          value: '${formatQuantity(package.remainingAmount)} ${package.unit}'
              '${package.expiresAt != null ? ' · to ${formatExpiry(package.expiresAt!)}' : ''}',
        ),
      );
    }

    final alert = result.alert;
    if (transaction == null && result.packages.isEmpty && alert != null) {
      rows.add(DetailRow(label: 'Alert', value: alert.title));
    }

    return rows;
  }

  List<Widget> _transactionRows(ParsedTransaction transaction) {
    return [
      DetailRow(label: 'Type', value: _directionLabel(transaction.transactionDirection)),
      DetailRow(
        label: 'Amount',
        value: '${formatEtb(transaction.amount)} ${transaction.currency}',
        isStrong: true,
      ),
      if (transaction.counterpartyName != null)
        DetailRow(
          label: transaction.transactionDirection == TransactionDirection.incoming
              ? 'From'
              : 'To',
          value: transaction.counterpartyName!,
        ),
      if (transaction.fee != null)
        DetailRow(label: 'Service fee', value: '${formatEtb(transaction.fee!)} ETB'),
      if (transaction.tax != null)
        DetailRow(label: 'VAT', value: '${formatEtb(transaction.tax!)} ETB'),
      if (transaction.reference != null)
        DetailRow(label: 'Reference', value: transaction.reference!),
      if (transaction.reportedBalance != null)
        DetailRow(
          label: 'Reported balance',
          value: '${formatEtb(transaction.reportedBalance!)} ETB',
        ),
    ];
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
    ProviderType.unknown => 'Unknown provider',
  };
}

String _typeLabel(MessageType type) {
  return switch (type) {
    MessageType.moneyReceived => 'transfer in',
    MessageType.moneySent => 'transfer out',
    MessageType.accountDebit => 'account debit',
    MessageType.payment => 'payment',
    MessageType.packagePurchased => 'package purchase',
    MessageType.packageBalance => 'package balance',
    MessageType.packageExpired => 'package expiry',
    MessageType.packageExhausted => 'package exhausted',
    MessageType.lowBalance => 'low balance',
    MessageType.securityAlert => 'security alert',
    MessageType.unknown => 'message',
  };
}

String _directionLabel(TransactionDirection direction) {
  return switch (direction) {
    TransactionDirection.incoming => 'Received',
    TransactionDirection.outgoing => 'Sent',
    TransactionDirection.debit => 'Debit',
    TransactionDirection.payment => 'Payment',
    TransactionDirection.unknown => 'Unknown',
  };
}

String _resourceLabel(ResourceType type) {
  return switch (type) {
    ResourceType.data => 'Internet',
    ResourceType.voice => 'Voice',
    ResourceType.sms => 'SMS',
    ResourceType.nightData => 'Night data',
    ResourceType.other => 'Resource',
  };
}
