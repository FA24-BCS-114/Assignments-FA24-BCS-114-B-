import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../domain/entities/vault_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Real production implementation of [AuthRepository] backed by Supabase Auth
/// and the `public.profiles` Postgres table.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository({SupabaseClient? client})
      : _injectedClient = client {
    _bindAuthStream();
  }

  static const String _rememberSessionKey = 'vault_id_114_remember_session';
  static const String _onboardingSeenKey = 'vault_id_114_onboarding_seen';
  static const String _profilesTable = 'profiles';

  final SupabaseClient? _injectedClient;
  final StreamController<VaultUser?> _authController =
      StreamController<VaultUser?>.broadcast();
  StreamSubscription<AuthState>? _supabaseSub;

  SupabaseClient? get _clientOrNull =>
      _injectedClient ?? SupabaseConfig.clientOrNull;

  SupabaseClient _requireClient() {
    final client = _clientOrNull;
    if (client == null) {
      throw const VaultAuthException(
        'Supabase is not configured yet. Connect your Supabase Project URL and public anon key first.',
        code: 'backend_not_configured',
      );
    }
    return client;
  }

  @override
  bool get isBackendConfigured => _clientOrNull != null;

  @override
  Stream<VaultUser?> get authStateChanges => _authController.stream;

  @override
  void rebindBackend() {
    _bindAuthStream();
  }

  void _bindAuthStream() {
    _supabaseSub?.cancel();
    _supabaseSub = null;

    final client = _clientOrNull;
    if (client == null) return;

    _supabaseSub = client.auth.onAuthStateChange.listen(
      (event) async {
        final sessionUser = event.session?.user;
        if (sessionUser == null) {
          if (!_authController.isClosed) {
            _authController.add(null);
          }
          return;
        }
        final enriched = await _buildVaultUserWithProfile(client, sessionUser);
        if (!_authController.isClosed) {
          _authController.add(enriched);
        }
      },
      onError: (_) {
        // Handled explicitly in foreground auth calls.
      },
    );
  }

  @override
  Future<bool> getRememberSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberSessionKey) ?? true;
  }

  @override
  Future<void> setRememberSession(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberSessionKey, value);
  }

  @override
  Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingSeenKey) ?? false;
  }

  @override
  Future<void> markOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingSeenKey, true);
  }

  @override
  Future<VaultUser?> restoreSessionOnStartup() async {
    final client = _clientOrNull;
    if (client == null) return null;

    final session = client.auth.currentSession;
    if (session == null) return null;

    final remember = await getRememberSession();
    if (!remember) {
      try {
        await client.auth.signOut();
      } catch (_) {
        // Ensure local sign-out does not block startup.
      }
      return null;
    }

    try {
      final response = await client.auth.getUser();
      final user = response.user;
      if (user == null) return null;
      return _buildVaultUserWithProfile(client, user);
    } catch (_) {
      final fallbackUser = client.auth.currentUser;
      if (fallbackUser == null) return null;
      return _buildVaultUserWithProfile(client, fallbackUser);
    }
  }

  @override
  Future<VaultUser?> getCurrentUser() async {
    final client = _clientOrNull;
    if (client == null) return null;
    final user = client.auth.currentUser;
    if (user == null) return null;
    return _buildVaultUserWithProfile(client, user);
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final client = _requireClient();
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = (fullName ?? '').trim();

    try {
      final response = await client.auth.signUp(
        email: cleanEmail,
        password: password,
        emailRedirectTo: SupabaseConfig.authRedirectUrl,
        data: <String, dynamic>{
          if (cleanName.isNotEmpty) 'full_name': cleanName,
          'display_title': 'Private Vault Member',
        },
      );

      final user = response.user;
      if (user == null) {
        throw const VaultAuthException(
          'Registration could not be completed. Please try again.',
          code: 'signup_empty_user',
        );
      }

      // Supabase returns an empty identities list for obfuscated duplicate signups
      // when email confirmation is enabled.
      if (user.identities != null && user.identities!.isEmpty) {
        throw const VaultAuthException(
          'An account with this email already exists. Please sign in or reset your password.',
          code: 'user_already_exists',
          isDuplicateEmail: true,
        );
      }

      final hasActiveSession = response.session != null;
      VaultUser vaultUser = _mapUser(user);

      if (hasActiveSession) {
        await _safeUpsertProfile(
          client,
          id: user.id,
          email: cleanEmail,
          fullName: cleanName,
          displayTitle: 'Private Vault Member',
          phone: '',
        );
        vaultUser = await _buildVaultUserWithProfile(client, user);
      }

      return SignUpOutcome(
        email: cleanEmail,
        requiresEmailConfirmation: !hasActiveSession,
        user: vaultUser,
        message: hasActiveSession
            ? 'Account created and signed in securely.'
            : 'Account created! Check your inbox to verify your email before signing in.',
      );
    } on VaultAuthException {
      rethrow;
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw VaultAuthException(
        _friendlyGenericError(error),
        code: 'signup_unknown',
      );
    }
  }

  @override
  Future<VaultUser> signIn({
    required String email,
    required String password,
    required bool rememberSession,
  }) async {
    final client = _requireClient();
    final cleanEmail = email.trim().toLowerCase();

    try {
      final response = await client.auth.signInWithPassword(
        email: cleanEmail,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw const VaultAuthException(
          'Sign-in failed. Please verify your email and password.',
          code: 'signin_empty_user',
        );
      }

      await setRememberSession(rememberSession);
      return _buildVaultUserWithProfile(client, user);
    } on VaultAuthException {
      rethrow;
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw VaultAuthException(
        _friendlyGenericError(error),
        code: 'signin_unknown',
      );
    }
  }

  @override
  Future<void> resendConfirmationEmail({required String email}) async {
    final client = _requireClient();
    final cleanEmail = email.trim().toLowerCase();

    try {
      await client.auth.resend(
        type: OtpType.signup,
        email: cleanEmail,
        emailRedirectTo: SupabaseConfig.authRedirectUrl,
      );
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw VaultAuthException(
        _friendlyGenericError(error),
        code: 'resend_unknown',
      );
    }
  }

  @override
  Future<VaultUser?> checkVerificationStatus({required String email}) async {
    final client = _requireClient();
    try {
      final session = client.auth.currentSession;
      if (session == null) {
        return null;
      }
      final response = await client.auth.getUser();
      final user = response.user;
      if (user == null || user.emailConfirmedAt == null) {
        return null;
      }
      if (user.email?.toLowerCase() != email.trim().toLowerCase()) {
        return null;
      }
      return _buildVaultUserWithProfile(client, user);
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    final client = _requireClient();
    final cleanEmail = email.trim().toLowerCase();

    try {
      await client.auth.resetPasswordForEmail(
        cleanEmail,
        redirectTo: SupabaseConfig.authRedirectUrl,
      );
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw VaultAuthException(
        _friendlyGenericError(error),
        code: 'reset_unknown',
      );
    }
  }

  @override
  Future<VaultUser> refreshUserProfile() async {
    final client = _requireClient();
    try {
      final response = await client.auth.getUser();
      final user = response.user ?? client.auth.currentUser;
      if (user == null) {
        throw const VaultAuthException(
          'Your session has expired. Please sign in again.',
          code: 'session_expired',
        );
      }
      return _buildVaultUserWithProfile(client, user);
    } on VaultAuthException {
      rethrow;
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw VaultAuthException(
        _friendlyGenericError(error),
        code: 'refresh_unknown',
      );
    }
  }

  @override
  Future<VaultUser> updateProfile({
    required String fullName,
    required String displayTitle,
    required String phone,
  }) async {
    final client = _requireClient();
    final currentUser = client.auth.currentUser;
    if (currentUser == null) {
      throw const VaultAuthException(
        'You must be signed in to update your profile.',
        code: 'not_authenticated',
      );
    }

    final cleanName = fullName.trim();
    final cleanTitle = displayTitle.trim().isEmpty
        ? 'Private Vault Member'
        : displayTitle.trim();
    final cleanPhone = phone.trim();

    try {
      final authResponse = await client.auth.updateUser(
        UserAttributes(
          data: <String, dynamic>{
            'full_name': cleanName,
            'display_title': cleanTitle,
            'phone': cleanPhone,
          },
        ),
      );

      final updatedAuthUser = authResponse.user ?? currentUser;

      await _safeUpsertProfile(
        client,
        id: updatedAuthUser.id,
        email: updatedAuthUser.email ?? '',
        fullName: cleanName,
        displayTitle: cleanTitle,
        phone: cleanPhone,
      );

      return _buildVaultUserWithProfile(client, updatedAuthUser);
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw VaultAuthException(
        _friendlyGenericError(error),
        code: 'profile_update_unknown',
      );
    }
  }

  @override
  Future<void> signOut() async {
    final client = _clientOrNull;
    if (client == null) return;
    try {
      await client.auth.signOut();
    } on AuthException catch (error) {
      throw _mapAuthException(error);
    } catch (error) {
      throw VaultAuthException(
        _friendlyGenericError(error),
        code: 'signout_unknown',
      );
    }
  }

  Future<VaultUser> _buildVaultUserWithProfile(
    SupabaseClient client,
    User user,
  ) async {
    final base = _mapUser(user);
    try {
      final record = await client
          .from(_profilesTable)
          .select('full_name, display_title, phone, updated_at')
          .eq('id', user.id)
          .maybeSingle();

      if (record == null) return base;

      final dbName = (record['full_name'] as String?)?.trim() ?? '';
      final dbTitle = (record['display_title'] as String?)?.trim() ?? '';
      final dbPhone = (record['phone'] as String?)?.trim() ?? '';
      final dbUpdatedAt = _parseDate(record['updated_at']?.toString());

      return base.copyWith(
        fullName: dbName.isNotEmpty ? dbName : base.fullName,
        displayTitle: dbTitle.isNotEmpty ? dbTitle : base.displayTitle,
        phone: dbPhone.isNotEmpty ? dbPhone : base.phone,
        updatedAt: dbUpdatedAt ?? base.updatedAt,
      );
    } catch (_) {
      // Gracefully fall back to auth user_metadata if the profiles table
      // has not been created yet in the user's Supabase project.
      return base;
    }
  }

  Future<void> _safeUpsertProfile(
    SupabaseClient client, {
    required String id,
    required String email,
    required String fullName,
    required String displayTitle,
    required String phone,
  }) async {
    try {
      await client.from(_profilesTable).upsert(<String, dynamic>{
        'id': id,
        'email': email,
        'full_name': fullName,
        'display_title': displayTitle,
        'phone': phone,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {
      // Auth metadata update already succeeded; table sync is best-effort
      // if supabase_schema.sql has not been executed yet.
    }
  }

  VaultUser _mapUser(User user) {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final appMeta = user.appMetadata;

    return VaultUser(
      id: user.id,
      email: user.email ?? '',
      fullName: (metadata['full_name'] as String?)?.trim() ?? '',
      displayTitle: (metadata['display_title'] as String?)?.trim().isNotEmpty ==
              true
          ? (metadata['display_title'] as String).trim()
          : 'Private Vault Member',
      phone: (metadata['phone'] as String?)?.trim() ?? (user.phone ?? ''),
      emailConfirmedAt: _parseDate(user.emailConfirmedAt),
      createdAt: _parseDate(user.createdAt) ?? DateTime.now().toUtc(),
      lastSignInAt: _parseDate(user.lastSignInAt),
      updatedAt: _parseDate(user.updatedAt),
      authProvider: (appMeta['provider'] as String?) ?? 'email',
    );
  }

  DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  VaultAuthException _mapAuthException(AuthException error) {
    final raw = error.message.trim();
    final lower = raw.toLowerCase();

    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return VaultAuthException(
        'Incorrect email or password. Please check your credentials and try again.',
        code: error.statusCode,
      );
    }

    if (lower.contains('email not confirmed') ||
        lower.contains('not confirmed')) {
      return VaultAuthException(
        'Your email address has not been verified yet. Please check your inbox or resend the verification link.',
        code: error.statusCode,
        isEmailUnconfirmed: true,
      );
    }

    if (lower.contains('already registered') ||
        lower.contains('already exists') ||
        lower.contains('duplicate')) {
      return VaultAuthException(
        'An account with this email already exists. Sign in or use Forgot Password.',
        code: error.statusCode,
        isDuplicateEmail: true,
      );
    }

    if (lower.contains('rate limit') ||
        lower.contains('too many requests') ||
        error.statusCode == '429') {
      return VaultAuthException(
        'Too many security requests in a short time. Please wait a minute before trying again.',
        code: error.statusCode,
      );
    }

    if (lower.contains('password should be at least') ||
        lower.contains('weak password')) {
      return VaultAuthException(
        'Please choose a stronger password with at least 8 characters, uppercase, number, and symbol.',
        code: error.statusCode,
      );
    }

    if (lower.contains('network') || lower.contains('socket')) {
      return VaultAuthException(
        'Network connection failed. Check your internet connection and Supabase URL.',
        code: error.statusCode,
      );
    }

    return VaultAuthException(
      raw.isNotEmpty
          ? raw
          : 'Authentication request failed. Please try again.',
      code: error.statusCode,
    );
  }

  String _friendlyGenericError(Object error) {
    final text = error.toString();
    if (text.contains('SocketException') || text.contains('ClientException')) {
      return 'Unable to reach Supabase right now. Verify your internet connection and project URL.';
    }
    return 'An unexpected authentication error occurred. Please try again.';
  }

  @override
  void dispose() {
    _supabaseSub?.cancel();
    _authController.close();
  }
}
