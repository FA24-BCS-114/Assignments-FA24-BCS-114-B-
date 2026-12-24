import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/level_blueprints.dart';
import '../models/game_models.dart';
import '../services/storage_service.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';
import 'game_screen.dart';

class LevelsScreen extends ConsumerWidget {
  const LevelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CAMPAIGN STAGES'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: NeonPalette.amber,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${progress.totalStars}/${LevelBlueprints.totalLevels * 3}',
                  style: NeonTheme.display(size: 13, color: NeonPalette.amber),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          children: [
            NeonGlassCard(
              accentColor: NeonPalette.cyan,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.layers_rounded,
                    color: NeonPalette.cyan,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Conquer all 12 handcrafted 3D geometric formations to earn 36 Stars.',
                      style: NeonTheme.body(
                        size: 13.5,
                        color: NeonPalette.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: GridView.builder(
                itemCount: LevelBlueprints.all.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, index) {
                  final bp = LevelBlueprints.all[index];
                  final unlocked = bp.levelNumber <= progress.maxUnlockedLevel;
                  final stars = progress.levelStars[bp.levelNumber] ?? 0;
                  final best = progress.levelBestScores[bp.levelNumber] ?? 0;

                  return InkWell(
                    onTap: unlocked
                        ? () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => GameScreen(
                                  mode: GameMode.campaign,
                                  levelNumber: bp.levelNumber,
                                ),
                              ),
                            );
                          }
                        : null,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: unlocked
                              ? [
                                  bp.accentColor.withOpacity(0.18),
                                  NeonPalette.panelGlass,
                                ]
                              : [
                                  NeonPalette.graphite,
                                  const Color(0xFF0A101E),
                                ],
                        ),
                        border: Border.all(
                          color: unlocked
                              ? bp.accentColor.withOpacity(0.68)
                              : NeonPalette.panelBorder.withOpacity(0.5),
                          width: 1.4,
                        ),
                        boxShadow: unlocked
                            ? [
                                BoxShadow(
                                  color: NeonPalette.darken(bp.accentColor, 0.32),
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: unlocked
                                      ? bp.accentColor.withOpacity(0.22)
                                      : NeonPalette.panelBorder.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'LVL ${bp.levelNumber.toString().padLeft(2, '0')}',
                                  style: NeonTheme.display(
                                    size: 11,
                                    color: unlocked
                                        ? bp.accentColor
                                        : NeonPalette.textSecondary,
                                  ),
                                ),
                              ),
                              Icon(
                                unlocked
                                    ? Icons.play_circle_fill_rounded
                                    : Icons.lock_rounded,
                                size: 20,
                                color: unlocked
                                    ? bp.accentColor
                                    : NeonPalette.textSecondary.withOpacity(0.55),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            bp.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NeonTheme.display(
                              size: 13,
                              color: unlocked
                                  ? NeonPalette.textPrimary
                                  : NeonPalette.textSecondary,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            bp.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NeonTheme.body(
                              size: 12,
                              color: NeonPalette.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              StarRow(stars: stars, size: 17),
                              Text(
                                best > 0 ? '$best pts' : '${bp.startingBalls} balls',
                                style: NeonTheme.body(
                                  size: 11.5,
                                  weight: FontWeight.w700,
                                  color: best > 0
                                      ? NeonPalette.amber
                                      : NeonPalette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
