class User {
  const User({
    required this.id,
    required this.username,
    required this.email,
    this.firstName = '',
    this.lastName = '',
    this.photo,
    this.role = '',
  });

  final String id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;

  /// URL foto absolut dari backend, atau null kalau belum ada.
  final String? photo;
  final String role;

  factory User.fromJson(Map<String, dynamic> json) {
    final photo = (json['photo'] ?? '').toString().trim();

    return User(
      id: (json['id'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      photo: photo.isEmpty ? null : photo,
      role: (json['role'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'photo': photo,
        'role': role,
      };

  /// Nama lengkap; kalau first/last name kosong dipakai username.
  String get displayName {
    final full = '${firstName.trim()} ${lastName.trim()}'.trim();
    if (full.isNotEmpty) return full;
    return username.isNotEmpty ? username : 'User';
  }

  /// Nama singkat untuk sapaan ("Hi, ...").
  String get greetingName {
    if (firstName.trim().isNotEmpty) return firstName.trim();
    return username.isNotEmpty ? username : 'User';
  }

  /// Huruf pertama untuk avatar.
  String get initial => displayName.substring(0, 1).toUpperCase();

  /// True kalau user adalah admin.
  bool get isAdmin => role == 'admin';
}
