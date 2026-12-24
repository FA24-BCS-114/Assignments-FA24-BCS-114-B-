import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/vault_routes.dart';
import '../../../../core/theme/vault_theme.dart';
import '../../../../core/utils/auth_validators.dart';
import '../../../../core/widgets/password_strength_meter.dart';
import '../../../../core/widgets/supabase_config_banner.dart';
import '../../../../core/widgets/vault_logo_painter.dart';
import '../../../../core/widgets/vault_primary_button.dart';
import '../../../../core/widgets/vault_snackbar.dart';
import '../../../../core/widgets/vault_text_field.dart';
import '../providers/auth_providers.dart';

/// Registration screen implementing real Supabase email sign-up, live password
/// strength enforcement, confirm password matching, and Terms acceptance modal.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _acceptedTerms = false;
  bool _showTermsError = false;
  String _passwordValue = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _openSupabaseConfig() async {
    final current = ref.read(supabaseConnectionProvider);
    final updated = await showSupabaseConfigDialog(
      context,
      currentInfo: current,
      onSave: (url, anonKey) => ref
          .read(supabaseConnectionProvider.notifier)
          .saveAndConnect(url: url, anonKey: anonKey),
      onReset: () =>
          ref.read(supabaseConnectionProvider.notifier).clearLocalOverride(),
    );
    if (updated && mounted) {
      ref.read(authControllerProvider.notifier).onBackendReconfigured();
    }
  }

  Future<void> _showTermsModal() async {
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: VaultColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD2DCEB),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Terms of Service & Privacy Policy',
                  style: VaultTheme.headingStyle(fontSize: 18),
                ),
                const SizedBox(height: 12),
                Text(
                  '1. Identity Protection: VaultID 114 authenticates your account exclusively through Supabase Email Auth with PKCE flow.\n\n'
                  '2. Data Ownership: Your profile record (full name, display title, and contact details) is protected by Postgres Row Level Security so only your authenticated User ID can access or update it.\n\n'
                  '3. Zero Credential Leakage: Passwords are never stored locally in plain text and private service keys are never bundled inside the client application.',
                  style: VaultTheme.bodyStyle(
                    fontSize: 13.5,
                    height: 1.55,
                    color: VaultColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                VaultPrimaryButton(
                  label: 'I Agree & Accept',
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (accepted == true && mounted) {
      setState(() {
        _acceptedTerms = true;
        _showTermsError = false;
      });
    }
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();
    final isFormValid = _formKey.currentState?.validate() ?? false;

    if (!_acceptedTerms) {
      setState(() => _showTermsError = true);
    }

    if (!isFormValid || !_acceptedTerms) {
      if (!_acceptedTerms) {
        VaultSnackBar.showError(
          context,
          'Please accept the Terms of Service & Privacy Policy to continue.',
        );
      }
      return;
    }

    final controller = ref.read(authControllerProvider.notifier);
    final outcome = await controller.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _nameController.text.trim(),
    );

    if (!mounted) return;
    final authState = ref.read(authControllerProvider);

    if (outcome == null) {
      if (authState.errorMessage != null) {
        VaultSnackBar.showError(context, authState.errorMessage!);
      }
      return;
    }

    VaultSnackBar.showSuccess(context, outcome.message);

    if (outcome.requiresEmailConfirmation) {
      Navigator.of(context).pushReplacementNamed(
        VaultRoutes.emailConfirmation,
        arguments: outcome.email,
      );
    } else {
      Navigator.of(context).pushNamedAndRemoveUntil(
        VaultRoutes.home,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final connection = ref.watch(supabaseConnectionProvider);
    final repoConfigured =
        ref.watch(authRepositoryProvider).isBackendConfigured;
    final isConnected = repoConfigured || connection.isReady;

    return Scaffold(
      backgroundColor: VaultColors.crispOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const VaultCrestLogo(size: 38, animateRing: false),
                      const SizedBox(width: 10),
                      Text(
                        'VaultID 114',
                        style: VaultTheme.headingStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Supabase Connection Setup',
                        onPressed: _openSupabaseConfig,
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(
                              Icons.dns_outlined,
                              color: VaultColors.deepNavy,
                            ),
                            Positioned(
                              right: -1,
                              top: -1,
                              child: Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isConnected
                                      ? VaultColors.success
                                      : VaultColors.warning,
                                  border: Border.all(
                                    color: VaultColors.crispOffWhite,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Create Your Vault',
                    style: VaultTheme.headingStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Register with your email to establish a verified, Supabase-backed private identity.',
                    style: VaultTheme.bodyStyle(
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  if (!isConnected) ...[
                    const SizedBox(height: 16),
                    SupabaseConfigBanner(
                      isConfigured: isConnected,
                      onConfigureTap: _openSupabaseConfig,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: VaultColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: VaultColors.hairlineBorder),
                      boxShadow: VaultShadows.card,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (authState.errorMessage != null) ...[
                            _InlineErrorCard(message: authState.errorMessage!),
                            const SizedBox(height: 16),
                          ],
                          VaultTextField(
                            fieldKey: const Key('register_name_field'),
                            label: 'Full Name (Optional)',
                            hintText: 'e.g. Harry Ahmad',
                            controller: _nameController,
                            prefixIcon: Icons.person_outline_rounded,
                            keyboardType: TextInputType.name,
                            autofillHints: const [AutofillHints.name],
                            validator: (v) =>
                                AuthValidators.validateFullName(v),
                          ),
                          const SizedBox(height: 16),
                          VaultTextField(
                            fieldKey: const Key('register_email_field'),
                            label: 'Email Address',
                            hintText: 'you@domain.com',
                            controller: _emailController,
                            prefixIcon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            validator: AuthValidators.validateEmail,
                          ),
                          const SizedBox(height: 16),
                          VaultTextField(
                            fieldKey: const Key('register_password_field'),
                            toggleVisibilityKey:
                                const Key('register_password_toggle'),
                            label: 'Password',
                            hintText: 'Create a strong password',
                            controller: _passwordController,
                            prefixIcon: Icons.lock_outline_rounded,
                            isPassword: true,
                            autofillHints: const [AutofillHints.newPassword],
                            onChanged: (value) {
                              setState(() => _passwordValue = value);
                            },
                            validator:
                                AuthValidators.validateRegistrationPassword,
                          ),
                          const SizedBox(height: 12),
                          PasswordStrengthMeter(password: _passwordValue),
                          const SizedBox(height: 16),
                          VaultTextField(
                            fieldKey:
                                const Key('register_confirm_password_field'),
                            toggleVisibilityKey:
                                const Key('register_confirm_password_toggle'),
                            label: 'Confirm Password',
                            hintText: 'Re-enter your password',
                            controller: _confirmPasswordController,
                            prefixIcon: Icons.verified_user_outlined,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            validator: (value) =>
                                AuthValidators.validateConfirmPassword(
                              value,
                              _passwordController.text,
                            ),
                          ),
                          const SizedBox(height: 16),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              setState(() {
                                _acceptedTerms = !_acceptedTerms;
                                if (_acceptedTerms) _showTermsError = false;
                              });
                            },
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    key: const Key('register_terms_checkbox'),
                                    value: _acceptedTerms,
                                    onChanged: (value) {
                                      setState(() {
                                        _acceptedTerms = value ?? false;
                                        if (_acceptedTerms) {
                                          _showTermsError = false;
                                        }
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Wrap(
                                    children: [
                                      Text(
                                        'I agree to the ',
                                        style: VaultTheme.bodyStyle(
                                          fontSize: 13,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: _showTermsModal,
                                        child: Text(
                                          'Terms of Service & Privacy Policy',
                                          style: VaultTheme.bodyStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: VaultColors.electricBlue,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_showTermsError) ...[
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 34),
                              child: Text(
                                'You must accept the terms before registering.',
                                style: VaultTheme.bodyStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: VaultColors.danger,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 22),
                          VaultPrimaryButton(
                            key: const Key('register_submit_button'),
                            label: 'Create Account',
                            icon: Icons.shield_outlined,
                            isLoading: authState.isLoading,
                            onPressed: _handleRegister,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Already have a VaultID account?',
                          style: VaultTheme.bodyStyle(fontSize: 13.5),
                        ),
                        TextButton(
                          key: const Key('register_go_login_button'),
                          onPressed: () {
                            ref
                                .read(authControllerProvider.notifier)
                                .clearMessages();
                            Navigator.of(context)
                                .pushReplacementNamed(VaultRoutes.login);
                          },
                          child: Text(
                            'Sign In',
                            style: VaultTheme.bodyStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: VaultColors.electricBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _InlineErrorCard extends StatelessWidget {
  const _InlineErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: VaultColors.dangerSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: VaultColors.danger.withOpacity(0.32)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: VaultColors.danger,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: VaultTheme.bodyStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: VaultColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
