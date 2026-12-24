import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/vault_routes.dart';
import '../../../../core/theme/vault_theme.dart';
import '../../../../core/widgets/vault_logo_painter.dart';
import '../providers/auth_providers.dart';

/// Animated private-banking splash screen that validates the persisted session
/// (honoring the Remember Session preference) before routing.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.minDisplayDuration = const Duration(milliseconds: 1400),
  });

  final Duration minDisplayDuration;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutBack),
    );
    _fadeController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAndNavigate();
    });
  }

  Future<void> _initializeAndNavigate() async {
    final notifier = ref.read(authControllerProvider.notifier);
    await Future.wait([
      notifier.bootstrapSession(),
      Future<void>.delayed(widget.minDisplayDuration),
    ]);

    if (!mounted) return;
    final authState = ref.read(authControllerProvider);
    final String nextRoute;
    if (authState.isAuthenticated) {
      nextRoute = VaultRoutes.home;
    } else if (authState.hasSeenOnboarding) {
      nextRoute = VaultRoutes.login;
    } else {
      nextRoute = VaultRoutes.onboarding;
    }

    Navigator.of(context).pushReplacementNamed(nextRoute);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: VaultGradients.splashBackdrop,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const VaultCrestLogo(
                    size: 132,
                    animateRing: true,
                    onDark: true,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'VaultID 114',
                    style: VaultTheme.headingStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'PRIVATE IDENTITY & ACCESS VAULT',
                    style: VaultTheme.bodyStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: VaultColors.softCyan.withOpacity(0.9),
                      letterSpacing: 2.0,
                    ),
                  ),
                  const Spacer(flex: 3),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        VaultColors.softCyan.withOpacity(0.85),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Verifying encrypted session...',
                    style: VaultTheme.bodyStyle(
                      fontSize: 12.5,
                      color: Colors.white.withOpacity(0.68),
                    ),
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
