import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/level_blueprints.dart';
import '../models/game_models.dart';
import '../services/storage_service.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';
import 'achievements_screen.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'levels_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final nextLevel = progress.maxUnlockedLevel;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0C152B),
              NeonPalette.obsidian,
              Color(0xFF0A1021),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top brand pill & mute quick action
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: NeonPalette.panelGlass,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: NeonPalette.cyan.withOpacity(0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 14,
                            color: NeonPalette.cyan,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'FA24-BCS-114 EDITION',
                            style: NeonTheme.display(
                              size: 10,
                              color: NeonPalette.cyan,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Settings',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.settings_rounded,
                        color: NeonPalette.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Animated 3D Hero Emblem
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final glow = 0.22 + _pulseController.value * 0.24;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 22,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF152344),
                            Color(0xFF0C1428),
                          ],
                        ),
                        border: Border.all(
                          color: NeonPalette.cyan.withOpacity(0.55),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: NeonPalette.cyan.withOpacity(glow),
                            blurRadius: 28,
                            spreadRadius: 1,
                          ),
                          BoxShadow(
                            color: NeonPalette.magenta.withOpacity(glow * 0.5),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: child,
                    );
                  },
                  child: Column(
                    children: [
                      // Mini 3D Bevel Brick Showcase Trio
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Mini3DBrickIcon(
                            label: '12',
                            color: NeonPalette.cyan,
                            width: 48,
                            height: 32,
                          ),
                          SizedBox(width: 8),
                          Mini3DBrickIcon(
                            label: '24',
                            color: NeonPalette.magenta,
                            brickType: BrickType.bomb,
                            width: 48,
                            height: 32,
                          ),
                          SizedBox(width: 8),
                          Mini3DBrickIcon(
                            label: '36',
                            color: NeonPalette.amber,
                            brickType: BrickType.armored,
                            width: 48,
                            height: 32,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'NEONFORGE',
                        textAlign: TextAlign.center,
                        style: NeonTheme.display(
                          size: 30,
                          color: NeonPalette.textPrimary,
                          letterSpacing: 3.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '3D BRICK BREAKER • 114',
                        textAlign: TextAlign.center,
                        style: NeonTheme.display(
                          size: 13,
                          color: NeonPalette.cyan,
                          letterSpacing: 2.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Precision Physics • Multi-Ball Volleys • Laser & Bomb Chains',
                        textAlign: TextAlign.center,
                        style: NeonTheme.body(
                          size: 13,
                          color: NeonPalette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Live Stats Strip
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        label: 'BEST SCORE',
                        value: '${progress.highScore}',
                        icon: Icons.emoji_events_rounded,
                        color: NeonPalette.amber,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatTile(
                        label: 'STARS',
                        value:
                            '${progress.totalStars}/${LevelBlueprints.totalLevels * 3}',
                        icon: Icons.star_rounded,
                        color: NeonPalette.cyan,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatTile(
                        label: 'STAGE',
                        value:
                            '${progress.maxUnlockedLevel}/${LevelBlueprints.totalLevels}',
                        icon: Icons.layers_rounded,
                        color: NeonPalette.magenta,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Primary Play Buttons
                NeonBevelButton(
                  label: 'PLAY CAMPAIGN',
                  subtitle:
                      'Stage $nextLevel • ${LevelBlueprints.byNumber(nextLevel).name}',
                  icon: Icons.play_arrow_rounded,
                  color: NeonPalette.cyan,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          mode: GameMode.campaign,
                          levelNumber: nextLevel,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 14),

                NeonBevelButton(
                  label: 'ENDLESS OVERDRIVE',
                  subtitle: progress.endlessBestWave > 0
                      ? 'Best Wave ${progress.endlessBestWave} • Score ${progress.endlessBestScore}'
                      : 'Infinite escalating neon brick waves',
                  icon: Icons.all_inclusive_rounded,
                  color: NeonPalette.magenta,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const GameScreen(
                          mode: GameMode.endless,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Secondary 2x2 Navigation Grid
                Row(
                  children: [
                    Expanded(
                      child: _NavTile(
                        title: 'LEVELS',
                        subtitle: '12 Blueprints',
                        icon: Icons.grid_view_rounded,
                        color: NeonPalette.lime,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const LevelsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _NavTile(
                        title: 'ACHIEVEMENTS',
                        subtitle:
                            '${progress.unlockedAchievements.length}/${AchievementCatalog.all.length} Unlocked',
                        icon: Icons.military_tech_rounded,
                        color: NeonPalette.amber,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AchievementsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _NavTile(
                        title: 'HOW TO PLAY',
                        subtitle: '3D Guide & Power-Ups',
                        icon: Icons.menu_book_rounded,
                        color: NeonPalette.cyan,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const HowToPlayScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _NavTile(
                        title: 'SETTINGS',
                        subtitle: 'Audio & Haptics',
                        icon: Icons.tune_rounded,
                        color: NeonPalette.violet,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return NeonGlassCard(
      accentColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: NeonTheme.display(size: 16, color: NeonPalette.textPrimary),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NeonTheme.body(
              size: 11,
              weight: FontWeight.w700,
              color: NeonPalette.textSecondary,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: NeonGlassCard(
        accentColor: color,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withOpacity(0.5)),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NeonTheme.display(size: 12.5, letterSpacing: 0.9),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NeonTheme.body(
                size: 12,
                color: NeonPalette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
