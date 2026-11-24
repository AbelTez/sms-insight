/// A message the platform receiver has taken in but Flutter has not yet
/// recorded.
///
/// [stagingId] belongs to the platform's queue, not to the app's database. It
/// exists so a message can be acknowledged only after it is safely stored.
class StagedMessage {
  const StagedMessage({
    required this.stagingId,
    required this.body,
    required this.receivedAt,
    this.sender,
  });

  final String stagingId;
  final String body;
  final DateTime receivedAt;

  /// The originating address, as the platform reported it. This is the only
  /// evidence of who sent the message, and the whole reason received messages
  /// can be trusted when pasted text cannot.
  final String? sender;
}

/// Whether the device can currently hand the app received messages.
enum IngestionCapability {
  /// The receiver is registered and permitted; messages will arrive.
  active('Receiving messages'),

  /// The platform supports it, but the user has not granted permission.
  permissionRequired('Permission needed'),

  /// The user denied permission and asked not to be asked again.
  permissionPermanentlyDenied('Permission denied'),

  /// This platform cannot receive messages at all.
  unsupported('Not available on this device');

  const IngestionCapability(this.label);

  final String label;

  bool get canReceive => this == IngestionCapability.active;
}

/// The boundary to the platform's SMS receiver.
///
/// Declared in the domain so the ingestion rules can be tested without a
/// device, and so nothing above this line depends on method channels.
abstract interface class SmsGateway {
  Future<IngestionCapability> capability();

  /// Asks the user for permission, returning the capability afterwards.
  Future<IngestionCapability> requestPermission();

  /// Messages staged by the receiver, oldest first.
  Future<List<StagedMessage>> pendingMessages();

  /// Acknowledges messages, allowing the platform to drop them.
  ///
  /// Called only after the messages are durably stored, so a crash between
  /// receiving and storing loses nothing: the message is simply offered again.
  Future<void> markImported(List<String> stagingIds);
}
