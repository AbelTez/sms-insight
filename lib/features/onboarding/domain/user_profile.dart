/// Who is using the app.
class UserProfile {
  const UserProfile({required this.name, this.primaryPhone});

  final String name;

  /// The user's own number, where they gave one.
  final String? primaryPhone;

  /// What the dashboard greets them with.
  String get greetingName => name.trim().split(RegExp(r'\s+')).first;
}
