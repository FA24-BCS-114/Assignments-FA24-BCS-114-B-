import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/vault_theme.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/auth/presentation/screens/email_confirmation_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/dashboard/presentation/screens/home_dashboard_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import 'vault_routes.dart';

/// Root MaterialApp widget for VaultID 114 with centralized route guards.
class VaultIdApp extends ConsumerWidget {
  const VaultIdApp({
    super.key,
    this.initialRoute = VaultRoutes.splash,
    this.splashDuration = const Duration(milliseconds: 1400),
  });

  final String initialRoute;
  final Duration splashDuration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Route<dynamic> buildRoute(RouteSettings settings) {
      final isAuthenticated = ref.read(authControllerProvider).isAuthenticated;

      switch (settings.name) {
        case VaultRoutes.splash:
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => SplashScreen(minDisplayDuration: splashDuration),
          );
        case VaultRoutes.onboarding:
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const OnboardingScreen(),
          );
        case VaultRoutes.login:
          final prefill =
              settings.arguments is String ? settings.arguments as String : null;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => LoginScreen(initialEmail: prefill),
          );
        case VaultRoutes.register:
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const RegisterScreen(),
          );
        case VaultRoutes.emailConfirmation:
          final email = settings.arguments is String
              ? settings.arguments as String
              : (ref.read(authControllerProvider).pendingVerificationEmail ??
                  '');
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => EmailConfirmationScreen(email: email),
          );
        case VaultRoutes.forgotPassword:
          final prefill =
              settings.arguments is String ? settings.arguments as String : null;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => ForgotPasswordScreen(initialEmail: prefill),
          );
        case VaultRoutes.home:
          if (!isAuthenticated) {
            return MaterialPageRoute<void>(
              settings: const RouteSettings(name: VaultRoutes.login),
              builder: (_) => const LoginScreen(),
            );
          }
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const HomeDashboardScreen(),
          );
        case VaultRoutes.profile:
          if (!isAuthenticated) {
            return MaterialPageRoute<void>(
              settings: const RouteSettings(name: VaultRoutes.login),
              builder: (_) => const LoginScreen(),
            );
          }
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const ProfileScreen(),
          );
        default:
          return MaterialPageRoute<void>(
            settings: const RouteSettings(name: VaultRoutes.login),
            builder: (_) => const LoginScreen(),
          );
      }
    }

    return MaterialApp(
      title: 'VaultID 114',
      debugShowCheckedModeBanner: false,
      theme: VaultTheme.lightTheme,
      initialRoute: initialRoute,
      onGenerateInitialRoutes: (String initialRouteName) {
        return <Route<dynamic>>[
          buildRoute(RouteSettings(name: initialRouteName)),
        ];
      },
      onGenerateRoute: buildRoute,
    );
  }
}
