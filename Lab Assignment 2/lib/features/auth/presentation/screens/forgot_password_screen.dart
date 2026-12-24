import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/vault_theme.dart';
import '../../../../core/utils/auth_validators.dart';
import '../../../../core/widgets/vault_primary_button.dart';
import '../../../../core/widgets/vault_snackbar.dart';
import '../../../../core/widgets/vault_text_field.dart';
import '../providers/auth_providers.dart';

/// Password recovery screen dispatching real Supabase resetPasswordForEmail links.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.initialEmail,
  });

  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _emailSent = false;
  String _sentToEmail = '';

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim().toLowerCase();
    final ok = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(email);

    if (!mounted) return;
    final authState = ref.read(authControllerProvider);

    if (ok) {
      setState(() {
        _emailSent = true;
        _sentToEmail = email;
      });
      VaultSnackBar.showSuccess(
        context,
        authState.successMessage ?? 'Password reset link sent.',
      );
    } else if (authState.errorMessage != null) {
      VaultSnackBar.showError(context, authState.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: VaultColors.crispOffWhite,
      appBar: AppBar(
        title: const Text('Reset Password'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: VaultColors.infoSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.lock_reset_rounded,
                      color: VaultColors.electricBlue,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Recover Vault Access',
                    style: VaultTheme.headingStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter the email associated with your VaultID 114 account and Supabase will send a secure password recovery link.',
                    style: VaultTheme.bodyStyle(
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (_emailSent)
                    Container(
                      key: const Key('forgot_password_success_card'),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: VaultColors.surfaceWhite,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: VaultColors.success.withOpacity(0.35),
                        ),
                        boxShadow: VaultShadows.card,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: VaultColors.successSoft,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.mark_email_read_outlined,
                                  color: VaultColors.success,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Recovery Link Dispatched',
                                  style: VaultTheme.headingStyle(
                                    fontSize: 16,
                                    color: VaultColors.deepNavy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'If an account exists for $_sentToEmail, you will receive a password reset link shortly. Follow the link in your inbox to set a new password.',
                            style: VaultTheme.bodyStyle(
                              fontSize: 13.5,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 18),
                          VaultPrimaryButton(
                            label: 'Back to Sign In',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    )
                  else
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
                                    color:
                                        VaultColors.danger.withOpacity(0.32),
                                  ),
                                ),
                                child: Text(
                                  authState.errorMessage!,
                                  style: VaultTheme.bodyStyle(
                                    fontSize: 12.5,
                                    color: VaultColors.danger,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            VaultTextField(
                              fieldKey: const Key('forgot_email_field'),
                              label: 'Registered Email Address',
                              hintText: 'you@domain.com',
                              controller: _emailController,
                              prefixIcon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.done,
                              validator: AuthValidators.validateEmail,
                            ),
                            const SizedBox(height: 20),
                            VaultPrimaryButton(
                              key: const Key('forgot_submit_button'),
                              label: 'Send Recovery Link',
                              icon: Icons.send_rounded,
                              isLoading: authState.isLoading,
                              onPressed: _handleReset,
                            ),
                          ],
                        ),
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
