class UserProfile {
  final String email;
  final String username;
  final String? avatar;

  UserProfile({
    required this.email,
    required this.username,
    this.avatar,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    email:    json['email'] ?? '',
    username: json['username'] ?? 'User',
    avatar:   json['avatar'],
  );

  String get initials => username.isNotEmpty
      ? username[0].toUpperCase()
      : email[0].toUpperCase();
}