import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/message_source.dart';
import 'package:sms_insight/features/parsing/domain/parser_registry.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';
import 'package:sms_insight/features/parsing/domain/provider_directory.dart';

void main() {
  SmsMessage message({
    String? sender,
    required String body,
    MessageSource source = MessageSource.automaticReceiver,
  }) {
    final now = DateTime(2026, 11, 23, 9, 42);
    return SmsMessage(
      id: 'm',
      sender: sender,
      body: body,
      receivedAt: now,
      fingerprint: 'f',
      createdAt: now,
      source: source,
    );
  }

  // Ends with the provider's own sign-off, as real messages do, so the body
  // can at least be attributed when there is no sender address to verify.
  const telebirrIncoming =
      'You have received ETB 500.00 from ABEBE KEBEDE (2519****1234) on '
      '2026-11-20 14:30:15. Transaction number: TB123456789. Your current '
      'E-Money Account balance is ETB 1,250.50. Thank you for using telebirr.';

  const ethioBalance =
      'Dear customer, your remaining package balance is: 1,229 MB valid until '
      '2026-11-25 23:59:59; 45 MIN valid until 2026-11-25 23:59:59.';

  group('ProviderDirectory', () {
    test('verifies known sender addresses', () {
      expect(
        ProviderDirectory.identify(message(sender: 'CBE', body: 'x')).confidence,
        ProviderConfidence.verifiedSender,
      );
      expect(
        ProviderDirectory.identify(message(sender: '127', body: 'x')).provider,
        ProviderType.telebirr,
      );
      expect(
        ProviderDirectory.identify(message(sender: 'EthioTelecom', body: 'x')).provider,
        ProviderType.ethioTelecom,
      );
    });

    test('normalises formatting and the country code', () {
      for (final sender in ['+251 127', '251127', '127', ' 127 ']) {
        final identification = ProviderDirectory.identify(message(sender: sender, body: 'x'));
        expect(identification.provider, ProviderType.telebirr, reason: sender);
        expect(identification.isVerified, isTrue, reason: sender);
      }
    });

    test('does not verify a provider just because the body names one', () {
      // The body reads exactly like a bank message, but it did not come from
      // the bank's address, so it must not be treated as verified.
      final identification = ProviderDirectory.identify(
        message(
          sender: '5551234',
          body: 'Dear Customer your Account 1****6789 has been Credited with '
              'ETB 99,000.00. Thank you for Banking with CBE!',
        ),
      );

      expect(identification.provider, ProviderType.cbe);
      expect(identification.confidence, ProviderConfidence.bodyHeuristic);
      expect(identification.isVerified, isFalse);
    });

    test('identifies nothing when neither the sender nor the body says', () {
      final identification = ProviderDirectory.identify(
        message(sender: '8994', body: 'Win big with the lucky draw! Dial *8994#'),
      );

      expect(identification.provider, ProviderType.unknown);
      expect(identification.confidence, ProviderConfidence.none);
    });
  });

  group('classifying an address', () {
    test('tells provider short codes from personal numbers', () {
      expect(ProviderDirectory.classify('127'), SenderAddressKind.shortCode);
      expect(ProviderDirectory.classify('994'), SenderAddressKind.shortCode);
      expect(ProviderDirectory.classify('+251 994'), SenderAddressKind.shortCode);
      expect(ProviderDirectory.classify('CBE'), SenderAddressKind.alphanumericId);
      expect(
        ProviderDirectory.classify('+251911223344'),
        SenderAddressKind.personalNumber,
      );
      expect(ProviderDirectory.classify('0911223344'), SenderAddressKind.personalNumber);
      expect(ProviderDirectory.classify('  +  '), SenderAddressKind.invalid);
      expect(ProviderDirectory.classify(null), SenderAddressKind.invalid);
    });
  });

  group('ParserRegistry provenance', () {
    final registry = ParserRegistry();

    test('a received message from a verified address may be recorded', () {
      final result = registry.parse(
        message(sender: '127', body: telebirrIncoming),
      );

      expect(result.status, ParseStatus.parsed);
      expect(result.providerConfidence, ProviderConfidence.verifiedSender);
      expect(result.isProvenanceTrusted, isTrue);
      expect(result.mayEnterAnalytics, isTrue);
    });

    test('a pasted message may never be recorded, however well it parses', () {
      final result = registry.parse(
        message(body: telebirrIncoming, source: MessageSource.manualImport),
      );

      // It still parses, so it can be shown to the user.
      expect(result.status, ParseStatus.parsed);
      expect(result.transaction, isNotNull);
      // But it has no provenance, so it stays out of history and totals.
      expect(result.mayEnterAnalytics, isFalse);
    });

    test('a pasted message carrying a provider name is still not recordable', () {
      // Someone could paste text that claims to be from a bank, or edit a
      // genuine message's figures before pasting it.
      final result = registry.parse(
        message(
          sender: 'CBE',
          body: telebirrIncoming,
          source: MessageSource.manualImport,
        ),
      );

      expect(result.mayEnterAnalytics, isFalse);
    });

    test('a shared message is not recordable either', () {
      final result = registry.parse(
        message(body: telebirrIncoming, source: MessageSource.sharedIntent),
      );

      expect(result.mayEnterAnalytics, isFalse);
    });

    test('the verified sender decides the parser, not the wording', () {
      // Body mentions telebirr, but Ethio Telecom sent it.
      final result = registry.parse(
        message(sender: '994', body: '$ethioBalance Paid via telebirr.'),
      );

      expect(result.provider, ProviderType.ethioTelecom);
      expect(result.packages, isNotEmpty);
      expect(result.mayEnterAnalytics, isTrue);
    });

    test('a body with no provider marker is not attributed to anyone', () {
      // Nothing in this text says who sent it, so guessing a provider would
      // be inventing provenance.
      final result = registry.parse(
        message(
          body: 'You have received ETB 500.00 from ABEBE KEBEDE on '
              '2026-11-20 14:30:15. Transaction number: TB123456789.',
          source: MessageSource.manualImport,
        ),
      );

      expect(result.provider, ProviderType.unknown);
      expect(result.status, ParseStatus.unrecognized);
      expect(result.mayEnterAnalytics, isFalse);
    });

    test('an unidentified message is unrecognized and untrusted', () {
      final result = registry.parse(
        message(sender: '8994', body: 'Win big with the lucky draw!'),
      );

      expect(result.status, ParseStatus.unrecognized);
      expect(result.provider, ProviderType.unknown);
      expect(result.mayEnterAnalytics, isFalse);
      expect(result.warnings, isNotEmpty);
    });
  });

  group('ParseResult defaults', () {
    test('an untold origin is treated as untrusted', () {
      final result = ParseResult(
        status: ParseStatus.parsed,
        provider: ProviderType.cbe,
        category: MessageCategory.financial,
        messageType: MessageType.moneyReceived,
        parserVersion: '1',
        parsedAt: DateTime(2026, 11, 23),
      );

      expect(result.source, MessageSource.manualImport);
      expect(result.providerConfidence, ProviderConfidence.none);
      expect(result.mayEnterAnalytics, isFalse);
    });
  });
}
