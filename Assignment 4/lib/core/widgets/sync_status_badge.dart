import 'package:flutter/material.dart';

import '../../data/models/student_record.dart';
import '../theme/veritas_theme.dart';

class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final SyncStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, IconData icon) = switch (status) {
      SyncStatus.synced => (
          VeritasPalette.statusSynced,
          VeritasPalette.statusSyncedBg,
          Icons.cloud_done_rounded,
        ),
      SyncStatus.pending => (
          VeritasPalette.statusPending,
          VeritasPalette.statusPendingBg,
          Icons.schedule_rounded,
        ),
      SyncStatus.syncing => (
          VeritasPalette.statusSyncing,
          VeritasPalette.statusSyncingBg,
          Icons.sync_rounded,
        ),
      SyncStatus.failed => (
          VeritasPalette.statusFailed,
          VeritasPalette.statusFailedBg,
          Icons.error_outline_rounded,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withOpacity(0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: compact ? 13 : 14, color: fg),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.15,
                ),
          ),
        ],
      ),
    );
  }
}
