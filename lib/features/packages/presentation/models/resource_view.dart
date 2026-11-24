/// The telecom resource types the design renders, each with its own card.
enum ResourceKind {
  internet('Internet'),
  voice('Voice'),
  sms('SMS'),
  nightData('Night data'),

  /// Anything measured in something else, such as a Birr-denominated bonus
  /// fund. Kept visible rather than dropped: it is a real reported balance.
  other('Other');

  const ResourceKind(this.label);

  final String label;
}

/// One reading of a resource, as reported by a single message.
class ResourceObservation {
  const ResourceObservation({required this.observedAt, required this.remaining});

  final DateTime observedAt;
  final double remaining;
}

/// A telecom resource balance as the UI needs it.
class ResourceView {
  const ResourceView({
    required this.id,
    required this.kind,
    required this.remaining,
    required this.unit,
    required this.observedAt,
    this.name,
    this.total,
    this.expiresAt,
    this.history = const [],
    this.sourceSms,
  });

  final String id;
  final ResourceKind kind;
  final double remaining;
  final String unit;
  final DateTime observedAt;

  /// Package name, only when the message identified one reliably.
  final String? name;

  /// The bundle size this balance came out of.
  ///
  /// Usually unknown: balance messages state what is left, not what the bundle
  /// started with, so this is only set when a purchase message said so. The
  /// progress rings need it as a denominator and must degrade without it
  /// rather than guess a total.
  final double? total;

  final DateTime? expiresAt;

  /// The message this balance was read from, shown on demand so the figure
  /// can be checked against its source.
  final String? sourceSms;

  /// Past readings, newest first. Every entry came from a message; nothing
  /// here is interpolated, because the app cannot see usage between reports.
  final List<ResourceObservation> history;

  /// Fraction remaining, or null when the bundle size is unknown.
  double? get fraction {
    final size = total;
    if (size == null || size <= 0) return null;
    return (remaining / size).clamp(0.0, 1.0);
  }
}
