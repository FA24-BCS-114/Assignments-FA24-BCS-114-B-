import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/vault_routes.dart';
import '../../../../core/theme/vault_theme.dart';
import '../../../../core/utils/auth_validators.dart';
import '../../../../core/widgets/vault_primary_button.dart';
import '../../../../core/widgets/vault_snackbar.dart';
import '../../../../core/widgets/vault_text_field.dart';
import '../../../auth/domain/entities/vault_user.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Displays account metadata & profile record, supports live editing via
/// `auth.updateUser` + `profiles` upsert, refresh, and secure sign-out.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({
    super.key,
    this.embeddedInShell = false,
    this.onRequestLogout,
  });

  /// When true, omits the outer Scaffold/AppBar so it fits inside HomeDashboardScreen.
  final bool embeddedInShell;
  final VoidCallback? onRequestLogout;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _phoneController = TextEditingController();

  String? _syncedUserKey;
  bool _redirectScheduled = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    if (user != null) {
      _populateFields(user);
    }
  }

  void _populateFields(VaultUser user) {
    final key =
        '${user.id}|${user.fullName}|${user.displayTitle}|${user.phone}';
    if (_syncedUserKey == key) return;
    _syncedUserKey = key;
    _nameController.text = user.fullName;
    _titleController.text = user.displayTitle;
    _phoneController.text = user.phone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _redirectIfUnauthenticated() {
    if (_redirectScheduled || !mounted) return;
    _redirectScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        VaultRoutes.login,
        (_) => false,
      );
    });
  }

  Future<void> _handleSaveProfile() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ok = await ref.read(authControllerProvider.notifier).updateProfile(
          fullName: _nameController.text.trim(),
          displayTitle: _titleController.text.trim(),
          phone: _phoneController.text.trim(),
        );

    if (!mounted) return;
    final state = ref.read(authControllerProvider);
    if (ok) {
      VaultSnackBar.showSuccess(
        context,
        state.successMessage ?? 'Profile saved.',
      );
    } else if (state.errorMessage != null) {
      VaultSnackBar.showError(context, state.errorMessage!);
    }
  }

  Future<void> _handleRefresh() async {
    final ok = await ref.read(authControllerProvider.notifier).refreshProfile();
    if (!mounted) return;
    final state = ref.read(authControllerProvider);
    if (ok) {
      if (state.user != null) {
        _syncedUserKey = null;
        _populateFields(state.user!);
      }
      VaultSnackBar.showSuccess(
        context,
        state.successMessage ?? 'Profile refreshed.',
      );
    } else if (state.errorMessage != null) {
      VaultSnackBar.showError(context, state.errorMessage!);
    }
  }

  Future<void> _confirmAndLogout() async {
    if (widget.onRequestLogout != null) {
      widget.onRequestLogout!();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Sign Out of VaultID 114?',
          style: VaultTheme.headingStyle(fontSize: 18),
        ),
        content: Text(
          'Your current Supabase session will be terminated on this device.',
          style: VaultTheme.bodyStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: VaultColors.danger,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await ref.read(authControllerProvider.notifier).signOut();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      VaultRoutes.login,
      (_) => false,
    );
  }

  Future<void> _copyUserId(String userId) async {
    await Clipboard.setData(ClipboardData(text: userId));
    if (!mounted) return;
    VaultSnackBar.showSuccess(context, 'Supabase User ID copied to clipboard.');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    if (!authState.isAuthenticated || user == null) {
      _redirectIfUnauthenticated();
      return const Scaffold(
        backgroundColor: VaultColors.crispOffWhite,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    _populateFields(user);

    final dateFormat = DateFormat('MMM d, yyyy • hh:mm a');
    final body = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Identity Summary Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: VaultColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: VaultColors.hairlineBorder),
                  boxShadow: VaultShadows.card,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: VaultGradients.heroCard,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        user.initials,
                        style: VaultTheme.headingStyle(
                          fontSize: 21,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.displayName,
                            key: const Key('profile_display_name'),
                            style: VaultTheme.headingStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.displayTitle,
                            key: const Key('profile_display_title'),
                            style: VaultTheme.bodyStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: VaultColors.electricBlue,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            style: VaultTheme.bodyStyle(
                              fontSize: 12.5,
                              color: VaultColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('profile_refresh_button'),
                      tooltip: 'Sync with Supabase',
                      onPressed: authState.isLoading ? null : _handleRefresh,
                      icon: authState.isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.sync_rounded,
                              color: VaultColors.deepNavy,
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Editable Profile Card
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
                      Text(
                        'Personal Profile',
                        style: VaultTheme.headingStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Updates sync to Supabase Auth metadata and public.profiles (protected by RLS).',
                        style: VaultTheme.bodyStyle(fontSize: 12.5),
                      ),
                      const SizedBox(height: 18),
                      VaultTextField(
                        fieldKey: const Key('profile_name_field'),
                        label: 'Full Name',
                        hintText: 'Enter your full name',
                        controller: _nameController,
                        prefixIcon: Icons.person_outline_rounded,
                        validator: (v) =>
                            AuthValidators.validateFullName(v, required: true),
                      ),
                      const SizedBox(height: 14),
                      VaultTextField(
                        fieldKey: const Key('profile_title_field'),
                        label: 'Display Title / Role',
                        hintText: 'e.g. Private Vault Member',
                        controller: _titleController,
                        prefixIcon: Icons.badge_outlined,
                        validator: AuthValidators.validateDisplayTitle,
                      ),
                      const SizedBox(height: 14),
                      VaultTextField(
                        fieldKey: const Key('profile_phone_field'),
                        label: 'Phone Number (Optional)',
                        hintText: '+92 300 0000000',
                        controller: _phoneController,
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        validator: AuthValidators.validatePhone,
                      ),
                      const SizedBox(height: 20),
                      VaultPrimaryButton(
                        key: const Key('profile_save_button'),
                        label: 'Save Profile Changes',
                        icon: Icons.cloud_upload_outlined,
                        isLoading: authState.isProfileSaving,
                        onPressed: _handleSaveProfile,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Account Metadata & Security Details Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: VaultColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: VaultColors.hairlineBorder),
                  boxShadow: VaultShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Supabase Account Metadata',
                      style: VaultTheme.headingStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 14),
                    _MetadataTile(
                      label: 'Supabase User ID',
                      value: user.id,
                      trailing: IconButton(
                        tooltip: 'Copy User ID',
                        icon: const Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: VaultColors.electricBlue,
                        ),
                        onPressed: () => _copyUserId(user.id),
                      ),
                    ),
                    const Divider(height: 20),
                    _MetadataTile(
                      label: 'Email Verification',
                      value: user.isEmailVerified
                          ? 'Verified (${dateFormat.format(user.emailConfirmedAt!)})'
                          : 'Pending confirmation',
                      valueColor: user.isEmailVerified
                          ? VaultColors.success
                          : VaultColors.warning,
                    ),
                    const Divider(height: 20),
                    _MetadataTile(
                      label: 'Auth Provider',
                      value: user.authProvider.toUpperCase(),
                    ),
                    const Divider(height: 20),
                    _MetadataTile(
                      label: 'Account Created',
                      value: dateFormat.format(user.createdAt),
                    ),
                    const Divider(height: 20),
                    _MetadataTile(
                      label: 'Session Persistence',
                      value: authState.rememberSession
                          ? 'Remembered on this device'
                          : 'Current launch only',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              VaultSecondaryButton(
                key: const Key('profile_logout_button'),
                label: 'Sign Out Securely',
                icon: Icons.logout_rounded,
                isDestructive: true,
                onPressed: _confirmAndLogout,
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.embeddedInShell) {
      return body;
    }

    return Scaffold(
      backgroundColor: VaultColors.crispOffWhite,
      appBar: AppBar(
        title: const Text('Profile & Security'),
      ),
      body: SafeArea(child: body),
    );
  }
}

class _MetadataTile extends StatelessWidget {
  const _MetadataTile({
    required this.label,
    required this.value,
    this.valueColor,
    this.trailing,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: VaultTheme.bodyStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: VaultColors.inkMuted,
                ),
              ),
              const SizedBox(height: 3),
              SelectableText(
                value,
                style: VaultTheme.bodyStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? VaultColors.deepNavy,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
