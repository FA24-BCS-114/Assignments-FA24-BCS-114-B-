import 'package:flutter/material.dart';

import '../config/supabase_config.dart';
import '../theme/vault_theme.dart';
import 'vault_primary_button.dart';
import 'vault_snackbar.dart';
import 'vault_text_field.dart';

/// Displays an unobtrusive banner when Supabase credentials are not yet supplied.
class SupabaseConfigBanner extends StatelessWidget {
  const SupabaseConfigBanner({
    super.key,
    required this.isConfigured,
    required this.onConfigureTap,
    this.hostLabel,
  });

  final bool isConfigured;
  final VoidCallback onConfigureTap;
  final String? hostLabel;

  @override
  Widget build(BuildContext context) {
    if (isConfigured) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: VaultColors.warningSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VaultColors.warning.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: VaultColors.warning,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Supabase Not Connected',
                  style: VaultTheme.bodyStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: VaultColors.deepNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pass --dart-define keys or connect your project URL & anon key locally.',
                  style: VaultTheme.bodyStyle(
                    fontSize: 11.5,
                    color: VaultColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onConfigureTap,
            style: TextButton.styleFrom(
              foregroundColor: VaultColors.deepNavy,
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: VaultColors.warning.withOpacity(0.4)),
              ),
            ),
            child: Text(
              'Connect',
              style: VaultTheme.bodyStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: VaultColors.deepNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive runtime modal to inspect or switch Supabase URL & public anon key.
/// Credentials are saved strictly to local [SharedPreferences] and never committed.
Future<bool> showSupabaseConfigDialog(
  BuildContext context, {
  required SupabaseConnectionInfo currentInfo,
  required Future<SupabaseConnectionInfo> Function(String url, String anonKey)
      onSave,
  required Future<SupabaseConnectionInfo> Function() onReset,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => _SupabaseConfigDialog(
      currentInfo: currentInfo,
      onSave: onSave,
      onReset: onReset,
    ),
  );
  return result ?? false;
}

class _SupabaseConfigDialog extends StatefulWidget {
  const _SupabaseConfigDialog({
    required this.currentInfo,
    required this.onSave,
    required this.onReset,
  });

  final SupabaseConnectionInfo currentInfo;
  final Future<SupabaseConnectionInfo> Function(String url, String anonKey)
      onSave;
  final Future<SupabaseConnectionInfo> Function() onReset;

  @override
  State<_SupabaseConfigDialog> createState() => _SupabaseConfigDialogState();
}

class _SupabaseConfigDialogState extends State<_SupabaseConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;
  late final TextEditingController _anonKeyController;
  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.currentInfo.url);
    _anonKeyController =
        TextEditingController(text: widget.currentInfo.anonKey);
  }

  @override
  void dispose() {
    _urlController.dispose();
    _anonKeyController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _errorText = null;
    });
    try {
      final info = await widget.onSave(
        _urlController.text.trim(),
        _anonKeyController.text.trim(),
      );
      if (!mounted) return;
      if (info.isReady) {
        Navigator.of(context).pop(true);
        VaultSnackBar.showSuccess(
          context,
          'Connected to Supabase (${info.maskedHost}).',
        );
      } else {
        setState(() {
          _errorText = info.initializationError ??
              'Could not initialize Supabase with the provided credentials.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e.toString().replaceFirst('FormatException: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _handleReset() async {
    setState(() {
      _saving = true;
      _errorText = null;
    });
    try {
      await widget.onReset();
      if (!mounted) return;
      Navigator.of(context).pop(true);
      VaultSnackBar.showInfo(
        context,
        'Local Supabase override cleared.',
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: VaultColors.infoSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.dns_rounded,
                        color: VaultColors.electricBlue,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Supabase Connection',
                            style: VaultTheme.headingStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            widget.currentInfo.sourceLabel,
                            style: VaultTheme.bodyStyle(
                              fontSize: 12,
                              color: VaultColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: VaultColors.crispOffWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: VaultColors.hairlineBorder),
                  ),
                  child: Text(
                    'Enter your Supabase Project URL and public anon key. Stored strictly on this device via SharedPreferences — never use a private service_role key.',
                    style: VaultTheme.bodyStyle(
                      fontSize: 12,
                      color: VaultColors.inkSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                VaultTextField(
                  label: 'Supabase Project URL',
                  hintText: 'https://your-project-ref.supabase.co',
                  controller: _urlController,
                  prefixIcon: Icons.link_rounded,
                  keyboardType: TextInputType.url,
                  validator: (value) {
                    if (!SupabaseConfig.isValidSupabaseUrl(value ?? '')) {
                      return 'Enter a valid HTTPS Supabase URL.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                VaultTextField(
                  label: 'Public Anon Key',
                  hintText: 'eyJhbGciOiJIUzI1NiIs...',
                  controller: _anonKeyController,
                  prefixIcon: Icons.vpn_key_outlined,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (!SupabaseConfig.isValidAnonKey(value ?? '')) {
                      return 'Enter a valid public anon key (not service_role).';
                    }
                    return null;
                  },
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorText!,
                    style: VaultTheme.bodyStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: VaultColors.danger,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                VaultPrimaryButton(
                  label: 'Save & Connect',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: _saving,
                  onPressed: _handleSave,
                ),
                if (widget.currentInfo.source ==
                    SupabaseConfigSource.localOverride) ...[
                  const SizedBox(height: 10),
                  VaultSecondaryButton(
                    label: 'Clear Local Override',
                    isDestructive: true,
                    onPressed: _saving ? null : _handleReset,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
