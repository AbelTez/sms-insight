/// The telecom resource types the design renders, each with its own card.
enum ResourceKind {
  internet('Internet'),
  voice('Voice'),
  sms('SMS'),
  nightData('Night data');

  const ResourceKind(this.label);

  final String label;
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

  /// Fraction remaining, or null when the bundle size is unknown.
  double? get fraction {
    final size = total;
    if (size == null || size <= 0) return null;
    return (remaining / size).clamp(0.0, 1.0);
  }
}
