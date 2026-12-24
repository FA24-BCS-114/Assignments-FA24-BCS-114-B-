import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HOW TO PLAY')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          NeonGlassCard(
            accentColor: NeonPalette.cyan,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '1. AIM & FIRE VOLLEY',
                  style: NeonTheme.display(size: 14, color: NeonPalette.cyan),
                ),
                const SizedBox(height: 8),
                Text(
                  'Drag anywhere on the 3D arena to aim the glowing dotted laser sight with live wall-bounce preview. Release to unleash your rapid-fire stream of spheres. Never let bricks descend across the crimson danger laser!',
                  style: NeonTheme.body(
                    size: 14,
                    color: NeonPalette.textSecondary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          NeonGlassCard(
            accentColor: NeonPalette.magenta,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '2. 3D BEVELED BRICK TYPES',
                  style: NeonTheme.display(size: 14, color: NeonPalette.magenta),
                ),
                const SizedBox(height: 12),
                const _GuideBrickRow(
                  icon: Mini3DBrickIcon(
                    label: '12',
                    color: NeonPalette.cyan,
                  ),
                  title: 'Neon Energy Brick',
                  desc:
                      'Color shifts dynamically by remaining HP. Fractures appear as it takes damage.',
                ),
                const SizedBox(height: 12),
                const _GuideBrickRow(
                  icon: Mini3DBrickIcon(
                    label: '30',
                    color: Color(0xFF4C6B9E),
                    brickType: BrickType.armored,
                  ),
                  title: 'Armored Titanium Block',
                  desc:
                      'Reinforced corner-rivet shell with high durability and bonus destruction points.',
                ),
                const SizedBox(height: 12),
                const _GuideBrickRow(
                  icon: Mini3DBrickIcon(
                    label: '8',
                    color: NeonPalette.crimson,
                    brickType: BrickType.bomb,
                  ),
                  title: '3x3 Plasma Bomb Brick',
                  desc:
                      'Triggers a massive 3x3 shockwave blast damaging every adjacent brick!',
                ),
                const SizedBox(height: 12),
                const _GuideBrickRow(
                  icon: Mini3DBrickIcon(
                    label: 'LASER',
                    color: NeonPalette.cyan,
                    brickType: BrickType.horizontalLaser,
                  ),
                  title: 'Laser Emitter Block',
                  desc:
                      'Unleashes a high-energy row or column plasma beam slicing through multiple blocks.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          NeonGlassCard(
            accentColor: NeonPalette.lime,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '3. ORBS & TACTICAL BOOSTERS',
                  style: NeonTheme.display(size: 14, color: NeonPalette.lime),
                ),
                const SizedBox(height: 10),
                const _BulletItem(
                  icon: Icons.add_circle_rounded,
                  color: NeonPalette.lime,
                  title: '+1 Extra Ball Orbs',
                  desc:
                      'Hit glowing green orbs on the board to permanently expand your multi-ball volley.',
                ),
                const SizedBox(height: 10),
                const _BulletItem(
                  icon: Icons.local_fire_department_rounded,
                  color: NeonPalette.amber,
                  title: '2x Fireball Booster',
                  desc:
                      'Ignites all balls in solar gold to deal double damage for an entire turn.',
                ),
                const SizedBox(height: 10),
                const _BulletItem(
                  icon: Icons.flash_on_rounded,
                  color: NeonPalette.crimson,
                  title: 'Row Blast & +5 Ball Surge',
                  desc:
                      'Clear the lowest danger row instantly or add +5 balls on demand. Use 2x Speed & Recall anytime!',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideBrickRow extends StatelessWidget {
  const _GuideBrickRow({
    required this.icon,
    required this.title,
    required this.desc,
  });

  final Widget icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        icon,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: NeonTheme.body(size: 15, weight: FontWeight.w700),
              ),
              Text(
                desc,
                style: NeonTheme.body(
                  size: 12.5,
                  color: NeonPalette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BulletItem extends StatelessWidget {
  const _BulletItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.desc,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: color.withOpacity(0.16),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.5)),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: NeonTheme.body(size: 15, weight: FontWeight.w700),
              ),
              Text(
                desc,
                style: NeonTheme.body(
                  size: 12.5,
                  color: NeonPalette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
