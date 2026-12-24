import '../entities/vault_user.dart';

/// Contract for authentication, session management, and user profile operations.
///
/// Decoupling the UI and Riverpod providers from Supabase enables clean testing
/// with in-memory fakes while running against a 100% real Supabase backend in production.
abstract class AuthRepository {
  bool get isBackendConfigured;

  Stream<VaultUser?> get authStateChanges;

  Future<VaultUser?> restoreSessionOnStartup();

  Future<VaultUser?> getCurrentUser();

  Future<bool> getRememberSession();

  Future<void> setRememberSession(bool value);

  Future<bool> hasSeenOnboarding();

  Future<void> markOnboardingSeen();

  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? fullName,
  });

  Future<VaultUser> signIn({
    required String email,
    required String password,
    required bool rememberSession,
  });

  Future<void> resendConfirmationEmail({required String email});

  Future<VaultUser?> checkVerificationStatus({required String email});

  Future<void> sendPasswordResetEmail({required String email});

  Future<VaultUser> refreshUserProfile();

  Future<VaultUser> updateProfile({
    required String fullName,
    required String displayTitle,
    required String phone,
  });

  Future<void> signOut();

  /// Re-subscribes to the Supabase auth stream after runtime config changes.
  void rebindBackend() {}

  void dispose();
}
