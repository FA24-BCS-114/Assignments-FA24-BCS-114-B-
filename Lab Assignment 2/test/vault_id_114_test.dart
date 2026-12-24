import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vault_id_114/app/vault_id_app.dart';
import 'package:vault_id_114/app/vault_routes.dart';
import 'package:vault_id_114/core/utils/auth_validators.dart';
import 'package:vault_id_114/features/auth/domain/entities/vault_user.dart';
import 'package:vault_id_114/features/auth/domain/repositories/auth_repository.dart';
import 'package:vault_id_114/features/auth/presentation/providers/auth_providers.dart';
import 'package:vault_id_114/features/dashboard/presentation/screens/home_dashboard_screen.dart';

/// In-memory fake repository implementing [AuthRepository] for deterministic tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    VaultUser? initialUser,
    this.rememberSessionValue = true,
    this.onboardingSeenValue = true,
    Map<String, String>? initialPasswords,
  }) : _currentUser = initialUser {
    if (initialUser != null) {
      _usersByEmail[initialUser.email.toLowerCase()] = initialUser;
    }
    if (initialPasswords != null) {
      for (final entry in initialPasswords.entries) {
        _passwordsByEmail[entry.key.toLowerCase()] = entry.value;
      }
    }
  }

  final StreamController<VaultUser?> _streamController =
      StreamController<VaultUser?>.broadcast();
  final Map<String, VaultUser> _usersByEmail = {};
  final Map<String, String> _passwordsByEmail = {};
  final List<String> passwordResetEmailsSent = [];
  final List<String> confirmationEmailsResent = [];

  VaultUser? _currentUser;
  bool rememberSessionValue;
  bool onboardingSeenValue;

  @override
  bool get isBackendConfigured => true;

  @override
  Stream<VaultUser?> get authStateChanges => _streamController.stream;

  @override
  Future<VaultUser?> restoreSessionOnStartup() async {
    if (!rememberSessionValue) {
      _currentUser = null;
      return null;
    }
    return _currentUser;
  }

  @override
  Future<VaultUser?> getCurrentUser() async => _currentUser;

  @override
  Future<bool> getRememberSession() async => rememberSessionValue;

  @override
  Future<void> setRememberSession(bool value) async {
    rememberSessionValue = value;
  }

  @override
  Future<bool> hasSeenOnboarding() async => onboardingSeenValue;

  @override
  Future<void> markOnboardingSeen() async {
    onboardingSeenValue = true;
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_usersByEmail.containsKey(normalized)) {
      throw const VaultAuthException(
        'An account with this email already exists. Please sign in or reset your password.',
        code: 'user_already_exists',
        isDuplicateEmail: true,
      );
    }

    final newUser = VaultUser(
      id: 'uid-114-${_usersByEmail.length + 1}',
      email: normalized,
      fullName: (fullName ?? '').trim(),
      displayTitle: 'Private Vault Member',
      createdAt: DateTime(2026, 12, 6, 10, 30),
      emailConfirmedAt: null,
    );
    _usersByEmail[normalized] = newUser;
    _passwordsByEmail[normalized] = password;

    return SignUpOutcome(
      email: normalized,
      requiresEmailConfirmation: true,
      user: newUser,
      message:
          'Account created! Check your inbox to verify your email before signing in.',
    );
  }

  @override
  Future<VaultUser> signIn({
    required String email,
    required String password,
    required bool rememberSession,
  }) async {
    final normalized = email.trim().toLowerCase();
    final storedPassword = _passwordsByEmail[normalized];
    final storedUser = _usersByEmail[normalized];

    if (storedUser == null || storedPassword != password) {
      throw const VaultAuthException(
        'Incorrect email or password. Please check your credentials and try again.',
        code: 'invalid_credentials',
      );
    }

    if (!storedUser.isEmailVerified) {
      throw const VaultAuthException(
        'Your email address has not been verified yet.',
        code: 'email_not_confirmed',
        isEmailUnconfirmed: true,
      );
    }

    rememberSessionValue = rememberSession;
    _currentUser = storedUser.copyWith(lastSignInAt: DateTime(2026, 12, 6, 11));
    _streamController.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> resendConfirmationEmail({required String email}) async {
    confirmationEmailsResent.add(email.trim().toLowerCase());
  }

  @override
  Future<VaultUser?> checkVerificationStatus({required String email}) async {
    final user = _usersByEmail[email.trim().toLowerCase()];
    if (user != null && user.isEmailVerified) {
      _currentUser = user;
      _streamController.add(user);
      return user;
    }
    return null;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    passwordResetEmailsSent.add(email.trim().toLowerCase());
  }

  @override
  Future<VaultUser> refreshUserProfile() async {
    if (_currentUser == null) {
      throw const VaultAuthException('Not authenticated.');
    }
    return _currentUser!;
  }

  @override
  Future<VaultUser> updateProfile({
    required String fullName,
    required String displayTitle,
    required String phone,
  }) async {
    if (_currentUser == null) {
      throw const VaultAuthException('Not authenticated.');
    }
    _currentUser = _currentUser!.copyWith(
      fullName: fullName.trim(),
      displayTitle: displayTitle.trim(),
      phone: phone.trim(),
      updatedAt: DateTime(2026, 12, 6, 12, 0),
    );
    _usersByEmail[_currentUser!.email.toLowerCase()] = _currentUser!;
    _streamController.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _streamController.add(null);
  }

  @override
  void rebindBackend() {}

  @override
  void dispose() {
    _streamController.close();
  }
}

Widget _buildTestApp({
  required FakeAuthRepository repository,
  required String initialRoute,
  VaultAuthState? initialAuthState,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      if (initialAuthState != null)
        authControllerProvider.overrideWith((ref) {
          final controller = AuthController(repository);
          controller.state = initialAuthState;
          return controller;
        }),
    ],
    child: VaultIdApp(
      initialRoute: initialRoute,
      splashDuration: Duration.zero,
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AuthValidators unit tests', () {
    test('rejects empty and malformed emails, accepts valid emails', () {
      expect(AuthValidators.validateEmail(''), isNotNull);
      expect(AuthValidators.validateEmail('   '), isNotNull);
      expect(AuthValidators.validateEmail('invalid-email'), isNotNull);
      expect(AuthValidators.validateEmail('user@domain'), isNotNull);
      expect(AuthValidators.validateEmail('harry.114@comsats.edu.pk'), isNull);
    });

    test('evaluates password strength rules and scores accurately', () {
      expect(AuthValidators.evaluatePasswordStrength('').score, 0);
      expect(AuthValidators.evaluatePasswordStrength('weakpass').score, 1);
      expect(AuthValidators.evaluatePasswordStrength('Weakpass').score, 2);
      expect(AuthValidators.evaluatePasswordStrength('Weakpass1').score, 3);

      final strong = AuthValidators.evaluatePasswordStrength('Vault@2026');
      expect(strong.score, 4);
      expect(strong.isStrong, isTrue);
      expect(strong.label, 'Vault-Grade');
    });

    test('rejects weak registration passwords and accepts vault-grade ones', () {
      expect(AuthValidators.validateRegistrationPassword(''), isNotNull);
      expect(AuthValidators.validateRegistrationPassword('Short1!'), isNotNull);
      expect(
        AuthValidators.validateRegistrationPassword('alllower1!'),
        isNotNull,
      );
      expect(
        AuthValidators.validateRegistrationPassword('NoDigits!A'),
        isNotNull,
      );
      expect(
        AuthValidators.validateRegistrationPassword('NoSpecial1A'),
        isNotNull,
      );
      expect(
        AuthValidators.validateRegistrationPassword('VaultID#114'),
        isNull,
      );
    });

    test('validates confirm password matching', () {
      expect(AuthValidators.validateConfirmPassword('', 'VaultID#114'), isNotNull);
      expect(
        AuthValidators.validateConfirmPassword('Different#1', 'VaultID#114'),
        'Passwords do not match.',
      );
      expect(
        AuthValidators.validateConfirmPassword('VaultID#114', 'VaultID#114'),
        isNull,
      );
    });
  });

  group('Registration screen widget tests', () {
    testWidgets('successful registration transitions to EmailConfirmationScreen',
        (tester) async {
      final repo = FakeAuthRepository();
      await tester.pumpWidget(
        _buildTestApp(repository: repo, initialRoute: VaultRoutes.register),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('register_name_field')),
        'Harry Ahmad',
      );
      await tester.enterText(
        find.byKey(const Key('register_email_field')),
        'harry@vaultid.io',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        'VaultID#114',
      );
      await tester.pump();
      expect(find.text('Vault-Grade'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('register_confirm_password_field')),
        'VaultID#114',
      );

      final checkbox = find.byKey(const Key('register_terms_checkbox'));
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pump();

      final submit = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(find.text('Confirmation Email Sent'), findsOneWidget);
      expect(find.byKey(const Key('confirmation_email_text')), findsOneWidget);
      expect(find.text('harry@vaultid.io'), findsOneWidget);
      expect(find.textContaining('Resend Email in'), findsOneWidget);
    });

    testWidgets('blocks registration when Terms checkbox is unchecked',
        (tester) async {
      final repo = FakeAuthRepository();
      await tester.pumpWidget(
        _buildTestApp(repository: repo, initialRoute: VaultRoutes.register),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('register_email_field')),
        'newuser@vaultid.io',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        'VaultID#114',
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm_password_field')),
        'VaultID#114',
      );

      final submit = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(
        find.text('You must accept the terms before registering.'),
        findsOneWidget,
      );
      expect(find.text('Confirmation Email Sent'), findsNothing);
    });

    testWidgets('displays duplicate email error cleanly', (tester) async {
      final existing = VaultUser(
        id: 'existing-id-114',
        email: 'taken@vaultid.io',
        fullName: 'Existing User',
        createdAt: DateTime(2026, 12, 1),
        emailConfirmedAt: DateTime(2026, 12, 1),
      );
      final repo = FakeAuthRepository(
        initialUser: existing,
        initialPasswords: {'taken@vaultid.io': 'VaultID#114'},
      );

      await tester.pumpWidget(
        _buildTestApp(repository: repo, initialRoute: VaultRoutes.register),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('register_email_field')),
        'taken@vaultid.io',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_field')),
        'VaultID#114',
      );
      await tester.enterText(
        find.byKey(const Key('register_confirm_password_field')),
        'VaultID#114',
      );

      final checkbox = find.byKey(const Key('register_terms_checkbox'));
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pump();

      final submit = find.byKey(const Key('register_submit_button'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('An account with this email already exists'),
        findsWidgets,
      );
    });
  });

  group('Login & Forgot Password widget tests', () {
    testWidgets('successful login opens HomeDashboardScreen and updates remember session',
        (tester) async {
      final verifiedUser = VaultUser(
        id: 'uuid-fa24-bcs-114',
        email: 'harry@vaultid.io',
        fullName: 'Harry',
        displayTitle: 'Private Banking Client',
        createdAt: DateTime(2026, 12, 5, 9, 0),
        emailConfirmedAt: DateTime(2026, 12, 5, 9, 5),
      );
      final repo = FakeAuthRepository(
        initialUser: verifiedUser,
        initialPasswords: {'harry@vaultid.io': 'VaultID#114'},
        rememberSessionValue: true,
      );

      await tester.pumpWidget(
        _buildTestApp(repository: repo, initialRoute: VaultRoutes.login),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'harry@vaultid.io',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'VaultID#114',
      );

      // Toggle Remember Session off to verify switch interaction
      await tester.tap(find.byKey(const Key('remember_session_switch')));
      await tester.pump();
      expect(repo.rememberSessionValue, isFalse);

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('dashboard_welcome_name')), findsOneWidget);
      expect(find.text('harry@vaultid.io'), findsOneWidget);
      expect(find.text('uuid-fa24-bcs-114'), findsOneWidget);
      expect(find.byKey(const Key('verification_status_badge')), findsOneWidget);
    });

    testWidgets('invalid credentials show error message and stay on Login',
        (tester) async {
      final verifiedUser = VaultUser(
        id: 'uuid-fa24-bcs-114',
        email: 'harry@vaultid.io',
        fullName: 'Harry',
        createdAt: DateTime(2026, 12, 5),
        emailConfirmedAt: DateTime(2026, 12, 5),
      );
      final repo = FakeAuthRepository(
        initialUser: verifiedUser,
        initialPasswords: {'harry@vaultid.io': 'VaultID#114'},
      );

      await tester.pumpWidget(
        _buildTestApp(repository: repo, initialRoute: VaultRoutes.login),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'harry@vaultid.io',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'WrongPass#999',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Incorrect email or password'),
        findsWidgets,
      );
      expect(find.byKey(const Key('dashboard_welcome_name')), findsNothing);
    });

    testWidgets('forgot password dispatches recovery link and renders success card',
        (tester) async {
      final repo = FakeAuthRepository();
      await tester.pumpWidget(
        _buildTestApp(repository: repo, initialRoute: VaultRoutes.login),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('forgot_password_link')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('forgot_email_field')),
        'harry@vaultid.io',
      );
      await tester.tap(find.byKey(const Key('forgot_submit_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('forgot_password_success_card')),
        findsOneWidget,
      );
      expect(repo.passwordResetEmailsSent, contains('harry@vaultid.io'));
    });
  });

  group('Route guard, Profile update, and Logout tests', () {
    testWidgets('unauthorized navigation to Home redirects straight to Login',
        (tester) async {
      final repo = FakeAuthRepository();
      await tester.pumpWidget(
        _buildTestApp(
          repository: repo,
          initialRoute: VaultRoutes.home,
          initialAuthState: const VaultAuthState(
            status: VaultAuthStatus.unauthenticated,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.byKey(const Key('dashboard_welcome_name')), findsNothing);
    });

    testWidgets('mounting HomeDashboardScreen directly while unauthenticated redirects to Login',
        (tester) async {
      final repo = FakeAuthRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(repo),
            authControllerProvider.overrideWith((ref) {
              final ctrl = AuthController(repo);
              ctrl.state = const VaultAuthState(
                status: VaultAuthStatus.unauthenticated,
              );
              return ctrl;
            }),
          ],
          child: MaterialApp(
            home: const HomeDashboardScreen(),
            routes: {
              VaultRoutes.login: (_) => const Scaffold(
                    body: Center(child: Text('Guarded Login Redirect')),
                  ),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Guarded Login Redirect'), findsOneWidget);
    });

    testWidgets('authenticated user can update profile and securely sign out',
        (tester) async {
      final user = VaultUser(
        id: 'uuid-114-profile',
        email: 'harry@vaultid.io',
        fullName: 'Harry',
        displayTitle: 'Private Vault Member',
        phone: '+92 300 1234567',
        createdAt: DateTime(2026, 12, 5, 9, 0),
        emailConfirmedAt: DateTime(2026, 12, 5, 9, 10),
      );
      final repo = FakeAuthRepository(
        initialUser: user,
        initialPasswords: {'harry@vaultid.io': 'VaultID#114'},
      );

      await tester.pumpWidget(
        _buildTestApp(
          repository: repo,
          initialRoute: VaultRoutes.home,
          initialAuthState: VaultAuthState(
            status: VaultAuthStatus.authenticated,
            user: user,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Profile & Security tab via bottom navigation bar
      await tester.tap(find.text('Profile & Security'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('profile_name_field')),
        'Harry FA24-BCS-114',
      );
      await tester.enterText(
        find.byKey(const Key('profile_title_field')),
        'Lead Security Architect',
      );

      final saveBtn = find.byKey(const Key('profile_save_button'));
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Harry FA24-BCS-114'), findsWidgets);
      expect(find.text('Lead Security Architect'), findsWidgets);

      // Dismiss the floating save confirmation SnackBar so it does not cover
      // the bottom logout button on the compact test viewport.
      ScaffoldMessenger.of(tester.element(saveBtn)).clearSnackBars();
      await tester.pumpAndSettle();

      // Logout via Profile button + confirmation dialog
      final logoutBtn = find.byKey(const Key('profile_logout_button'));
      await tester.ensureVisible(logoutBtn);
      await tester.pumpAndSettle();
      await tester.tap(logoutBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('logout_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(await repo.getCurrentUser(), isNull);
    });
  });
}
