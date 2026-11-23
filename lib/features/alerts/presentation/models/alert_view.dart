/// Alert severity. Each level is paired with its own icon and text label in
/// the UI, so severity never depends on colour alone.
enum AlertSeverity {
  critical('Critical'),
  warning('Warning'),
  info('Info');

  const AlertSeverity(this.label);

  final String label;
}

class AlertView {
  const AlertView({
    required this.id,
    required this.title,
    required this.body,
    required this.severity,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String title;
  final String body;
  final AlertSeverity severity;
  final DateTime createdAt;
  final bool isRead;

  AlertView copyWith({bool? isRead}) {
    return AlertView(
      id: id,
      title: title,
      body: body,
      severity: severity,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
