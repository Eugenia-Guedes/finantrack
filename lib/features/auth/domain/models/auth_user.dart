class AuthUser {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final bool isEmailVerified;

  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    required this.isEmailVerified,
  });

  String get displayName {
    if (fullName.trim().isNotEmpty) {
      return fullName.trim();
    }

    if (email.isNotEmpty) {
      return email.split('@').first;
    }

    return 'Usuário';
  }

  String get initials {
    final names = displayName
        .split(RegExp(r'\s+'))
        .where((name) => name.isNotEmpty)
        .toList();

    if (names.isEmpty) {
      return 'U';
    }

    if (names.length == 1) {
      return names.first[0].toUpperCase();
    }

    return '${names.first[0]}${names.last[0]}'.toUpperCase();
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthUser &&
            other.id == id &&
            other.email == email &&
            other.fullName == fullName &&
            other.avatarUrl == avatarUrl &&
            other.isEmailVerified == isEmailVerified;
  }

  @override
  int get hashCode =>
      Object.hash(id, email, fullName, avatarUrl, isEmailVerified);
}
