import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/vault_routes.dart';
import '../../../../core/theme/vault_theme.dart';
import '../../../../core/widgets/vault_logo_painter.dart';
import '../../../../core/widgets/vault_primary_button.dart';
import '../../../../core/widgets/vault_snackbar.dart';
import '../../../auth/domain/entities/vault_user.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../profile/presentation/screens/profile_screen.dart';

/// Strictly route-guarded authenticated shell hosting the Home Dashboard
/// and Profile & Security tabs with a top security status pill.
class HomeDashboardScreen extends ConsumerStatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  ConsumerState<HomeDashboardScreen> createState() =>
      _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  int _selectedTab = 0;
  bool _redirectScheduled = false;

  void _redirectToLogin() {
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

  Future<void> _copyUserId(String userId) async {
    await Clipboard.setData(ClipboardData(text: userId));
    if (!mounted) return;
    VaultSnackBar.showSuccess(
      context,
      'Supabase User ID copied to clipboard.',
    );
  }

  Future<void> _refreshAccount() async {
    final ok = await ref.read(authControllerProvider.notifier).refreshProfile();
    if (!mounted) return;
    final state = ref.read(authControllerProvider);
    if (ok) {
      VaultSnackBar.showSuccess(
        context,
        state.successMessage ?? 'Session data refreshed.',
      );
    } else if (state.errorMessage != null) {
      VaultSnackBar.showError(context, state.errorMessage!);
    }
  }

  Future<void> _confirmAndLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: VaultColors.dangerSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: VaultColors.danger,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Confirm Sign Out',
                style: VaultTheme.headingStyle(fontSize: 17),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to end your authenticated VaultID 114 session?',
          style: VaultTheme.bodyStyle(fontSize: 14, height: 1.45),
        ),
        actions: [
          TextButton(
            key: const Key('logout_cancel_button'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Stay Signed In'),
          ),
          ElevatedButton(
            key: const Key('logout_confirm_button'),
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
    VaultSnackBar.showInfo(context, 'Signed out securely.');
    Navigator.of(context).pushNamedAndRemoveUntil(
      VaultRoutes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;

    // Strict route guard: never render dashboard content to unauthenticated callers.
    if (!authState.isAuthenticated || user == null) {
      _redirectToLogin();
      return const Scaffold(
        backgroundColor: VaultColors.crispOffWhite,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: VaultColors.crispOffWhite,
      appBar: AppBar(
        backgroundColor: VaultColors.crispOffWhite,
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: Row(
          children: [
            const VaultCrestLogo(size: 34, animateRing: false),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedTab == 0 ? 'VaultID 114' : 'Profile & Security',
                  style: VaultTheme.headingStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Authenticated Session',
                  style: VaultTheme.bodyStyle(
                    fontSize: 11,
                    color: VaultColors.inkMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Top Security Status Pill
          Container(
            key: const Key('top_security_status_pill'),
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: user.isEmailVerified
                  ? VaultColors.successSoft
                  : VaultColors.warningSoft,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: (user.isEmailVerified
                        ? VaultColors.success
                        : VaultColors.warning)
                    .withOpacity(0.32),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: user.isEmailVerified
                        ? VaultColors.success
                        : VaultColors.warning,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  user.isEmailVerified ? 'Protected' : 'Unverified',
                  style: VaultTheme.bodyStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: user.isEmailVerified
                        ? VaultColors.success
                        : VaultColors.warning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTab,
          children: [
            _DashboardOverviewTab(
              user: user,
              rememberSession: authState.rememberSession,
              isRefreshing: authState.isLoading,
              onCopyUserId: () => _copyUserId(user.id),
              onRefresh: _refreshAccount,
              onNavigateProfile: () => setState(() => _selectedTab = 1),
              onLogout: _confirmAndLogout,
            ),
            ProfileScreen(
              embeddedInShell: true,
              onRequestLogout: _confirmAndLogout,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: VaultColors.surfaceWhite,
          border: Border(
            top: BorderSide(color: VaultColors.hairlineBorder, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          key: const Key('vault_bottom_nav'),
          currentIndex: _selectedTab,
          onTap: (index) => setState(() => _selectedTab = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Home Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.verified_user_outlined),
              activeIcon: Icon(Icons.verified_user_rounded),
              label: 'Profile & Security',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardOverviewTab extends StatelessWidget {
  const _DashboardOverviewTab({
    required this.user,
    required this.rememberSession,
    required this.isRefreshing,
    required this.onCopyUserId,
    required this.onRefresh,
    required this.onNavigateProfile,
    required this.onLogout,
  });

  final VaultUser user;
  final bool rememberSession;
  final bool isRefreshing;
  final VoidCallback onCopyUserId;
  final VoidCallback onRefresh;
  final VoidCallback onNavigateProfile;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final createdFormatted =
        DateFormat('MMM d, yyyy • hh:mm a').format(user.createdAt);
    final lastSignInFormatted = user.lastSignInAt != null
        ? DateFormat('MMM d, yyyy • hh:mm a').format(user.lastSignInAt!)
        : 'Current session';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Signature Deep-Navy-to-Electric-Blue Hero Identity Card
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: VaultGradients.heroCard,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: VaultShadows.card,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: VaultColors.softCyan.withOpacity(0.45),
                            ),
                          ),
                          child: Text(
                            user.initials,
                            style: VaultTheme.headingStyle(
                              fontSize: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back,',
                                style: VaultTheme.bodyStyle(
                                  fontSize: 12.5,
                                  color: Colors.white.withOpacity(0.75),
                                ),
                              ),
                              Text(
                                user.displayName,
                                key: const Key('dashboard_welcome_name'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VaultTheme.headingStyle(
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          key: const Key('verification_status_badge'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: (user.isEmailVerified
                                    ? VaultColors.success
                                    : VaultColors.warning)
                                .withOpacity(0.22),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: (user.isEmailVerified
                                      ? VaultColors.softCyan
                                      : VaultColors.warning)
                                  .withOpacity(0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                user.isEmailVerified
                                    ? Icons.verified_rounded
                                    : Icons.schedule_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                user.isEmailVerified ? 'Verified' : 'Pending',
                                style: VaultTheme.bodyStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.14),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AUTHENTICATED EMAIL',
                            style: VaultTheme.bodyStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: VaultColors.softCyan,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            key: const Key('dashboard_user_email'),
                            style: VaultTheme.bodyStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SUPABASE USER ID',
                                      style: VaultTheme.bodyStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: VaultColors.softCyan,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      user.id,
                                      key: const Key('dashboard_user_id'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: VaultTheme.bodyStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withOpacity(0.92),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Material(
                                color: Colors.white.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(10),
                                child: InkWell(
                                  key: const Key('copy_user_id_button'),
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: onCopyUserId,
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.copy_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'Copy',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Account Details Card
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
                    Row(
                      children: [
                        Text(
                          'Account Identity Record',
                          style: VaultTheme.headingStyle(fontSize: 16),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Refresh from Supabase',
                          onPressed: isRefreshing ? null : onRefresh,
                          icon: isRefreshing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(
                                  Icons.refresh_rounded,
                                  size: 20,
                                  color: VaultColors.electricBlue,
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _DetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Account Created',
                      value: createdFormatted,
                    ),
                    const Divider(height: 22),
                    _DetailRow(
                      icon: Icons.history_toggle_off_rounded,
                      label: 'Last Sign-In',
                      value: lastSignInFormatted,
                    ),
                    const Divider(height: 22),
                    _DetailRow(
                      icon: Icons.mark_email_read_outlined,
                      label: 'Email Verification Status',
                      value: user.isEmailVerified
                          ? 'Confirmed & Active'
                          : 'Verification Pending',
                      accentColor: user.isEmailVerified
                          ? VaultColors.success
                          : VaultColors.warning,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Session Security Summary Card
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: VaultColors.infoSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.security_rounded,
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
                                'Session Security Summary',
                                style: VaultTheme.headingStyle(fontSize: 15.5),
                              ),
                              Text(
                                'Supabase PKCE Auth + Postgres RLS active',
                                style: VaultTheme.bodyStyle(
                                  fontSize: 12,
                                  color: VaultColors.inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        const _SecurityPill(
                          icon: Icons.vpn_lock_rounded,
                          label: 'PKCE Auth Flow',
                        ),
                        const _SecurityPill(
                          icon: Icons.table_rows_outlined,
                          label: 'RLS Profile Guard',
                        ),
                        _SecurityPill(
                          icon: rememberSession
                              ? Icons.bookmark_added_outlined
                              : Icons.timer_outlined,
                          label: rememberSession
                              ? 'Remember Session: ON'
                              : 'Ephemeral Session',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Quick Navigation & Logout Actions
              VaultPrimaryButton(
                key: const Key('dashboard_manage_profile_button'),
                label: 'Manage Profile & Security',
                icon: Icons.manage_accounts_outlined,
                useNavyStyle: true,
                onPressed: onNavigateProfile,
              ),
              const SizedBox(height: 12),
              VaultSecondaryButton(
                key: const Key('dashboard_logout_button'),
                label: 'Sign Out',
                icon: Icons.logout_rounded,
                isDestructive: true,
                onPressed: onLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.accentColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: VaultColors.crispOffWhite,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: accentColor ?? VaultColors.deepNavy,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: VaultTheme.bodyStyle(
                  fontSize: 12,
                  color: VaultColors.inkMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: VaultTheme.bodyStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: accentColor ?? VaultColors.deepNavy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SecurityPill extends StatelessWidget {
  const _SecurityPill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: VaultColors.crispOffWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: VaultColors.hairlineBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: VaultColors.electricBlue),
          const SizedBox(width: 6),
          Text(
            label,
            style: VaultTheme.bodyStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: VaultColors.deepNavy,
            ),
          ),
        ],
      ),
    );
  }
}
