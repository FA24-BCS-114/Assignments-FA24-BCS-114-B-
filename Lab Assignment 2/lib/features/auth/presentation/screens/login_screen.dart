import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/vault_routes.dart';
import '../../../../core/theme/vault_theme.dart';
import '../../../../core/utils/auth_validators.dart';
import '../../../../core/widgets/supabase_config_banner.dart';
import '../../../../core/widgets/vault_logo_painter.dart';
import '../../../../core/widgets/vault_primary_button.dart';
import '../../../../core/widgets/vault_snackbar.dart';
import '../../../../core/widgets/vault_text_field.dart';
import '../providers/auth_providers.dart';

/// Private-banking Sign In screen with Remember Session toggle, Forgot Password,
/// runtime Supabase connection modal, and unconfirmed email recovery path.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({
    super.key,
    this.initialEmail,
  });

  final String? initialEmail;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  late bool _rememberSession;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
    _rememberSession = ref.read(authControllerProvider).rememberSession;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final success = await ref.read(authControllerProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          rememberSession: _rememberSession,
        );

    if (!mounted) return;
    final authState = ref.read(authControllerProvider);

    if (success) {
      VaultSnackBar.showSuccess(
        context,
        authState.successMessage ?? 'Signed in securely.',
      );
      Navigator.of(context).pushNamedAndRemoveUntil(
        VaultRoutes.home,
        (_) => false,
      );
    } else if (authState.errorMessage != null) {
      VaultSnackBar.showError(context, authState.errorMessage!);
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
                        key: const Key('supabase_config_button'),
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
                  const SizedBox(height: 22),
                  Text(
                    'Welcome Back',
                    style: VaultTheme.headingStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sign in with your verified email and password to unlock your identity dashboard.',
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
                  const SizedBox(height: 22),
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
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: VaultColors.dangerSoft,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: VaultColors.danger.withOpacity(0.32),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        color: VaultColors.danger,
                                        size: 19,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          authState.errorMessage!,
                                          style: VaultTheme.bodyStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w500,
                                            color: VaultColors.danger,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (authState.pendingVerificationEmail !=
                                      null) ...[
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pushNamed(
                                            VaultRoutes.emailConfirmation,
                                            arguments: authState
                                                .pendingVerificationEmail!,
                                          );
                                        },
                                        child: Text(
                                          'Open Email Verification',
                                          style: VaultTheme.bodyStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: VaultColors.electricBlue,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          VaultTextField(
                            fieldKey: const Key('login_email_field'),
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
                            fieldKey: const Key('login_password_field'),
                            toggleVisibilityKey:
                                const Key('login_password_toggle'),
                            label: 'Password',
                            hintText: 'Enter your password',
                            controller: _passwordController,
                            prefixIcon: Icons.lock_outline_rounded,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            validator: AuthValidators.validateLoginPassword,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Switch(
                                    key: const Key('remember_session_switch'),
                                    value: _rememberSession,
                                    onChanged: (value) {
                                      setState(() => _rememberSession = value);
                                      ref
                                          .read(authControllerProvider.notifier)
                                          .setRememberSession(value);
                                    },
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Remember session',
                                    style: VaultTheme.bodyStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: VaultColors.deepNavy,
                                    ),
                                  ),
                                ],
                              ),
                              TextButton(
                                key: const Key('forgot_password_link'),
                                onPressed: () {
                                  ref
                                      .read(authControllerProvider.notifier)
                                      .clearMessages();
                                  Navigator.of(context).pushNamed(
                                    VaultRoutes.forgotPassword,
                                    arguments: _emailController.text.trim(),
                                  );
                                },
                                child: Text(
                                  'Forgot Password?',
                                  style: VaultTheme.bodyStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: VaultColors.electricBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          VaultPrimaryButton(
                            key: const Key('login_submit_button'),
                            label: 'Sign In Securely',
                            icon: Icons.lock_open_rounded,
                            isLoading: authState.isLoading,
                            onPressed: _handleLogin,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'New to VaultID 114?',
                          style: VaultTheme.bodyStyle(fontSize: 13.5),
                        ),
                        TextButton(
                          key: const Key('login_go_register_button'),
                          onPressed: () {
                            ref
                                .read(authControllerProvider.notifier)
                                .clearMessages();
                            Navigator.of(context)
                                .pushReplacementNamed(VaultRoutes.register);
                          },
                          child: Text(
                            'Create Account',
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
