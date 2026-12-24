import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/supabase_config.dart';
import '../../data/repositories/supabase_auth_repository.dart';
import '../../domain/entities/vault_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Tracks active Supabase connection state (from --dart-define or local override).
class SupabaseConnectionNotifier extends StateNotifier<SupabaseConnectionInfo> {
  SupabaseConnectionNotifier(super.initial);

  Future<SupabaseConnectionInfo> saveAndConnect({
    required String url,
    required String anonKey,
  }) async {
    final info = await SupabaseConfig.saveAndConnect(
      url: url,
      anonKey: anonKey,
    );
    state = info;
    return info;
  }

  Future<SupabaseConnectionInfo> clearLocalOverride() async {
    final info = await SupabaseConfig.clearLocalOverride();
    state = info;
    return info;
  }

  void syncFromConfig() {
    state = SupabaseConfig.current;
  }
}

final supabaseConnectionProvider = StateNotifierProvider<
    SupabaseConnectionNotifier, SupabaseConnectionInfo>(
  (ref) => SupabaseConnectionNotifier(SupabaseConfig.current),
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repo = SupabaseAuthRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

enum VaultAuthStatus {
  unknown,
  authenticated,
  unauthenticated,
}

/// Immutable Riverpod state driving authentication, session protection, & profile updates.
class VaultAuthState {
  const VaultAuthState({
    this.status = VaultAuthStatus.unknown,
    this.user,
    this.isLoading = false,
    this.isProfileSaving = false,
    this.rememberSession = true,
    this.hasSeenOnboarding = false,
    this.pendingVerificationEmail,
    this.errorMessage,
    this.successMessage,
  });

  final VaultAuthStatus status;
  final VaultUser? user;
  final bool isLoading;
  final bool isProfileSaving;
  final bool rememberSession;
  final bool hasSeenOnboarding;
  final String? pendingVerificationEmail;
  final String? errorMessage;
  final String? successMessage;

  bool get isAuthenticated =>
      status == VaultAuthStatus.authenticated && user != null;

  VaultAuthState copyWith({
    VaultAuthStatus? status,
    VaultUser? user,
    bool clearUser = false,
    bool? isLoading,
    bool? isProfileSaving,
    bool? rememberSession,
    bool? hasSeenOnboarding,
    String? pendingVerificationEmail,
    bool clearPendingEmail = false,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return VaultAuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      isProfileSaving: isProfileSaving ?? this.isProfileSaving,
      rememberSession: rememberSession ?? this.rememberSession,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      pendingVerificationEmail: clearPendingEmail
          ? null
          : (pendingVerificationEmail ?? this.pendingVerificationEmail),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }
}

/// Coordinates all authentication workflows and reactive session protection.
class AuthController extends StateNotifier<VaultAuthState> {
  AuthController(this._repository) : super(const VaultAuthState()) {
    _authSub = _repository.authStateChanges.listen((user) {
      if (!mounted) return;
      if (user != null) {
        state = state.copyWith(
          status: VaultAuthStatus.authenticated,
          user: user,
          clearPendingEmail: true,
        );
      } else if (state.status == VaultAuthStatus.authenticated) {
        state = state.copyWith(
          status: VaultAuthStatus.unauthenticated,
          clearUser: true,
        );
      }
    });
  }

  final AuthRepository _repository;
  StreamSubscription<VaultUser?>? _authSub;

  bool get isBackendConfigured => _repository.isBackendConfigured;

  /// Rebinds the repository stream after runtime Supabase connection changes.
  void onBackendReconfigured() {
    _repository.rebindBackend();
  }

  /// Restores user session on app launch while respecting the Remember Session flag.
  Future<void> bootstrapSession() async {
    final remember = await _repository.getRememberSession();
    final seenOnboarding = await _repository.hasSeenOnboarding();
    final restoredUser = await _repository.restoreSessionOnStartup();

    if (!mounted) return;
    if (restoredUser != null) {
      state = state.copyWith(
        status: VaultAuthStatus.authenticated,
        user: restoredUser,
        rememberSession: remember,
        hasSeenOnboarding: seenOnboarding,
        clearError: true,
      );
    } else {
      state = state.copyWith(
        status: VaultAuthStatus.unauthenticated,
        clearUser: true,
        rememberSession: remember,
        hasSeenOnboarding: seenOnboarding,
        clearError: true,
      );
    }
  }

  Future<void> markOnboardingSeen() async {
    await _repository.markOnboardingSeen();
    if (mounted) {
      state = state.copyWith(hasSeenOnboarding: true);
    }
  }

  Future<void> setRememberSession(bool value) async {
    await _repository.setRememberSession(value);
    if (mounted) {
      state = state.copyWith(rememberSession: value);
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }

  Future<SignUpOutcome?> register({
    required String email,
    required String password,
    String? fullName,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      final outcome = await _repository.signUp(
        email: email,
        password: password,
        fullName: fullName,
      );
      if (!mounted) return outcome;

      if (!outcome.requiresEmailConfirmation && outcome.user != null) {
        state = state.copyWith(
          isLoading: false,
          status: VaultAuthStatus.authenticated,
          user: outcome.user,
          clearPendingEmail: true,
          successMessage: outcome.message,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          status: VaultAuthStatus.unauthenticated,
          pendingVerificationEmail: outcome.email,
          successMessage: outcome.message,
        );
      }
      return outcome;
    } on VaultAuthException catch (error) {
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error.message,
        );
      }
      return null;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    required bool rememberSession,
  }) async {
    state = state.copyWith(
      isLoading: true,
      rememberSession: rememberSession,
      clearError: true,
      clearSuccess: true,
    );
    try {
      final user = await _repository.signIn(
        email: email,
        password: password,
        rememberSession: rememberSession,
      );
      if (!mounted) return true;
      state = state.copyWith(
        isLoading: false,
        status: VaultAuthStatus.authenticated,
        user: user,
        clearPendingEmail: true,
        successMessage: 'Welcome back, ${user.displayName}.',
      );
      return true;
    } on VaultAuthException catch (error) {
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          pendingVerificationEmail:
              error.isEmailUnconfirmed ? email.trim().toLowerCase() : null,
          errorMessage: error.message,
        );
      }
      return false;
    }
  }

  Future<bool> resendConfirmationEmail(String email) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      await _repository.resendConfirmationEmail(email: email);
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          successMessage: 'A fresh confirmation email has been sent to $email.',
        );
      }
      return true;
    } on VaultAuthException catch (error) {
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error.message,
        );
      }
      return false;
    }
  }

  Future<bool> checkVerificationStatus(String email) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      final verifiedUser =
          await _repository.checkVerificationStatus(email: email);
      if (!mounted) return verifiedUser != null;

      if (verifiedUser != null) {
        state = state.copyWith(
          isLoading: false,
          status: VaultAuthStatus.authenticated,
          user: verifiedUser,
          clearPendingEmail: true,
          successMessage: 'Email verified! Opening your VaultID dashboard.',
        );
        return true;
      }

      state = state.copyWith(
        isLoading: false,
        successMessage:
            'Still awaiting verification. Once you tap the link in your inbox, sign in below.',
      );
      return false;
    } on VaultAuthException catch (error) {
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error.message,
        );
      }
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      await _repository.sendPasswordResetEmail(email: email);
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          successMessage:
              'Password recovery instructions have been dispatched to $email.',
        );
      }
      return true;
    } on VaultAuthException catch (error) {
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error.message,
        );
      }
      return false;
    }
  }

  Future<bool> refreshProfile() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final refreshed = await _repository.refreshUserProfile();
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          status: VaultAuthStatus.authenticated,
          user: refreshed,
          successMessage: 'Account details synced with Supabase.',
        );
      }
      return true;
    } on VaultAuthException catch (error) {
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error.message,
        );
      }
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String displayTitle,
    required String phone,
  }) async {
    state = state.copyWith(
      isProfileSaving: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      final updated = await _repository.updateProfile(
        fullName: fullName,
        displayTitle: displayTitle,
        phone: phone,
      );
      if (mounted) {
        state = state.copyWith(
          isProfileSaving: false,
          user: updated,
          successMessage: 'Profile updated and synced securely.',
        );
      }
      return true;
    } on VaultAuthException catch (error) {
      if (mounted) {
        state = state.copyWith(
          isProfileSaving: false,
          errorMessage: error.message,
        );
      }
      return false;
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      await _repository.signOut();
    } catch (_) {
      // Even if remote sign-out encounters a network issue, clear local session.
    }
    if (mounted) {
      state = state.copyWith(
        isLoading: false,
        status: VaultAuthStatus.unauthenticated,
        clearUser: true,
        clearPendingEmail: true,
        successMessage: 'You have been signed out securely.',
      );
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, VaultAuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthController(repo);
});
