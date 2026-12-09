import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../categories/data/category_repository.dart';
import '../../parsing/domain/transaction_remark.dart';
import '../../../core/formatting/formatters.dart';
import '../../alerts/domain/alert_model.dart';
import '../../messages/domain/sms_message.dart';
import '../../packages/domain/package_model.dart';
import '../../parsing/domain/parser_result.dart';
import '../../transactions/domain/transaction_model.dart';
import '../domain/message_store.dart';

/// Drift-backed ingestion writes.
class DriftMessageStore implements MessageStore {
  DriftMessageStore(this._db);

  final AppDatabase _db;
  static const _uuid = Uuid();

  @override
  Future<bool> writeIngest({
    required SmsMessage message,
    required ParseResult result,
    required bool includeDerived,
  }) {
    // One transaction for the message and everything derived from it. A
    // half-written ingest would leave a transaction whose source message is
    // missing, so there would be no way to verify the figure.
    return _db.transaction(() async {
      final existing = await (_db.select(_db.messages)
            ..where((row) => row.fingerprint.equals(message.fingerprint))
            ..limit(1))
          .getSingleOrNull();

      if (existing != null) return false;

      final now = DateTime.now().toUtc();

      await _db.into(_db.messages).insert(
        MessagesCompanion.insert(
          id: message.id,
          sender: Value(message.sender),
          body: message.body,
          receivedAt: message.receivedAt,
          // The parse result is the authority on these: it is what the parser
          // concluded about this message, not what the caller guessed.
          provider: result.provider,
          category: result.category,
          messageType: result.messageType,
          processingStatus: result.status,
          source: message.source,
          providerConfidence: result.providerConfidence,
          parserVersion: Value(result.parserVersion),
          fingerprint: message.fingerprint,
          createdAt: now,
        ),
      );

      await _db.into(_db.parseAttempts).insert(
        ParseAttemptsCompanion.insert(
          id: _uuid.v4(),
          messageId: message.id,
          parserName: result.provider.name,
          parserVersion: result.parserVersion,
          status: result.status,
          warnings: Value(result.warnings),
          attemptedAt: result.parsedAt,
        ),
      );

      if (!includeDerived) return true;

      final transaction = result.transaction;
      if (transaction != null) {
        // Read from the body rather than from the parse: the receipt wording
        // differs by bank, but a labelled note does not.
        final remark = TransactionRemark.extract(message.body);

        // A rule the user taught, or failing that a guess from their own
        // note. Null is a real answer — it means the transaction arrives
        // uncategorised and the app says so rather than filing it somewhere
        // plausible and wrong.
        final categoryId = await CategoryRepository(_db).resolveFor(
          counterparty: transaction.counterpartyName,
          remark: remark,
        );

        await _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            id: transaction.id,
            messageId: message.id,
            provider: transaction.provider,
            transactionType: transaction.transactionDirection,
            amountMinor: transaction.amountMinor,
            currency: Value(transaction.currency),
            feeMinor: Value(transaction.feeMinor),
            taxMinor: Value(transaction.taxMinor),
            otherChargesMinor: Value(transaction.otherChargesMinor),
            totalDebitMinor: Value(transaction.totalDebitMinor),
            counterpartyName: Value(transaction.counterpartyName),
            counterpartyPhone: Value(transaction.counterpartyPhone),
            accountRef: Value(transaction.accountRef),
            reportedBalanceMinor: Value(transaction.reportedBalanceMinor),
            transactionAt: Value(transaction.transactionAt),
            reference: Value(transaction.reference),
            categoryId: Value(categoryId),
            remark: Value(remark),
            createdAt: now,
          ),
        );
      }

      // A purchase message states the bundle size; a balance message states
      // only what is left. That is the one place a total may come from.
      final statesBundleSize = result.messageType == MessageType.packagePurchased;

      for (final package in result.packages) {
        final instanceId = await _resolveInstance(
          package: package,
          provider: result.provider,
          statesBundleSize: statesBundleSize,
          now: now,
        );

        await _db.into(_db.packageBalances).insert(
          PackageBalancesCompanion.insert(
            id: package.id,
            packageInstanceId: Value(instanceId),
            messageId: message.id,
            resourceType: package.resourceType,
            remainingThousandths: _thousandths(package.remainingAmount),
            unit: package.unit,
            observedAt: package.observedAt,
            expiresAt: Value(package.expiresAt),
            createdAt: now,
          ),
        );
      }

      // Parsers raise alerts for what a single message says — a security
      // code, an expiry notice. A plain transaction says nothing of the
      // sort, so the alert for it is made here, where the record is written.
      // It is recorded regardless of notification preferences: those govern
      // whether the phone buzzes, not whether the app keeps a log.
      final alert = result.alert ??
          (transaction == null
              ? null
              : _transactionAlert(message.id, transaction, now));
      if (alert != null) {
        await _db.into(_db.alerts).insert(
          AlertsCompanion.insert(
            id: alert.id,
            messageId: Value(message.id),
            alertType: alert.alertType,
            title: alert.title,
            description: alert.description,
            priority: alert.priority,
            isRead: Value(alert.isRead),
            createdAt: alert.createdAt,
          ),
        );
      }

      return true;
    });
  }

  /// Describes a transaction plainly enough to read at a glance.
  static AlertRecord _transactionAlert(
    String messageId,
    ParsedTransaction transaction,
    DateTime now,
  ) {
    final isIncoming = transaction.transactionDirection == TransactionDirection.incoming;
    final counterparty = transaction.counterpartyName;

    return AlertRecord(
      id: _uuid.v4(),
      messageId: messageId,
      alertType: AlertType.transaction,
      title: isIncoming
          ? 'Received ${transaction.currency} ${formatEtb(transaction.amount)}'
          : 'Sent ${transaction.currency} ${formatEtb(transaction.amount)}',
      description: counterparty == null
          ? _providerName(transaction.provider)
          : '${isIncoming ? 'From' : 'To'} $counterparty via '
                '${_providerName(transaction.provider)}',
      // Informational: money moving is expected, and only the user can say
      // whether a particular movement is a problem.
      priority: 1,
      createdAt: now,
    );
  }

  static String _providerName(ProviderType provider) {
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

  /// Finds the bundle this reading belongs to, creating it when it is new.
  ///
  /// Returns null when the message gave nothing to match on: an unattributed
  /// reading is better than one attached to the wrong bundle, because two
  /// bundles can share a name while having different expiries.
  Future<String?> _resolveInstance({
    required ParsedPackage package,
    required ProviderType provider,
    required bool statesBundleSize,
    required DateTime now,
  }) async {
    if (package.packageName == null) return null;

    final query = _db.select(_db.packageInstances)
      ..where((row) => row.provider.equalsValue(provider))
      ..where((row) => row.packageName.equals(package.packageName!))
      ..limit(1);

    final expiresAt = package.expiresAt;
    if (expiresAt == null) {
      query.where((row) => row.expiresAt.isNull());
    } else {
      query.where((row) => row.expiresAt.equals(expiresAt.toUtc().millisecondsSinceEpoch));
    }

    final found = await query.getSingleOrNull();
    if (found != null) return found.id;

    final id = _uuid.v4();
    await _db.into(_db.packageInstances).insert(
      PackageInstancesCompanion.insert(
        id: id,
        provider: provider,
        packageName: Value(package.packageName),
        expiresAt: Value(package.expiresAt),
        status: PackageStatus.active,
        initialAmountThousandths: Value(
          statesBundleSize ? _thousandths(package.remainingAmount) : null,
        ),
        unit: Value(package.unit),
        createdAt: now,
      ),
    );
    return id;
  }

  /// Quantities are kept to three decimal places of the unit the provider
  /// used, which is more precision than any provider reports.
  static int _thousandths(double value) => (value * 1000).round();
}
