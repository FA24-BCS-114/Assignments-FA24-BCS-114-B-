import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/level_blueprints.dart';
import '../services/storage_service.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final unlockedCount = progress.unlockedAchievements.length;

    return Scaffold(
      appBar: AppBar(title: const Text('ACHIEVEMENTS')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          NeonGlassCard(
            accentColor: NeonPalette.amber,
            child: Row(
              children: [
                const Icon(
                  Icons.military_tech_rounded,
                  size: 38,
                  color: NeonPalette.amber,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MEDALS UNLOCKED: $unlockedCount / ${AchievementCatalog.all.length}',
                        style: NeonTheme.display(
                          size: 14,
                          color: NeonPalette.amber,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total Bricks Shattered: ${progress.totalBricksDestroyed} • Max Combo: ${progress.maxComboAchieved}x',
                        style: NeonTheme.body(
                          size: 13,
                          color: NeonPalette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...AchievementCatalog.all.map((def) {
            final current = AchievementCatalog.progressFor(def, progress);
            final unlocked = progress.unlockedAchievements.contains(def.id) ||
                current >= def.target;
            final ratio = (current / def.target).clamp(0.0, 1.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NeonGlassCard(
                accentColor: unlocked ? def.accentColor : NeonPalette.panelBorder,
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: (unlocked
                                ? def.accentColor
                                : NeonPalette.panelBorder)
                            .withOpacity(0.18),
                        border: Border.all(
                          color: unlocked
                              ? def.accentColor
                              : NeonPalette.panelBorder,
                        ),
                      ),
                      child: Icon(
                        def.icon,
                        color: unlocked
                            ? def.accentColor
                            : NeonPalette.textSecondary,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  def.title,
                                  style: NeonTheme.display(
                                    size: 13.5,
                                    color: unlocked
                                        ? NeonPalette.textPrimary
                                        : NeonPalette.textSecondary,
                                  ),
                                ),
                              ),
                              if (unlocked)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: def.accentColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'UNLOCKED',
                                    style: NeonTheme.display(
                                      size: 9.5,
                                      color: def.accentColor,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            def.description,
                            style: NeonTheme.body(
                              size: 12.5,
                              color: NeonPalette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 7,
                                    backgroundColor: NeonPalette.obsidian,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      unlocked
                                          ? def.accentColor
                                          : NeonPalette.cyan,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${current.clamp(0, def.target)}/${def.target}',
                                style: NeonTheme.display(
                                  size: 10.5,
                                  color: NeonPalette.textSecondary,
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
            );
          }),
        ],
      ),
    );
  }
}
