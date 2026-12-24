import 'package:flutter/material.dart';

import '../../../core/theme/veritas_theme.dart';
import '../../../core/widgets/sync_status_badge.dart';
import '../../../core/widgets/veritas_card.dart';
import '../../../data/models/student_record.dart';

class StudentRecordCard extends StatelessWidget {
  const StudentRecordCard({
    super.key,
    required this.student,
    required this.onTap,
    this.compact = false,
  });

  final StudentRecord student;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatarBg = VeritasPalette.avatarColorFor(student.rollNumber);

    return VeritasCard(
      onTap: onTap,
      padding: EdgeInsets.all(compact ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: compact ? 42 : 46,
                height: compact ? 42 : 46,
                decoration: BoxDecoration(
                  color: avatarBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: VeritasPalette.goldBurnished.withOpacity(0.55),
                    width: 1.2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  student.initials,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: VeritasPalette.ivoryWarm,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            student.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: VeritasPalette.inkPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SyncStatusBadge(
                          status: student.syncStatus,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        _MetaTag(
                          icon: Icons.badge_outlined,
                          label: student.rollNumber,
                          strong: true,
                        ),
                        _MetaTag(
                          icon: Icons.confirmation_number_outlined,
                          label: student.registrationNumber,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!compact) ...<Widget>[
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: VeritasPalette.emeraldSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    student.department,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: VeritasPalette.forestDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: VeritasPalette.goldSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Semester ${student.semester}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: VeritasPalette.forestDeep,
                      fontWeight: FontWeight.w700,
                      fontFeatures: VeritasTheme.tabularFigures,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                const Icon(
                  Icons.mail_outline_rounded,
                  size: 14,
                  color: VeritasPalette.inkMuted,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    student.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: VeritasPalette.inkSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.phone_outlined,
                  size: 14,
                  color: VeritasPalette.inkMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  student.phone,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: VeritasPalette.inkSecondary,
                    fontFeatures: VeritasTheme.tabularFigures,
                  ),
                ),
              ],
            ),
          ] else ...<Widget>[
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '${student.department} • Semester ${student.semester}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: VeritasPalette.inkSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: VeritasPalette.inkMuted,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({
    required this.icon,
    required this.label,
    this.strong = false,
  });

  final IconData icon;
  final String label;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          icon,
          size: 13,
          color: strong ? VeritasPalette.emeraldRich : VeritasPalette.inkMuted,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: strong
                    ? VeritasPalette.forestDeep
                    : VeritasPalette.inkSecondary,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                fontFeatures: VeritasTheme.tabularFigures,
              ),
        ),
      ],
    );
  }
}
