import '../../messages/domain/sms_message.dart';
import 'parser_result.dart';
import 'parsers/cbe/cbe_parser.dart';
import 'parsers/telebirr/telebirr_parser.dart';
import 'parsers/ethio_telecom/ethio_telecom_parser.dart';

/// Central registry responsible for routing messages to appropriate provider parsers.
class ParserRegistry {
  final List<SmsParser> _parsers = [];

  ParserRegistry({List<SmsParser>? customParsers}) {
    if (customParsers != null) {
      _parsers.addAll(customParsers);
    } else {
      // Default initial supported providers
      _parsers.addAll([
        TelebirrParser(),
        CbeParser(),
        EthioTelecomParser(),
      ]);
    }
  }

  /// List of currently registered parsers
  List<SmsParser> get parsers => List.unmodifiable(_parsers);

  /// Registers an additional or replacement parser
  void registerParser(SmsParser parser) {
    _parsers.removeWhere((p) => p.provider == parser.provider);
    _parsers.add(parser);
  }

  /// Locates the appropriate parser for a given SMS message
  SmsParser? findParser(SmsMessage message) {
    for (final parser in _parsers) {
      if (parser.canParse(message)) {
        return parser;
      }
    }
    return null;
  }

  /// Routes and parses the message through the matching provider parser
  ParseResult parse(SmsMessage message) {
    final parser = findParser(message);
    if (parser == null) {
      return ParseResult.unrecognized(
        provider: ProviderType.unknown,
        parserVersion: 'none',
        warnings: ['No matching provider parser found for sender: ${message.sender}'],
      );
    }

    try {
      return parser.parse(message);
    } catch (e, stack) {
      return ParseResult.failed(
        provider: parser.provider,
        parserVersion: parser.version,
        error: 'Parsing exception: $e\n$stack',
      );
    }
  }
}
