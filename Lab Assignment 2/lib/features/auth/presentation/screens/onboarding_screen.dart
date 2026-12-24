import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/vault_routes.dart';
import '../../../../core/theme/vault_theme.dart';
import '../../../../core/widgets/vault_logo_painter.dart';
import '../../../../core/widgets/vault_primary_button.dart';
import '../providers/auth_providers.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.tag,
    required this.title,
    required this.description,
    required this.variant,
  });

  final String tag;
  final String title;
  final String description;
  final OnboardingArtVariant variant;
}

/// Interactive 3-slide fintech onboarding carousel with custom vector artwork.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      tag: 'ZERO-TRUST IDENTITY',
      title: 'Private-Banking Grade Authentication',
      description:
          'Create your VaultID 114 account with strict password strength enforcement and PKCE-secured Supabase sessions.',
      variant: OnboardingArtVariant.vaultShield,
    ),
    _OnboardingSlide(
      tag: 'VERIFIED ACCESS',
      title: 'Instant Email Verification',
      description:
          'Every new identity is confirmed via Supabase email verification with built-in resend protection and deep-link support.',
      variant: OnboardingArtVariant.emailVerification,
    ),
    _OnboardingSlide(
      tag: 'PROTECTED COMMAND CENTER',
      title: 'Live Profile & Session Control',
      description:
          'Inspect your Supabase User ID, verify session security, and sync profile updates protected by Row Level Security.',
      variant: OnboardingArtVariant.identityVault,
    ),
  ];

  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goTo(String route) async {
    await ref.read(authControllerProvider.notifier).markOnboardingSeen();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultColors.crispOffWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  const VaultCrestLogo(size: 36, animateRing: false),
                  const SizedBox(width: 10),
                  Text(
                    'VaultID 114',
                    style: VaultTheme.headingStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: VaultColors.deepNavy,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _goTo(VaultRoutes.login),
                    child: Text(
                      'Skip',
                      style: VaultTheme.bodyStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: VaultColors.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OnboardingArt(
                          variant: slide.variant,
                          size: 210,
                        ),
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: VaultColors.infoSoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            slide.tag,
                            style: VaultTheme.bodyStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: VaultColors.electricBlue,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: VaultTheme.headingStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            height: 1.24,
                            color: VaultColors.deepNavy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            slide.description,
                            textAlign: TextAlign.center,
                            style: VaultTheme.bodyStyle(
                              fontSize: 14.5,
                              height: 1.55,
                              color: VaultColors.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 7,
                    width: active ? 28 : 8,
                    decoration: BoxDecoration(
                      color: active
                          ? VaultColors.electricBlue
                          : const Color(0xFFCED9EB),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              VaultPrimaryButton(
                label: 'Get Started',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => _goTo(VaultRoutes.register),
              ),
              const SizedBox(height: 12),
              VaultSecondaryButton(
                label: 'Sign In to Existing Vault',
                onPressed: () => _goTo(VaultRoutes.login),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
