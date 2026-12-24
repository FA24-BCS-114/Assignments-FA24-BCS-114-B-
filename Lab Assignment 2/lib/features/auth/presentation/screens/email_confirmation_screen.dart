import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/vault_routes.dart';
import '../../../../core/theme/vault_theme.dart';
import '../../../../core/widgets/vault_logo_painter.dart';
import '../../../../core/widgets/vault_primary_button.dart';
import '../../../../core/widgets/vault_snackbar.dart';
import '../providers/auth_providers.dart';

/// Displays email verification steps, 60-second resend countdown, and live status check.
class EmailConfirmationScreen extends ConsumerStatefulWidget {
  const EmailConfirmationScreen({
    super.key,
    required this.email,
  });

  final String email;

  @override
  ConsumerState<EmailConfirmationScreen> createState() =>
      _EmailConfirmationScreenState();
}

class _EmailConfirmationScreenState
    extends ConsumerState<EmailConfirmationScreen> {
  static const int _cooldownSeconds = 60;
  int _secondsRemaining = _cooldownSeconds;
  Timer? _timer;
  String? _statusNote;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsRemaining = _cooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _handleResend() async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .resendConfirmationEmail(widget.email);
    if (!mounted) return;
    final state = ref.read(authControllerProvider);
    if (ok) {
      _startCooldown();
      setState(() {
        _statusNote =
            'Verification link resent! Please allow up to 60 seconds for delivery.';
      });
      VaultSnackBar.showSuccess(
        context,
        state.successMessage ?? 'Confirmation email resent.',
      );
    } else if (state.errorMessage != null) {
      VaultSnackBar.showError(context, state.errorMessage!);
    }
  }

  Future<void> _handleCheckStatus() async {
    final verified = await ref
        .read(authControllerProvider.notifier)
        .checkVerificationStatus(widget.email);
    if (!mounted) return;
    final state = ref.read(authControllerProvider);

    if (verified) {
      VaultSnackBar.showSuccess(
        context,
        state.successMessage ?? 'Email verified!',
      );
      Navigator.of(context).pushNamedAndRemoveUntil(
        VaultRoutes.home,
        (_) => false,
      );
    } else {
      final note = state.errorMessage ??
          state.successMessage ??
          'Email not confirmed yet. Tap the confirmation link in your inbox, then sign in.';
      setState(() => _statusNote = note);
      VaultSnackBar.showInfo(context, note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: VaultColors.crispOffWhite,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            Navigator.of(context).pushReplacementNamed(
              VaultRoutes.login,
              arguments: widget.email,
            );
          },
        ),
        title: const Text('Verify Your Email'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: VaultGradients.heroCard,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: VaultShadows.card,
                    ),
                    child: Column(
                      children: [
                        const VaultCrestLogo(
                          size: 74,
                          animateRing: false,
                          onDark: true,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Confirmation Email Sent',
                          textAlign: TextAlign.center,
                          style: VaultTheme.headingStyle(
                            fontSize: 22,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'We dispatched a secure verification link to:',
                          textAlign: TextAlign.center,
                          style: VaultTheme.bodyStyle(
                            fontSize: 13.5,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: VaultColors.softCyan.withOpacity(0.45),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.mark_email_unread_outlined,
                                size: 17,
                                color: VaultColors.softCyan,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  widget.email,
                                  key: const Key('confirmation_email_text'),
                                  overflow: TextOverflow.ellipsis,
                                  style: VaultTheme.bodyStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: VaultColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: VaultColors.hairlineBorder),
                      boxShadow: VaultShadows.card,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Next Steps',
                          style: VaultTheme.headingStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const _StepRow(
                          step: '1',
                          title: 'Open your email inbox',
                          subtitle:
                              'Look for a message from Supabase Auth (also check Spam or Promotions).',
                        ),
                        const SizedBox(height: 12),
                        const _StepRow(
                          step: '2',
                          title: 'Tap "Confirm your mail"',
                          subtitle:
                              'This activates your identity in Supabase Auth and unlocks VaultID 114.',
                        ),
                        const SizedBox(height: 12),
                        const _StepRow(
                          step: '3',
                          title: 'Return here to sign in',
                          subtitle:
                              'Tap Check Verification Status or proceed directly to Sign In.',
                        ),
                        if (_statusNote != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: VaultColors.infoSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  size: 18,
                                  color: VaultColors.electricBlue,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _statusNote!,
                                    style: VaultTheme.bodyStyle(
                                      fontSize: 12.5,
                                      color: VaultColors.deepNavy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  VaultPrimaryButton(
                    key: const Key('continue_to_signin_button'),
                    label: 'Continue to Sign In',
                    icon: Icons.login_rounded,
                    onPressed: () {
                      ref
                          .read(authControllerProvider.notifier)
                          .clearMessages();
                      Navigator.of(context).pushReplacementNamed(
                        VaultRoutes.login,
                        arguments: widget.email,
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  VaultSecondaryButton(
                    key: const Key('check_verification_button'),
                    label: 'Check Verification Status',
                    icon: Icons.verified_outlined,
                    onPressed: authState.isLoading ? null : _handleCheckStatus,
                  ),
                  const SizedBox(height: 12),
                  VaultSecondaryButton(
                    key: const Key('resend_confirmation_button'),
                    label: _secondsRemaining > 0
                        ? 'Resend Email in ${_secondsRemaining}s'
                        : 'Resend Confirmation Email',
                    icon: Icons.refresh_rounded,
                    onPressed: (_secondsRemaining > 0 || authState.isLoading)
                        ? null
                        : _handleResend,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.title,
    required this.subtitle,
  });

  final String step;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: VaultColors.infoSoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            step,
            style: VaultTheme.headingStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: VaultColors.electricBlue,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: VaultTheme.bodyStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: VaultColors.deepNavy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: VaultTheme.bodyStyle(
                  fontSize: 12.5,
                  color: VaultColors.inkSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
