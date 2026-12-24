import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/academic_constants.dart';
import '../../core/theme/veritas_theme.dart';
import '../../core/widgets/academic_crest.dart';
import '../../providers/registrar_providers.dart';
import '../onboarding/onboarding_screen.dart';
import '../shell/app_shell_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.minimumDuration = const Duration(milliseconds: 1100),
  });

  final Duration minimumDuration;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  String _statusText = 'Initializing SQLite Academic Registry...';

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );
    _animController.forward();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    final minDelay = Future<void>.delayed(widget.minimumDuration);
    final controller = ref.read(registrarControllerProvider.notifier);

    await controller.initialize();
    if (!mounted) return;

    final state = ref.read(registrarControllerProvider);
    if (state.recoveredSyncCount > 0) {
      setState(() {
        _statusText =
            'Recovered ${state.recoveredSyncCount} interrupted sync record(s)...';
      });
    } else {
      setState(() {
        _statusText = 'Registry Verified • Ready';
      });
    }

    await minDelay;
    if (!mounted) return;

    final completedOnboarding =
        ref.read(registrarControllerProvider).preferences.onboardingCompleted;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => completedOnboarding
            ? const AppShellScreen()
            : const OnboardingScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: VeritasPalette.forestDeep,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const AcademicCrest(size: 118, darkBackground: true),
                    const SizedBox(height: 24),
                    Text(
                      AcademicConstants.appName,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: VeritasPalette.ivoryWarm,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AcademicConstants.appSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: VeritasPalette.goldSoft.withOpacity(0.9),
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: VeritasPalette.forestMid,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: VeritasPalette.goldBurnished.withOpacity(0.55),
                        ),
                      ),
                      child: Text(
                        '${AcademicConstants.studentRegistration} • ${AcademicConstants.studentName}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: VeritasPalette.goldSoft,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 44),
                    SizedBox(
                      width: 220,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: const LinearProgressIndicator(
                          minHeight: 3.5,
                          backgroundColor: VeritasPalette.forestMid,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            VeritasPalette.goldBurnished,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _statusText,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: VeritasPalette.ivoryWarm.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
