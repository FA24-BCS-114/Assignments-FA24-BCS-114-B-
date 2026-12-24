import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final settings = progress.settings;
    final notifier = ref.read(progressProvider.notifier);
    final audio = ref.read(audioServiceProvider);

    void applySettings(
      bool bgm,
      bool sfx,
      bool haptics,
      bool trajectory,
    ) {
      final updated = settings.copyWith(
        bgmEnabled: bgm,
        sfxEnabled: sfx,
        hapticsEnabled: haptics,
        trajectoryGuideEnabled: trajectory,
      );
      notifier.updateSettings(updated);
      audio.configure(bgm: bgm, sfx: sfx, haptics: haptics);
      if (sfx) {
        audio.playSfx(SfxEvent.bounce, volume: 0.6);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          NeonGlassCard(
            accentColor: NeonPalette.cyan,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AUDIO & HAPTICS',
                  style: NeonTheme.display(
                    size: 13,
                    color: NeonPalette.cyan,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                _SettingRow(
                  icon: Icons.music_note_rounded,
                  title: 'Background Music (BGM)',
                  subtitle: 'Synthwave cyber-arcade soundtrack loop',
                  value: settings.bgmEnabled,
                  onChanged: (v) => applySettings(
                    v,
                    settings.sfxEnabled,
                    settings.hapticsEnabled,
                    settings.trajectoryGuideEnabled,
                  ),
                ),
                const Divider(color: NeonPalette.panelBorder, height: 22),
                _SettingRow(
                  icon: Icons.volume_up_rounded,
                  title: 'Sound Effects (SFX)',
                  subtitle: 'Shot, bounce, brick shatter, laser & victory audio',
                  value: settings.sfxEnabled,
                  onChanged: (v) => applySettings(
                    settings.bgmEnabled,
                    v,
                    settings.hapticsEnabled,
                    settings.trajectoryGuideEnabled,
                  ),
                ),
                const Divider(color: NeonPalette.panelBorder, height: 22),
                _SettingRow(
                  icon: Icons.vibration_rounded,
                  title: 'Haptic Feedback',
                  subtitle: 'Tactile micro-impulses on collisions & explosions',
                  value: settings.hapticsEnabled,
                  onChanged: (v) => applySettings(
                    settings.bgmEnabled,
                    settings.sfxEnabled,
                    v,
                    settings.trajectoryGuideEnabled,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NeonGlassCard(
            accentColor: NeonPalette.magenta,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GAMEPLAY ASSISTS',
                  style: NeonTheme.display(
                    size: 13,
                    color: NeonPalette.magenta,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                _SettingRow(
                  icon: Icons.timeline_rounded,
                  title: 'Laser Trajectory Sight',
                  subtitle: 'Dotted glowing aim line with wall-bounce preview',
                  value: settings.trajectoryGuideEnabled,
                  onChanged: (v) => applySettings(
                    settings.bgmEnabled,
                    settings.sfxEnabled,
                    settings.hapticsEnabled,
                    v,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NeonGlassCard(
            accentColor: NeonPalette.crimson,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DATA & PROGRESS',
                  style: NeonTheme.display(
                    size: 13,
                    color: NeonPalette.crimson,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Saved locally via SharedPreferences: High Score ${progress.highScore}, ${progress.totalStars} Stars, ${progress.totalBricksDestroyed} Bricks Shattered.',
                  style: NeonTheme.body(
                    size: 13,
                    color: NeonPalette.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                NeonBevelButton(
                  compact: true,
                  label: 'RESET ALL PROGRESS',
                  icon: Icons.delete_forever_rounded,
                  color: NeonPalette.crimson,
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: NeonPalette.graphite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: NeonPalette.crimson),
                        ),
                        title: Text(
                          'RESET PROGRESS?',
                          style: NeonTheme.display(
                            size: 16,
                            color: NeonPalette.crimson,
                          ),
                        ),
                        content: Text(
                          'This clears all high scores, unlocked levels, star ratings, and achievements.',
                          style: NeonTheme.body(
                            size: 14,
                            color: NeonPalette.textSecondary,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('CANCEL'),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: NeonPalette.crimson,
                            ),
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('RESET'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await notifier.resetAllProgress();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All game progress has been reset.'),
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          NeonGlassCard(
            accentColor: NeonPalette.violet,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NEONFORGE 3D BREAKER 114',
                  style: NeonTheme.display(size: 13, color: NeonPalette.violet),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mobile Application Development — Quiz 4 • FA24-BCS-114 (Harry)\nNative Android SoundPool + MediaPlayer Audio Engine • 60 FPS Physics.',
                  style: NeonTheme.body(
                    size: 12.5,
                    color: NeonPalette.textSecondary,
                    height: 1.4,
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

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: NeonPalette.cyan, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: NeonTheme.body(
                  size: 15,
                  weight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: NeonTheme.body(
                  size: 12,
                  color: NeonPalette.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}
