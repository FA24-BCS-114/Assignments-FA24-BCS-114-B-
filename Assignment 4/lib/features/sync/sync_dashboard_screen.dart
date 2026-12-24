import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/veritas_theme.dart';
import '../../core/widgets/veritas_card.dart';
import '../../data/models/sync_log_entry.dart';
import '../../providers/registrar_providers.dart';

class SyncDashboardScreen extends ConsumerStatefulWidget {
  const SyncDashboardScreen({super.key});

  @override
  ConsumerState<SyncDashboardScreen> createState() =>
      _SyncDashboardScreenState();
}

class _SyncDashboardScreenState extends ConsumerState<SyncDashboardScreen> {
  SyncLogStatus? _logFilter;

  Future<void> _confirmClearLogs() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Synchronization Logs?'),
        content: const Text(
          'This removes historical sync audit entries from SQLite without affecting any student records.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear Logs'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(registrarControllerProvider.notifier).clearSyncLogs();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registrarControllerProvider);
    final controller = ref.read(registrarControllerProvider.notifier);
    final stats = state.stats;
    final theme = Theme.of(context);
    final timeFormat = DateFormat('MMM d, HH:mm:ss');

    final filteredLogs = _logFilter == null
        ? state.syncLogs
        : state.syncLogs.where((log) => log.status == _logFilter).toList();

    final lastSyncText = state.preferences.lastSyncAt != null
        ? timeFormat.format(state.preferences.lastSyncAt!.toLocal())
        : 'Never synced';

    final (String bannerTitle, String bannerSub, Color bannerBg, Color bannerFg, IconData bannerIcon) =
        !state.cloudConfig.isConfigured
            ? (
                'Cloud Sync Not Configured',
                'Open Settings to configure Supabase URL & public anon key, or pass --dart-define.',
                VeritasPalette.goldSoft,
                VeritasPalette.forestDeep,
                Icons.cloud_off_rounded,
              )
            : state.isSyncing
                ? (
                    'Synchronization In Progress',
                    'Reconciling local SQLite queue with ${state.cloudConfig.maskedHost}...',
                    VeritasPalette.statusSyncingBg,
                    VeritasPalette.statusSyncing,
                    Icons.sync_rounded,
                  )
                : state.isOnline
                    ? (
                        'Connected • Cloud Ready',
                        'Endpoint: ${state.cloudConfig.maskedHost} • Auto-sync ${state.preferences.autoSyncEnabled ? 'ON' : 'OFF'}',
                        VeritasPalette.statusSyncedBg,
                        VeritasPalette.statusSynced,
                        Icons.cloud_done_rounded,
                      )
                    : (
                        'Offline Mode Active',
                        'All student edits are safely saved to SQLite and will auto-sync when connectivity returns.',
                        VeritasPalette.statusPendingBg,
                        VeritasPalette.statusPending,
                        Icons.wifi_off_rounded,
                      );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sync Center'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Open Cloud Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => controller.setSelectedTab(4),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: VeritasPalette.forestDeep,
        onRefresh: () => controller.syncNow(reason: 'Sync Center refresh'),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            // Status Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: bannerBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: bannerFg.withOpacity(0.32)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: bannerFg.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(bannerIcon, color: bannerFg, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          bannerTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: bannerFg,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          bannerSub,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: VeritasPalette.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Last successful sync: $lastSyncText',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: VeritasPalette.inkSecondary,
                            fontWeight: FontWeight.w700,
                            fontFeatures: VeritasTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Real-time 4-tile Status Counts Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.85,
              children: <Widget>[
                _SyncCounterTile(
                  label: 'Pending',
                  count: stats.pendingSyncs,
                  fg: VeritasPalette.statusPending,
                  bg: VeritasPalette.statusPendingBg,
                  icon: Icons.schedule_rounded,
                ),
                _SyncCounterTile(
                  label: 'Syncing',
                  count: stats.syncingCount,
                  fg: VeritasPalette.statusSyncing,
                  bg: VeritasPalette.statusSyncingBg,
                  icon: Icons.sync_rounded,
                ),
                _SyncCounterTile(
                  label: 'Synced',
                  count: stats.syncedRecords,
                  fg: VeritasPalette.statusSynced,
                  bg: VeritasPalette.statusSyncedBg,
                  icon: Icons.cloud_done_rounded,
                ),
                _SyncCounterTile(
                  label: 'Failed',
                  count: stats.failedSyncs,
                  fg: VeritasPalette.statusFailed,
                  bg: VeritasPalette.statusFailedBg,
                  icon: Icons.error_outline_rounded,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Action Buttons: Manual Sync Now + Retry Failed Sync
            Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('btn_manual_sync_now'),
                    onPressed: state.isSyncing
                        ? null
                        : () async {
                            final summary = await controller.syncNow(
                              reason: 'Manual Sync Now',
                            );
                            if (!context.mounted) return;
                            final msg = summary.wasSkipped
                                ? summary.skippedReason!
                                : 'Uploaded ${summary.uploaded}, pulled ${summary.pulled}, conflicts ${summary.conflictsResolved}, failed ${summary.failed}.';
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(msg)),
                            );
                          },
                    icon: state.isSyncing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.sync_rounded),
                    label: Text(
                      state.isSyncing ? 'Syncing...' : 'Manual Sync Now',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('btn_retry_failed_sync'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: VeritasPalette.statusFailed,
                      side: BorderSide(
                        color: VeritasPalette.statusFailed.withOpacity(0.45),
                      ),
                    ),
                    onPressed: state.isSyncing || stats.failedSyncs == 0
                        ? null
                        : () async {
                            final summary =
                                await controller.retryFailedSyncs();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Retry finished: ${summary.uploaded} recovered, ${summary.failed} still failed.',
                                ),
                              ),
                            );
                          },
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text('Retry Failed (${stats.failedSyncs})'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Logs Header & Filter Chips
            VeritasSectionHeader(
              title: 'Synchronization Logs',
              subtitle: 'Chronological audit trail (${filteredLogs.length})',
              trailing: state.syncLogs.isNotEmpty
                  ? TextButton(
                      onPressed: _confirmClearLogs,
                      child: const Text('Clear Logs'),
                    )
                  : null,
            ),
            const SizedBox(height: 10),

            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                ChoiceChip(
                  label: const Text('All'),
                  selected: _logFilter == null,
                  selectedColor: VeritasPalette.forestDeep,
                  labelStyle: theme.textTheme.labelSmall?.copyWith(
                    color: _logFilter == null
                        ? Colors.white
                        : VeritasPalette.inkPrimary,
                  ),
                  onSelected: (_) => setState(() => _logFilter = null),
                ),
                ...SyncLogStatus.values.map((st) {
                  final selected = _logFilter == st;
                  return ChoiceChip(
                    label: Text(st.label),
                    selected: selected,
                    selectedColor: VeritasPalette.forestDeep,
                    labelStyle: theme.textTheme.labelSmall?.copyWith(
                      color:
                          selected ? Colors.white : VeritasPalette.inkPrimary,
                    ),
                    onSelected: (_) => setState(() => _logFilter = st),
                  );
                }),
              ],
            ),

            const SizedBox(height: 12),

            if (filteredLogs.isEmpty)
              VeritasCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: <Widget>[
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 36,
                      color: VeritasPalette.goldBurnished,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No synchronization logs yet',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: VeritasPalette.forestDeep,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Local CRUD actions, background syncs, conflicts, and retries appear here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              )
            else
              ...filteredLogs.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SyncLogTile(entry: entry, timeFormat: timeFormat),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SyncCounterTile extends StatelessWidget {
  const _SyncCounterTile({
    required this.label,
    required this.count,
    required this.fg,
    required this.bg,
    required this.icon,
  });

  final String label;
  final int count;
  final Color fg;
  final Color bg;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: VeritasPalette.surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fg.withOpacity(0.32)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: fg, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  '$count',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w800,
                    fontFeatures: VeritasTheme.tabularFigures,
                  ),
                ),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: VeritasPalette.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncLogTile extends StatelessWidget {
  const _SyncLogTile({required this.entry, required this.timeFormat});

  final SyncLogEntry entry;
  final DateFormat timeFormat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (Color fg, Color bg, IconData icon) = switch (entry.status) {
      SyncLogStatus.success => (
          VeritasPalette.statusSynced,
          VeritasPalette.statusSyncedBg,
          Icons.check_circle_outline_rounded,
        ),
      SyncLogStatus.failed => (
          VeritasPalette.statusFailed,
          VeritasPalette.statusFailedBg,
          Icons.error_outline_rounded,
        ),
      SyncLogStatus.info => (
          entry.operation == SyncOperation.conflict
              ? VeritasPalette.statusPending
              : VeritasPalette.forestDeep,
          entry.operation == SyncOperation.conflict
              ? VeritasPalette.statusPendingBg
              : VeritasPalette.emeraldSoft,
          entry.operation == SyncOperation.conflict
              ? Icons.merge_type_rounded
              : Icons.info_outline_rounded,
        ),
    };

    return VeritasCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        entry.operation.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (entry.studentName != null &&
                        entry.studentName!.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          entry.studentName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: VeritasPalette.inkPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    Text(
                      timeFormat.format(entry.timestamp.toLocal()),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: VeritasPalette.inkMuted,
                        fontFeatures: VeritasTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  entry.message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: VeritasPalette.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
