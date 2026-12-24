import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/academic_constants.dart';
import '../../core/theme/veritas_theme.dart';
import '../../core/widgets/academic_crest.dart';
import '../../core/widgets/veritas_card.dart';
import '../../providers/registrar_providers.dart';
import '../shell/app_shell_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.isReplay = false});

  final bool isReplay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingStep> _steps = <_OnboardingStep>[
    _OnboardingStep(
      badge: 'STEP 01 • LOCAL PERSISTENCE',
      title: 'Offline-First SQLite Academic Registry',
      description:
          'Enroll, inspect, and update student dossiers at full native speed even without internet. Every write commits safely to SQLite with case-insensitive Roll & Registration uniqueness guardrails.',
      icon: Icons.storage_rounded,
      accentColor: VeritasPalette.forestDeep,
      highlights: <String>[
        'Zero data loss during network outages or restarts',
        'Partial unique indexes prevent duplicate Roll & Reg numbers',
        'Instant local search, sorting, and semester analytics',
      ],
    ),
    _OnboardingStep(
      badge: 'STEP 02 • CLOUD SYNCHRONIZATION',
      title: 'Automatic Background Cloud Sync',
      description:
          'Whenever connectivity returns, VeritasReg 114 automatically reconciles pending edits and soft-delete tombstones with Supabase PostgreSQL using idempotent UUID upserts.',
      icon: Icons.cloud_sync_rounded,
      accentColor: VeritasPalette.emeraldRich,
      highlights: <String>[
        'Live Sync Status badges: Synced, Pending, Syncing, Failed',
        'Version + UTC timestamp conflict resolution without silent overwrite',
        'Per-record failure isolation with one-tap Retry Failed Sync',
      ],
    ),
    _OnboardingStep(
      badge: 'STEP 03 • COMPLETE LIFECYCLE',
      title: 'Enterprise Registrar Oversight',
      description:
          'Track department capacity, monitor semester enrollment distributions, audit chronological sync logs, and configure your Supabase connection securely from Settings.',
      icon: Icons.verified_user_outlined,
      accentColor: VeritasPalette.goldBurnished,
      highlights: <String>[
        'Live KPI Dashboard & custom Semester Distribution chart',
        'Multi-facet Search across Name, Roll No, Reg No & Department',
        'Soft-delete tombstones preserve cloud audit integrity',
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(registrarControllerProvider.notifier).completeOnboarding();
    if (!mounted) return;
    if (widget.isReplay) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AppShellScreen()),
    );
  }

  void _nextPage() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _currentPage == _steps.length - 1;

    return Scaffold(
      backgroundColor: VeritasPalette.ivoryWarm,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                children: <Widget>[
                  const AcademicCrest(size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          AcademicConstants.appName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: VeritasPalette.forestDeep,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          AcademicConstants.studentRegistration,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: VeritasPalette.goldBurnished,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('btn_skip_onboarding'),
                    onPressed: _finish,
                    child: Text(widget.isReplay ? 'Close' : 'Skip'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 30,
                          ),
                          decoration: BoxDecoration(
                            color: VeritasPalette.forestDeep,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: VeritasPalette.goldBurnished
                                  .withOpacity(0.55),
                              width: 1.4,
                            ),
                          ),
                          child: Column(
                            children: <Widget>[
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: step.accentColor ==
                                          VeritasPalette.forestDeep
                                      ? VeritasPalette.emeraldRich
                                      : step.accentColor,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: VeritasPalette.goldSoft
                                        .withOpacity(0.7),
                                  ),
                                ),
                                child: Icon(
                                  step.icon,
                                  color: VeritasPalette.ivoryWarm,
                                  size: 36,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: VeritasPalette.forestMid,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  step.badge,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: VeritasPalette.goldSoft,
                                    letterSpacing: 0.9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                step.title,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: VeritasPalette.ivoryWarm,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        VeritasCard(
                          accentBarColor: step.accentColor,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                step.description,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: VeritasPalette.inkSecondary,
                                  height: 1.48,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 14),
                              ...step.highlights.map(
                                (item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      const Padding(
                                        padding: EdgeInsets.only(top: 2),
                                        child: Icon(
                                          Icons.check_circle_rounded,
                                          size: 18,
                                          color: VeritasPalette.emeraldRich,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          item,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            color: VeritasPalette.inkPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: <Widget>[
                  Row(
                    children: List<Widget>.generate(_steps.length, (i) {
                      final active = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? VeritasPalette.forestDeep
                              : VeritasPalette.parchmentBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    key: const Key('btn_onboarding_next'),
                    onPressed: _nextPage,
                    icon: Icon(
                      isLast
                          ? Icons.dashboard_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(
                      isLast ? 'Continue to Dashboard' : 'Next Step',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingStep {
  const _OnboardingStep({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.highlights,
  });

  final String badge;
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final List<String> highlights;
}
