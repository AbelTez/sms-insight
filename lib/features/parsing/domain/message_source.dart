/// How a message entered the app.
///
/// This is the basis of trust. Only a message delivered by the platform SMS
/// receiver carries sender metadata the app did not invent, so only that
/// source can feed history and analytics. Anything a person pasted or shared
/// is content without provenance: useful to inspect, never a record.
enum MessageSource {
  /// Delivered by the Android SMS receiver, with the originating address
  /// supplied by the platform.
  automaticReceiver('Received automatically'),

  /// Pasted into the app by the user. The text may be genuine, edited,
  /// truncated or fabricated, and carries no sender address.
  manualImport('Pasted by hand'),

  /// Shared into the app from another application. The body usually survives
  /// intact but the originating address does not come with it.
  sharedIntent('Shared from another app');

  const MessageSource(this.label);

  final String label;

  /// Whether records derived from this source may be stored as history and
  /// counted in totals.
  bool get isTrustedForAnalytics => this == MessageSource.automaticReceiver;
}
