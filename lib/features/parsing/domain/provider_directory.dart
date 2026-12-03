import '../../messages/domain/sms_message.dart';
import 'parser_result.dart';

/// How confidently the provider behind a message was established.
enum ProviderConfidence {
  /// The originating address matched a known provider address. This is the
  /// only identification the app treats as authoritative.
  verifiedSender,

  /// No usable sender address, so the provider was guessed from wording in
  /// the body. Good enough to show someone what a message appears to say;
  /// never good enough to record.
  bodyHeuristic,

  /// Neither the address nor the body identified a provider.
  none,
}

/// What an address looks like, used to warn about trusting a risky one.
enum SenderAddressKind {
  /// Three to six digits: how providers normally send.
  shortCode,

  /// Letters, so a registered sender ID rather than a subscriber number.
  alphanumericId,

  /// Long enough to be somebody's phone. Trusting one of these means every
  /// message from that number is believed, so it is worth a warning.
  personalNumber,

  /// Nothing usable.
  invalid,
}

/// The outcome of identifying a message's provider.
class ProviderIdentification {
  const ProviderIdentification(this.provider, this.confidence);

  static const unidentified = ProviderIdentification(
    ProviderType.unknown,
    ProviderConfidence.none,
  );

  final ProviderType provider;
  final ProviderConfidence confidence;

  bool get isVerified => confidence == ProviderConfidence.verifiedSender;
}

/// The addresses each supported provider actually sends from.
///
/// Identification is an allowlist of originating addresses, not a search for
/// the provider's name in the text: any message can contain the word "CBE",
/// so matching on wording would let anyone fabricate a bank record. The
/// allowlist is also why a provider can be added without touching parsers.
abstract final class ProviderDirectory {
  const ProviderDirectory._();

  /// Known short codes and alphanumeric sender IDs, already normalised.
  ///
  /// Entries must be confirmed against real messages before being added;
  /// a wrong entry here makes untrustworthy data look trustworthy.
  static const Map<ProviderType, Set<String>> senderAddresses = {
    ProviderType.cbe: {'cbe', 'commercialbankofethiopia'},
    ProviderType.cbeBirr: {'cbebirr', 'cbe-birr', 'cbebirrr'},
    ProviderType.telebirr: {'telebirr', '127'},
    ProviderType.ethioTelecom: {'ethiotelecom', 'ethiotel', '994', '804'},
    // Bank of Abyssinia. Its short code is not confirmed here, so if messages
    // arrive from a different address the user adds it in settings, where
    // discovered senders are listed.
    ProviderType.boa: {'boa', 'abyssinia', 'bankofabyssinia', '8397'},
    ProviderType.dashen: {'dashen', 'dashenbank', 'dashensc', '6333'},
    ProviderType.enat: {'enat', 'enatbank'},
  };

  /// Wording that suggests a provider when no sender address is available.
  /// Used only for the manual-inspection path.
  static const Map<ProviderType, Set<String>> bodyHints = {
    ProviderType.cbe: {
      'commercial bank of ethiopia',
      'banking with cbe',
      'cbe account',
    },
    ProviderType.cbeBirr: {'cbebirr', 'cbe birr', 'የcbe birr'},
    ProviderType.telebirr: {'telebirr', 'e-money account'},
    ProviderType.ethioTelecom: {'ethio telecom', 'package balance', 'ethiotelecom'},
    ProviderType.boa: {'bank of abyssinia', 'bankofabyssinia.com', 'boa mobile banking'},
    ProviderType.dashen: {'dashen bank', 'dashenbanksc.com', 'dashensuperapp'},
    ProviderType.enat: {'man ende enat', 'enat bank'},
  };

  /// Strips punctuation, spacing and the Ethiopian country code so that
  /// "+251 127", "251127" and "127" are recognised as the same address.
  static String normalizeSender(String? sender) {
    if (sender == null) return '';
    final trimmed = sender.toLowerCase().trim();
    final compact = trimmed.replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (compact.length > 3 && compact.startsWith('251')) {
      return compact.substring(3);
    }
    // A local-format number written with a trunk zero is the same address.
    if (compact.length > 3 && compact.startsWith('0')) {
      return compact.substring(1);
    }
    return compact;
  }

  /// Identifies the provider behind a message.
  ///
  /// [userSenders] maps normalised addresses the user has vouched for to their
  /// provider, and is consulted before the built-in list: the built-in list
  /// cannot know every short code a provider uses, and the user does know
  /// which address their own bank writes from. A user-added address is as
  /// verified as a built-in one, because both are claims about who sent the
  /// message rather than guesses from its wording.
  /// Describes an address, so the user can be told when trusting one is
  /// riskier than usual.
  ///
  /// This is advice, not enforcement: some institutions really do send from
  /// long numbers, and refusing them outright would simply be wrong.
  static SenderAddressKind classify(String? address) {
    final normalized = normalizeSender(address);
    if (normalized.isEmpty) return SenderAddressKind.invalid;
    if (RegExp(r'[a-z]').hasMatch(normalized)) {
      return SenderAddressKind.alphanumericId;
    }
    if (normalized.length <= 6) return SenderAddressKind.shortCode;
    return SenderAddressKind.personalNumber;
  }

  static ProviderIdentification identify(
    SmsMessage message, {
    Map<String, ProviderType> userSenders = const {},
  }) {
    final sender = normalizeSender(message.sender);
    if (sender.isNotEmpty) {
      final userProvider = userSenders[sender];
      if (userProvider != null) {
        return ProviderIdentification(userProvider, ProviderConfidence.verifiedSender);
      }
      for (final entry in senderAddresses.entries) {
        if (entry.value.contains(sender)) {
          return ProviderIdentification(entry.key, ProviderConfidence.verifiedSender);
        }
      }
    }

    final body = message.body.toLowerCase();
    for (final entry in bodyHints.entries) {
      if (entry.value.any(body.contains)) {
        return ProviderIdentification(entry.key, ProviderConfidence.bodyHeuristic);
      }
    }

    return ProviderIdentification.unidentified;
  }
}
