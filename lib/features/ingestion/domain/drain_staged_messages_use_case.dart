import 'package:uuid/uuid.dart';

import '../../messages/domain/sms_message.dart';
import '../../parsing/domain/message_source.dart';
import '../../parsing/domain/normalization_utils.dart';
import 'ingest_message_use_case.dart';
import 'message_store.dart';
import 'sms_gateway.dart';

/// What a drain accomplished.
class DrainReport {
  const DrainReport({
    this.recorded = 0,
    this.storedOnly = 0,
    this.duplicates = 0,
    this.failed = 0,
    this.capability = IngestionCapability.active,
  });

  /// Messages whose transactions, balances or alerts were recorded.
  final int recorded;

  /// Messages kept verbatim with nothing derived — unrecognised templates, or
  /// senders that are not a known provider address.
  final int storedOnly;

  /// Messages already present, so nothing was written again.
  final int duplicates;

  /// Messages that could not be stored. These stay staged and are retried.
  final int failed;

  final IngestionCapability capability;

  int get processed => recorded + storedOnly + duplicates;

  bool get didAnything => processed > 0 || failed > 0;
}

/// Moves messages from the platform's staging queue into the database.
///
/// The platform receiver does as little as possible and stages what it got;
/// this runs later, when the app is open, and does the parsing and storing.
/// That split is what makes delivery survivable: Android can kill the process
/// mid-ingest and the only consequence is that a message is offered again.
class DrainStagedMessagesUseCase {
  DrainStagedMessagesUseCase({required this.gateway, required this.ingest});

  final SmsGateway gateway;
  final IngestMessageUseCase ingest;
  static const _uuid = Uuid();

  Future<DrainReport> call() async {
    final capability = await gateway.capability();
    if (!capability.canReceive) {
      return DrainReport(capability: capability);
    }

    final staged = await gateway.pendingMessages();
    if (staged.isEmpty) return DrainReport(capability: capability);

    var recorded = 0;
    var storedOnly = 0;
    var duplicates = 0;
    var failed = 0;
    final acknowledged = <String>[];

    for (final message in staged) {
      try {
        final report = await ingest(
          SmsMessage(
            id: _uuid.v4(),
            sender: message.sender,
            body: message.body,
            receivedAt: message.receivedAt,
            // Content-based, so the same SMS offered twice after a crash
            // resolves to the same row rather than a second one.
            fingerprint: NormalizationUtils.generateFingerprint(
              message.sender,
              message.receivedAt,
              message.body,
            ),
            createdAt: DateTime.now().toUtc(),
            source: MessageSource.automaticReceiver,
          ),
        );

        switch (report.outcome) {
          case IngestOutcome.recorded:
            recorded++;
          case IngestOutcome.storedOnly:
            storedOnly++;
          case IngestOutcome.duplicate:
            duplicates++;
          case IngestOutcome.refused:
            // Unreachable: these are receiver-delivered by construction. If it
            // ever happens, leave the message staged rather than silently
            // dropping it.
            failed++;
            continue;
        }

        acknowledged.add(message.stagingId);
      } on Object {
        // Deliberately broad: whatever went wrong, this message must stay
        // staged so the next drain retries it. One bad message must not stop
        // the others from being recorded.
        failed++;
      }
    }

    if (acknowledged.isNotEmpty) {
      await gateway.markImported(acknowledged);
    }

    return DrainReport(
      recorded: recorded,
      storedOnly: storedOnly,
      duplicates: duplicates,
      failed: failed,
      capability: capability,
    );
  }
}
