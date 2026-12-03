import '../../messages/domain/sms_message.dart';
import 'parser_result.dart';
import 'parsers/boa/boa_parser.dart';
import 'parsers/cbe/cbe_parser.dart';
import 'parsers/cbe_birr/cbe_birr_parser.dart';
import 'parsers/dashen/dashen_parser.dart';
import 'parsers/enat/enat_parser.dart';
import 'parsers/ethio_telecom/ethio_telecom_parser.dart';
import 'parsers/telebirr/telebirr_parser.dart';
import 'provider_directory.dart';

/// Routes a message to the parser for its provider, and records how
/// confidently that provider was established.
///
/// Routing is driven by the originating address first. Body wording is only
/// consulted when there is no usable address, and a result reached that way is
/// marked [ProviderConfidence.bodyHeuristic] so nothing downstream can mistake
/// it for a verified record.
class ParserRegistry {
  ParserRegistry({List<SmsParser>? customParsers}) {
    if (customParsers != null) {
      _parsers.addAll(customParsers);
    } else {
      _parsers.addAll([
        TelebirrParser(),
        CbeParser(),
        CbeBirrParser(),
        EthioTelecomParser(),
        BoaParser(),
        DashenParser(),
        EnatParser(),
      ]);
    }
  }

  final List<SmsParser> _parsers = [];

  /// List of currently registered parsers
  List<SmsParser> get parsers => List.unmodifiable(_parsers);

  /// Registers an additional or replacement parser
  void registerParser(SmsParser parser) {
    _parsers.removeWhere((p) => p.provider == parser.provider);
    _parsers.add(parser);
  }

  SmsParser? parserFor(ProviderType provider) {
    for (final parser in _parsers) {
      if (parser.provider == provider) return parser;
    }
    return null;
  }

  /// Locates a parser by asking each one whether it recognises the message.
  ///
  /// This is the unverified path: it can only ever be as reliable as the
  /// wording it inspects.
  SmsParser? findParser(SmsMessage message) {
    for (final parser in _parsers) {
      if (parser.canParse(message)) return parser;
    }
    return null;
  }

  /// Identifies the provider, parses, and stamps the result with its
  /// provenance.
  ///
  /// [trustedSenders] are the addresses the user has vouched for, mapped to
  /// their provider; they are treated exactly like built-in addresses.
  ParseResult parse(
    SmsMessage message, {
    Map<String, ProviderType> trustedSenders = const {},
  }) {
    final identification = ProviderDirectory.identify(
      message,
      userSenders: trustedSenders,
    );

    // A verified address decides the parser outright. Without this, a message
    // whose body merely mentions another provider could be routed by wording
    // instead of by who actually sent it. An unverified identification still
    // routes to that provider's parser so the message can be inspected; what
    // changes is the confidence recorded on the result, not the routing.
    SmsParser? parser;
    if (identification.provider != ProviderType.unknown) {
      parser = parserFor(identification.provider);
    }
    parser ??= findParser(message);

    if (parser == null) {
      return ParseResult.unrecognized(
        provider: identification.provider,
        parserVersion: 'none',
        warnings: [
          identification.confidence == ProviderConfidence.none
              ? 'No provider could be identified from the sender or the message.'
              : 'No parser is registered for ${identification.provider.name}.',
        ],
      ).withProvenance(
        source: message.source,
        providerConfidence: identification.confidence,
      );
    }

    final ParseResult result;
    try {
      result = parser.parse(message);
    } catch (e, stack) {
      return ParseResult.failed(
        provider: parser.provider,
        parserVersion: parser.version,
        error: 'Parsing exception: $e\n$stack',
      ).withProvenance(
        source: message.source,
        providerConfidence: identification.confidence,
      );
    }

    return result.withProvenance(
      source: message.source,
      providerConfidence: identification.confidence,
    );
  }
}
