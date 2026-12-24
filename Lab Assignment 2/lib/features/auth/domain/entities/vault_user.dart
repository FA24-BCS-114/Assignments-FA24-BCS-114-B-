/// Domain entity representing an authenticated VaultID 114 user and profile.
class VaultUser {
  const VaultUser({
    required this.id,
    required this.email,
    required this.createdAt,
    this.fullName = '',
    this.displayTitle = 'Private Vault Member',
    this.phone = '',
    this.emailConfirmedAt,
    this.lastSignInAt,
    this.updatedAt,
    this.authProvider = 'email',
  });

  final String id;
  final String email;
  final String fullName;
  final String displayTitle;
  final String phone;
  final DateTime? emailConfirmedAt;
  final DateTime createdAt;
  final DateTime? lastSignInAt;
  final DateTime? updatedAt;
  final String authProvider;

  bool get isEmailVerified => emailConfirmedAt != null;

  /// Returns the user's full name if provided, otherwise a formatted email handle.
  String get displayName {
    final trimmed = fullName.trim();
    if (trimmed.isNotEmpty) return trimmed;
    final localPart = email.split('@').first;
    if (localPart.isEmpty) return 'Vault Member';
    final segments = localPart
        .split(RegExp(r'[._\-]+'))
        .where((s) => s.isNotEmpty)
        .map((s) => s[0].toUpperCase() + s.substring(1).toLowerCase())
        .toList();
    return segments.isEmpty ? 'Vault Member' : segments.join(' ');
  }

  /// Two-character monogram for profile avatars.
  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'VI';
    if (parts.length == 1) {
      final word = parts.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word.toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  VaultUser copyWith({
    String? id,
    String? email,
    String? fullName,
    String? displayTitle,
    String? phone,
    DateTime? emailConfirmedAt,
    DateTime? createdAt,
    DateTime? lastSignInAt,
    DateTime? updatedAt,
    String? authProvider,
  }) {
    return VaultUser(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      displayTitle: displayTitle ?? this.displayTitle,
      phone: phone ?? this.phone,
      emailConfirmedAt: emailConfirmedAt ?? this.emailConfirmedAt,
      createdAt: createdAt ?? this.createdAt,
      lastSignInAt: lastSignInAt ?? this.lastSignInAt,
      updatedAt: updatedAt ?? this.updatedAt,
      authProvider: authProvider ?? this.authProvider,
    );
  }
}

/// Result returned after registering a new user account.
class SignUpOutcome {
  const SignUpOutcome({
    required this.email,
    required this.requiresEmailConfirmation,
    required this.message,
    this.user,
  });

  final String email;
  final bool requiresEmailConfirmation;
  final String message;
  final VaultUser? user;
}

/// Clean domain-level authentication exception mapped from backend errors.
class VaultAuthException implements Exception {
  const VaultAuthException(
    this.message, {
    this.code,
    this.isEmailUnconfirmed = false,
    this.isDuplicateEmail = false,
  });

  final String message;
  final String? code;
  final bool isEmailUnconfirmed;
  final bool isDuplicateEmail;

  @override
  String toString() => message;
}
