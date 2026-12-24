import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/veritas_theme.dart';
import '../../core/widgets/sync_status_badge.dart';
import '../../core/widgets/veritas_card.dart';
import '../../data/models/student_record.dart';
import '../../providers/registrar_providers.dart';
import 'edit_student_screen.dart';

class StudentDetailsScreen extends ConsumerWidget {
  const StudentDetailsScreen({super.key, required this.studentId});

  final String studentId;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    StudentRecord student,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive / Soft-Delete Student?'),
        content: Text(
          'This will mark ${student.name} (${student.rollNumber}) as deleted locally using a sync tombstone '
          'and propagate the deletion to Supabase on the next sync cycle.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: VeritasPalette.statusFailed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete Student'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await ref
        .read(registrarControllerProvider.notifier)
        .deleteStudent(student.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${student.name} soft-deleted locally; tombstone queued for cloud sync.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrarControllerProvider);
    final student = state.students
        .where((item) => item.id == studentId)
        .cast<StudentRecord?>()
        .firstOrNull;

    if (student == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Student Dossier')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: VeritasCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.folder_off_outlined,
                    size: 40,
                    color: VeritasPalette.inkMuted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Student record is no longer active.',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Return to Registry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final formatter = DateFormat('MMM d, yyyy • HH:mm:ss');
    final avatarBg = VeritasPalette.avatarColorFor(student.rollNumber);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dossier'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit Student',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EditStudentScreen(student: student),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Delete Student',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: VeritasPalette.statusFailed,
            ),
            onPressed: () => _confirmDelete(context, ref, student),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: <Widget>[
          // Header Profile Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: VeritasPalette.forestDeep,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: VeritasPalette.goldBurnished.withOpacity(0.55),
                width: 1.3,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: avatarBg == VeritasPalette.forestDeep
                            ? VeritasPalette.emeraldRich
                            : avatarBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: VeritasPalette.goldBurnished,
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        student.initials,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: VeritasPalette.ivoryWarm,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            student.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: VeritasPalette.ivoryWarm,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${student.department} • Semester ${student.semester}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: VeritasPalette.goldSoft,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _HeaderPill(
                      label: 'Roll: ${student.rollNumber}',
                      icon: Icons.badge_outlined,
                    ),
                    _HeaderPill(
                      label: 'Reg: ${student.registrationNumber}',
                      icon: Icons.confirmation_number_outlined,
                    ),
                    SyncStatusBadge(status: student.syncStatus),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Academic & Contact Details Card
          VeritasCard(
            accentBarColor: VeritasPalette.emeraldRich,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const VeritasSectionHeader(
                  title: 'Academic & Contact Details',
                  subtitle: 'Verified institutional profile',
                ),
                const SizedBox(height: 14),
                _DetailRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email Address',
                  value: student.email,
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone Number',
                  value: student.phone,
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: Icons.account_balance_outlined,
                  label: 'Department',
                  value: student.department,
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: Icons.school_outlined,
                  label: 'Semester',
                  value: 'Semester ${student.semester}',
                ),
                if (student.gender != null) ...<Widget>[
                  const Divider(height: 20),
                  _DetailRow(
                    icon: Icons.wc_outlined,
                    label: 'Gender',
                    value: student.gender!,
                  ),
                ],
                if (student.address != null) ...<Widget>[
                  const Divider(height: 20),
                  _DetailRow(
                    icon: Icons.home_outlined,
                    label: 'Residential Address',
                    value: student.address!,
                  ),
                ],
                if (student.notes != null) ...<Widget>[
                  const Divider(height: 20),
                  _DetailRow(
                    icon: Icons.notes_rounded,
                    label: 'Registrar Notes',
                    value: student.notes!,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Sync Status & Version Audit Card
          VeritasCard(
            accentBarColor: VeritasPalette.goldBurnished,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                VeritasSectionHeader(
                  title: 'Sync & Version Audit',
                  subtitle: 'Offline-first reconciliation metadata',
                  trailing: SyncStatusBadge(status: student.syncStatus),
                ),
                const SizedBox(height: 14),
                _DetailRow(
                  icon: Icons.layers_outlined,
                  label: 'Record Version',
                  value: 'v${student.version}',
                ),
                const Divider(height: 18),
                _DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Enrolled (Local Time)',
                  value: formatter.format(student.createdAt.toLocal()),
                ),
                const Divider(height: 18),
                _DetailRow(
                  icon: Icons.update_rounded,
                  label: 'Last Updated',
                  value: formatter.format(student.updatedAt.toLocal()),
                ),
                const Divider(height: 18),
                _DetailRow(
                  icon: Icons.fingerprint_rounded,
                  label: 'UUID Primary Key',
                  value: student.id,
                  monospace: true,
                ),
                if (student.lastError != null &&
                    student.lastError!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: VeritasPalette.statusFailedBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: VeritasPalette.statusFailed.withOpacity(0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Last Sync Error',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: VeritasPalette.statusFailed,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          student.lastError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: VeritasPalette.statusFailed,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: VeritasPalette.statusFailed,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                          ),
                          onPressed: state.isSyncing
                              ? null
                              : () => ref
                                  .read(registrarControllerProvider.notifier)
                                  .retryFailedSyncs(),
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Retry Sync Now'),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  key: const Key('btn_edit_student_details'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => EditStudentScreen(student: student),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Student'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('btn_delete_student_details'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: VeritasPalette.statusFailed,
                    side: BorderSide(
                      color: VeritasPalette.statusFailed.withOpacity(0.5),
                    ),
                  ),
                  onPressed: () => _confirmDelete(context, ref, student),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete Student'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: VeritasPalette.forestMid,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: VeritasPalette.ivoryWarm.withOpacity(0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: VeritasPalette.goldSoft),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: VeritasPalette.ivoryWarm,
                  fontWeight: FontWeight.w700,
                  fontFeatures: VeritasTheme.tabularFigures,
                ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.monospace = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: VeritasPalette.emeraldRich),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: VeritasPalette.inkMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: VeritasPalette.inkPrimary,
                  fontWeight: FontWeight.w600,
                  fontFamily: monospace ? 'monospace' : null,
                  fontSize: monospace ? 12 : null,
                  fontFeatures: VeritasTheme.tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
