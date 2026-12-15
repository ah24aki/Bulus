class User {
  final int id;
  final String fullName;
  final String username;
  final String email;

  User({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      fullName: json['fullName'],
      username: json['username'],
      email: json['email'],
    );
  }
}