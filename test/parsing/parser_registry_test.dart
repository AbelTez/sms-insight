import 'package:flutter_test/flutter_test.dart';
import 'package:sms_insight/features/messages/domain/sms_message.dart';
import 'package:sms_insight/features/parsing/domain/parser_registry.dart';
import 'package:sms_insight/features/parsing/domain/parser_result.dart';

void main() {
  late ParserRegistry registry;

  setUp(() {
    registry = ParserRegistry();
  });

  group('ParserRegistry', () {
    test('registers a parser for every supported provider', () {
      final providers = registry.parsers.map((p) => p.provider).toList();
      expect(providers, contains(ProviderType.telebirr));
      expect(providers, contains(ProviderType.cbe));
      expect(providers, contains(ProviderType.ethioTelecom));
      expect(providers, contains(ProviderType.boa));
      // Asserted against the enum rather than a number, so adding a provider
      // without its parser fails here instead of silently going unparsed.
      expect(
        providers.toSet(),
        ProviderType.values.toSet()..remove(ProviderType.unknown),
      );
    });

    test('routes telebirr message correctly', () {
      final msg = SmsMessage(
        id: '1',
        sender: 'telebirr',
        body: 'You have received ETB 500.00 from ABEBE KEBEDE (2519****1234) on 2026-11-20 14:30:15. Transaction number: TB123456789. Your current balance is ETB 1,250.50.',
        receivedAt: DateTime.now(),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );

      final result = registry.parse(msg);
      expect(result.status, ParseStatus.parsed);
      expect(result.provider, ProviderType.telebirr);
      expect(result.transaction?.amountMinor, 50000);
    });

    test('routes CBE message correctly', () {
      final msg = SmsMessage(
        id: '2',
        sender: 'CBE',
        body: 'Dear Customer, your CBE Account 1000****1234 has been credited with ETB 2,500.00 on 22/11/2026 at 11:20:45 by ABEBE BIKILA. Ref: FT26326ABC12. Your current balance is ETB 15,450.75.',
        receivedAt: DateTime.now(),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );

      final result = registry.parse(msg);
      expect(result.status, ParseStatus.parsed);
      expect(result.provider, ProviderType.cbe);
      expect(result.transaction?.amountMinor, 250000);
    });

    test('routes Ethio Telecom message correctly', () {
      final msg = SmsMessage(
        id: '3',
        sender: 'EthioTelecom',
        body: 'Dear customer, your remaining package balance is: 1,229 MB valid until 2026-11-25 23:59:59; 45 MIN valid until 2026-11-25 23:59:59; 30 SMS valid until 2026-11-25 23:59:59.',
        receivedAt: DateTime.now(),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );

      final result = registry.parse(msg);
      expect(result.status, ParseStatus.parsed);
      expect(result.provider, ProviderType.ethioTelecom);
      expect(result.packages.length, 3);
    });

    test('returns unrecognized for unknown sender/format', () {
      final msg = SmsMessage(
        id: '4',
        sender: 'UnknownPromo',
        body: 'Buy 1 get 1 free today at supermarket!',
        receivedAt: DateTime.now(),
        fingerprint: 'fp',
        createdAt: DateTime.now(),
      );

      final result = registry.parse(msg);
      expect(result.status, ParseStatus.unrecognized);
      expect(result.provider, ProviderType.unknown);
    });
  });
}
