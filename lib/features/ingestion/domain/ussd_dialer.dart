/// What happened when a code was dialled.
enum UssdDialResult {
  /// Handed to the dialer. The provider replies by SMS, which arrives
  /// through the ordinary receiver and is parsed like any other message.
  dialled('Asked your provider for an update'),

  /// The user has not granted permission to place the call.
  permissionRequired('Permission needed to dial'),

  /// This device cannot do it.
  unsupported('Not available on this device'),

  /// The dial failed.
  failed('Could not dial');

  const UssdDialResult(this.label);

  final String label;
}

/// Dials a service code such as *804#.
///
/// Deliberately fire-and-forget: the reply is not captured here. Ethio
/// Telecom answers a balance enquiry with an SMS, so the response arrives
/// through the receiver already in place, from a verified address, and is
/// parsed and stored like any other message. Reading the USSD dialog's own
/// text would be a second, untrusted path to the same data.
abstract interface class UssdDialer {
  Future<UssdDialResult> dial(String code);
}
