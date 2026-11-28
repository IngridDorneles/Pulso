class UserModel {
  const UserModel({
    required this.name,
    required this.ra,
    required this.email,
    required this.passwordHash,
  });

  final String name;
  final String ra;
  final String email;
  final String passwordHash;

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? name : parts.first;
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'ra': ra,
        'email': email,
        'passwordHash': passwordHash,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        name: map['name'] as String? ?? '',
        ra: map['ra'] as String? ?? '',
        email: map['email'] as String? ?? '',
        passwordHash: map['passwordHash'] as String? ?? '',
      );
}
