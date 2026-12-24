import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/academic_constants.dart';
import '../../core/theme/veritas_theme.dart';
import '../../core/widgets/academic_crest.dart';
import '../../core/widgets/veritas_card.dart';
import '../../providers/registrar_providers.dart';
import '../students/add_student_screen.dart';
import '../students/student_details_screen.dart';
import '../students/widgets/student_record_card.dart';
import 'widgets/semester_distribution_chart.dart';

class MainDashboardScreen extends ConsumerWidget {
  const MainDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrarControllerProvider);
    final controller = ref.read(registrarControllerProvider.notifier);
    final stats = state.stats;
    final theme = Theme.of(context);
    final lastSyncLabel = state.preferences.lastSyncAt != null
        ? DateFormat('MMM d, HH:mm')
            .format(state.preferences.lastSyncAt!.toLocal())
        : 'Not synced yet';

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            const AcademicCrest(size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AcademicConstants.appName,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: VeritasPalette.forestDeep,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Registrar Dashboard • ${AcademicConstants.studentRegistration}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: VeritasPalette.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _ConnectivityPill(
              isOnline: state.isOnline,
              cloudConfigured: state.cloudConfig.isConfigured,
              isSyncing: state.isSyncing,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: VeritasPalette.forestDeep,
        onRefresh: () => controller.syncNow(reason: 'Dashboard pull refresh'),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            // Executive Institutional Summary Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: VeritasPalette.forestDeep,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: VeritasPalette.goldBurnished.withOpacity(0.55),
                  width: 1.2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: VeritasPalette.forestMid,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'OFFLINE-FIRST ACADEMIC LEDGER',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: VeritasPalette.goldSoft,
                            letterSpacing: 0.7,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Last sync: $lastSyncLabel',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: VeritasPalette.ivoryWarm.withOpacity(0.8),
                          fontFeatures: VeritasTheme.tabularFigures,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Office of the Registrar',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: VeritasPalette.ivoryWarm,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.cloudConfig.isConfigured
                        ? 'SQLite primary ledger active • Cloud target: ${state.cloudConfig.maskedHost}'
                        : 'SQLite primary ledger active • Configure Supabase in Settings to enable cloud sync.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: VeritasPalette.ivoryWarm.withOpacity(0.82),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Inline Quick Search Shortcut
                  InkWell(
                    key: const Key('dashboard_quick_search_bar'),
                    onTap: () => controller.setSelectedTab(2),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: VeritasPalette.ivoryWarm,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: VeritasPalette.parchmentBorder,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.search_rounded,
                            color: VeritasPalette.forestDeep,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Quick search students by Name, Roll No, or Reg No...',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: VeritasPalette.inkMuted,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.tune_rounded,
                            color: VeritasPalette.goldBurnished,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Quick Actions Bar
            Row(
              children: <Widget>[
                Expanded(
                  child: _QuickActionButton(
                    key: const Key('btn_dashboard_add_student'),
                    icon: Icons.person_add_alt_1_rounded,
                    label: 'Add Student',
                    accent: VeritasPalette.forestDeep,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AddStudentScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionButton(
                    key: const Key('btn_dashboard_manual_sync'),
                    icon: Icons.sync_rounded,
                    label: state.isSyncing ? 'Syncing...' : 'Manual Sync',
                    accent: VeritasPalette.emeraldRich,
                    onTap: state.isSyncing
                        ? null
                        : () async {
                            final summary = await controller.syncNow(
                              reason: 'Dashboard manual sync',
                            );
                            if (!context.mounted) return;
                            final msg = summary.wasSkipped
                                ? summary.skippedReason!
                                : 'Sync complete: ${summary.uploaded} uploaded, ${summary.pulled} pulled, ${summary.failed} failed.';
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(msg)),
                            );
                          },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionButton(
                    key: const Key('btn_dashboard_search_registry'),
                    icon: Icons.manage_search_rounded,
                    label: 'Search Registry',
                    accent: VeritasPalette.goldBurnished,
                    onTap: () => controller.setSelectedTab(2),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Academic Registry KPIs
            const VeritasSectionHeader(
              title: 'Registry Metrics',
              subtitle: 'Live SQLite enrollment & department telemetry',
            ),
            const SizedBox(height: 12),

            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 720 ? 4 : 2;
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: constraints.maxWidth >= 720 ? 1.45 : 1.5,
                  children: <Widget>[
                    _KpiMetricCard(
                      label: 'Total Students',
                      value: '${stats.totalStudents}',
                      icon: Icons.groups_rounded,
                      accent: VeritasPalette.forestDeep,
                    ),
                    _KpiMetricCard(
                      label: 'Active Students',
                      value: '${stats.activeStudents}',
                      icon: Icons.verified_outlined,
                      accent: VeritasPalette.emeraldRich,
                    ),
                    _KpiMetricCard(
                      label: 'Recently Added (7d)',
                      value: '${stats.recentlyAdded7d}',
                      icon: Icons.trending_up_rounded,
                      accent: VeritasPalette.goldBurnished,
                    ),
                    _KpiMetricCard(
                      label: 'Total Departments',
                      value: '${stats.totalDepartments}',
                      icon: Icons.account_balance_outlined,
                      accent: VeritasPalette.forestMid,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 18),

            // Sync Status Counters Strip
            VeritasSectionHeader(
              title: 'Cloud Sync Health',
              subtitle: 'Real-time local queue status',
              trailing: TextButton(
                onPressed: () => controller.setSelectedTab(3),
                child: const Text('Sync Center'),
              ),
            ),
            const SizedBox(height: 10),

            Row(
              children: <Widget>[
                Expanded(
                  child: _SyncMiniCounter(
                    label: 'Synced',
                    value: stats.syncedRecords,
                    fg: VeritasPalette.statusSynced,
                    bg: VeritasPalette.statusSyncedBg,
                    icon: Icons.cloud_done_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SyncMiniCounter(
                    label: 'Pending',
                    value: stats.pendingSyncs,
                    fg: VeritasPalette.statusPending,
                    bg: VeritasPalette.statusPendingBg,
                    icon: Icons.schedule_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SyncMiniCounter(
                    label: 'Failed',
                    value: stats.failedSyncs,
                    fg: VeritasPalette.statusFailed,
                    bg: VeritasPalette.statusFailedBg,
                    icon: Icons.error_outline_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Semester Distribution CustomPainter Chart
            VeritasCard(
              accentBarColor: VeritasPalette.forestDeep,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const VeritasSectionHeader(
                    title: 'Semester Distribution',
                    subtitle: 'Active enrollment spread across Semesters 1–8',
                  ),
                  const SizedBox(height: 14),
                  SemesterDistributionChart(
                    distribution: stats.semesterDistribution,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Recent Student Records
            VeritasSectionHeader(
              title: 'Recent Student Records',
              subtitle: 'Latest enrollments & edits',
              trailing: TextButton(
                onPressed: () => controller.setSelectedTab(1),
                child: const Text('View All'),
              ),
            ),
            const SizedBox(height: 10),

            if (state.recentStudents.isEmpty)
              VeritasCard(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.menu_book_outlined,
                      color: VeritasPalette.goldBurnished,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Your registry ledger is empty',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: VeritasPalette.forestDeep,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Use "Add Student" above to enroll your first student record.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              ...state.recentStudents.map(
                (student) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: StudentRecordCard(
                    student: student,
                    compact: true,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              StudentDetailsScreen(studentId: student.id),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConnectivityPill extends StatelessWidget {
  const _ConnectivityPill({
    required this.isOnline,
    required this.cloudConfigured,
    required this.isSyncing,
  });

  final bool isOnline;
  final bool cloudConfigured;
  final bool isSyncing;

  @override
  Widget build(BuildContext context) {
    final (String text, Color fg, Color bg, IconData icon) = isSyncing
        ? (
            'Syncing',
            VeritasPalette.statusSyncing,
            VeritasPalette.statusSyncingBg,
            Icons.sync_rounded,
          )
        : !cloudConfigured
            ? (
                'Local Only',
                VeritasPalette.goldBurnished,
                VeritasPalette.goldSoft,
                Icons.storage_rounded,
              )
            : isOnline
                ? (
                    'Online',
                    VeritasPalette.statusSynced,
                    VeritasPalette.statusSyncedBg,
                    Icons.wifi_rounded,
                  )
                : (
                    'Offline',
                    VeritasPalette.statusPending,
                    VeritasPalette.statusPendingBg,
                    Icons.wifi_off_rounded,
                  );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withOpacity(0.32)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return VeritasCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
      child: Column(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: VeritasPalette.inkPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _KpiMetricCard extends StatelessWidget {
  const _KpiMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return VeritasCard(
      accentBarColor: accent,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: VeritasPalette.inkSecondary,
                  ),
                ),
              ),
              Icon(icon, size: 18, color: accent),
            ],
          ),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: VeritasPalette.forestDeep,
              fontWeight: FontWeight.w800,
              fontFeatures: VeritasTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncMiniCounter extends StatelessWidget {
  const _SyncMiniCounter({
    required this.label,
    required this.value,
    required this.fg,
    required this.bg,
    required this.icon,
  });

  final String label;
  final int value;
  final Color fg;
  final Color bg;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withOpacity(0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: theme.textTheme.titleLarge?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
              fontFeatures: VeritasTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
