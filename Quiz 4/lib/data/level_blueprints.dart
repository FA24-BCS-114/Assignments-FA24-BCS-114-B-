import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/neon_theme.dart';

class AchievementCatalog {
  AchievementCatalog._();

  static const String firstBlood = 'first_blood';
  static const String multiBallMaster = 'multiball_master';
  static const String comboKing = 'combo_king';
  static const String demolitionExpert = 'demolition_expert';
  static const String endlessSurvivor = 'endless_survivor';
  static const String campaignChampion = 'campaign_champion';
  static const String brickPulverizer = 'brick_pulverizer';

  static const List<AchievementDef> all = <AchievementDef>[
    AchievementDef(
      id: firstBlood,
      title: 'First Ignition',
      description: 'Destroy 15 neon bricks in any mode.',
      icon: Icons.bolt_rounded,
      target: 15,
      accentColor: NeonPalette.cyan,
    ),
    AchievementDef(
      id: multiBallMaster,
      title: 'Multi-Ball Master',
      description: 'Command a volley of 15 or more balls at once.',
      icon: Icons.blur_on_rounded,
      target: 15,
      accentColor: NeonPalette.lime,
    ),
    AchievementDef(
      id: comboKing,
      title: 'Combo Overlord',
      description: 'Reach a 10x hit combo chain in a single turn.',
      icon: Icons.whatshot_rounded,
      target: 10,
      accentColor: NeonPalette.amber,
    ),
    AchievementDef(
      id: demolitionExpert,
      title: 'Demolition Expert',
      description: 'Detonate 5 explosive 3x3 Bomb bricks.',
      icon: Icons.local_fire_department_rounded,
      target: 5,
      accentColor: NeonPalette.crimson,
    ),
    AchievementDef(
      id: endlessSurvivor,
      title: 'Endless Survivor',
      description: 'Survive to Wave 8 in Endless Overdrive.',
      icon: Icons.all_inclusive_rounded,
      target: 8,
      accentColor: NeonPalette.magenta,
    ),
    AchievementDef(
      id: brickPulverizer,
      title: 'Forge Pulverizer',
      description: 'Shatter 250 total 3D neon bricks.',
      icon: Icons.auto_awesome_rounded,
      target: 250,
      accentColor: NeonPalette.violet,
    ),
    AchievementDef(
      id: campaignChampion,
      title: 'Campaign Champion',
      description: 'Conquer all 12 handcrafted NeonForge stages.',
      icon: Icons.emoji_events_rounded,
      target: 12,
      accentColor: NeonPalette.amber,
    ),
  ];

  static int progressFor(AchievementDef def, PlayerProgress progress) {
    switch (def.id) {
      case firstBlood:
      case brickPulverizer:
        return progress.totalBricksDestroyed;
      case multiBallMaster:
        return progress.maxBallsOwned;
      case comboKing:
        return progress.maxComboAchieved;
      case demolitionExpert:
        return progress.totalBombsTriggered;
      case endlessSurvivor:
        return progress.endlessBestWave;
      case campaignChampion:
        return progress.completedLevelsCount;
      default:
        return 0;
    }
  }
}

class LevelBlueprints {
  LevelBlueprints._();

  static const int totalLevels = 12;

  static LevelBlueprint byNumber(int levelNumber) {
    final idx = (levelNumber - 1).clamp(0, all.length - 1);
    return all[idx];
  }

  static final List<LevelBlueprint> all = <LevelBlueprint>[
    // 1. Neon Gateway
    const LevelBlueprint(
      levelNumber: 1,
      name: 'Neon Gateway',
      subtitle: 'Entry Arch & Starter Orbs',
      accentColor: NeonPalette.cyan,
      startingBalls: 6,
      parTurns: 4,
      bricks: [
        BrickSpec(row: 1, col: 1, hp: 3),
        BrickSpec(row: 1, col: 2, hp: 4),
        BrickSpec(row: 1, col: 3, hp: 5),
        BrickSpec(row: 1, col: 4, hp: 4),
        BrickSpec(row: 1, col: 5, hp: 3),
        BrickSpec(row: 2, col: 1, hp: 3),
        BrickSpec(row: 2, col: 5, hp: 3),
        BrickSpec(row: 3, col: 1, hp: 2),
        BrickSpec(row: 3, col: 3, hp: 4, type: BrickType.bomb),
        BrickSpec(row: 3, col: 5, hp: 2),
      ],
      pickups: [
        PickupSpec(row: 2, col: 3, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 2, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 4, type: PickupType.extraBall),
      ],
    ),

    // 2. Twin Towers
    const LevelBlueprint(
      levelNumber: 2,
      name: 'Twin Towers',
      subtitle: 'Dual Pillars + Plasma Beam',
      accentColor: NeonPalette.lime,
      startingBalls: 7,
      parTurns: 5,
      bricks: [
        BrickSpec(row: 1, col: 1, hp: 6),
        BrickSpec(row: 1, col: 2, hp: 6),
        BrickSpec(row: 1, col: 4, hp: 6),
        BrickSpec(row: 1, col: 5, hp: 6),
        BrickSpec(row: 2, col: 1, hp: 5),
        BrickSpec(row: 2, col: 2, hp: 5),
        BrickSpec(row: 2, col: 4, hp: 5),
        BrickSpec(row: 2, col: 5, hp: 5),
        BrickSpec(row: 3, col: 1, hp: 4),
        BrickSpec(row: 3, col: 2, hp: 4),
        BrickSpec(row: 3, col: 4, hp: 4),
        BrickSpec(row: 3, col: 5, hp: 4),
        BrickSpec(row: 4, col: 1, hp: 3),
        BrickSpec(row: 4, col: 5, hp: 3),
      ],
      pickups: [
        PickupSpec(row: 2, col: 3, type: PickupType.horizontalLaser),
        PickupSpec(row: 4, col: 3, type: PickupType.extraBall),
        PickupSpec(row: 3, col: 0, type: PickupType.extraBall),
      ],
    ),

    // 3. Cyber Pyramid
    const LevelBlueprint(
      levelNumber: 3,
      name: 'Cyber Pyramid',
      subtitle: 'Stepped Ziggurat with Bomb Core',
      accentColor: NeonPalette.amber,
      startingBalls: 8,
      parTurns: 5,
      bricks: [
        BrickSpec(row: 1, col: 3, hp: 10, type: BrickType.armored),
        BrickSpec(row: 2, col: 2, hp: 7),
        BrickSpec(row: 2, col: 3, hp: 6, type: BrickType.bomb),
        BrickSpec(row: 2, col: 4, hp: 7),
        BrickSpec(row: 3, col: 1, hp: 6),
        BrickSpec(row: 3, col: 2, hp: 8),
        BrickSpec(row: 3, col: 3, hp: 8),
        BrickSpec(row: 3, col: 4, hp: 8),
        BrickSpec(row: 3, col: 5, hp: 6),
        BrickSpec(row: 4, col: 0, hp: 5),
        BrickSpec(row: 4, col: 2, hp: 5),
        BrickSpec(row: 4, col: 4, hp: 5),
        BrickSpec(row: 4, col: 6, hp: 5),
      ],
      pickups: [
        PickupSpec(row: 4, col: 1, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 3, type: PickupType.verticalLaser),
        PickupSpec(row: 4, col: 5, type: PickupType.extraBall),
      ],
    ),

    // 4. Diamond Vault
    const LevelBlueprint(
      levelNumber: 4,
      name: 'Diamond Vault',
      subtitle: 'Armored Crystal & Blast Heart',
      accentColor: NeonPalette.magenta,
      startingBalls: 9,
      parTurns: 6,
      bricks: [
        BrickSpec(row: 0, col: 3, hp: 12, type: BrickType.armored),
        BrickSpec(row: 1, col: 2, hp: 9),
        BrickSpec(row: 1, col: 4, hp: 9),
        BrickSpec(row: 2, col: 1, hp: 9),
        BrickSpec(row: 2, col: 3, hp: 8, type: BrickType.bomb),
        BrickSpec(row: 2, col: 5, hp: 9),
        BrickSpec(row: 3, col: 2, hp: 10),
        BrickSpec(row: 3, col: 4, hp: 10),
        BrickSpec(row: 4, col: 3, hp: 12, type: BrickType.armored),
        BrickSpec(row: 1, col: 3, hp: 7),
        BrickSpec(row: 3, col: 3, hp: 7),
      ],
      pickups: [
        PickupSpec(row: 2, col: 2, type: PickupType.extraBall),
        PickupSpec(row: 2, col: 4, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 1, type: PickupType.horizontalLaser),
      ],
    ),

    // 5. Plasma Gate
    const LevelBlueprint(
      levelNumber: 5,
      name: 'Plasma Gate',
      subtitle: 'Cross-Laser Corridor',
      accentColor: NeonPalette.cyan,
      startingBalls: 10,
      parTurns: 6,
      bricks: [
        BrickSpec(row: 1, col: 0, hp: 12),
        BrickSpec(row: 1, col: 1, hp: 12),
        BrickSpec(row: 1, col: 3, hp: 14, type: BrickType.horizontalLaser),
        BrickSpec(row: 1, col: 5, hp: 12),
        BrickSpec(row: 1, col: 6, hp: 12),
        BrickSpec(row: 2, col: 1, hp: 10),
        BrickSpec(row: 2, col: 2, hp: 10),
        BrickSpec(row: 2, col: 4, hp: 10),
        BrickSpec(row: 2, col: 5, hp: 10),
        BrickSpec(row: 3, col: 0, hp: 9),
        BrickSpec(row: 3, col: 3, hp: 12, type: BrickType.verticalLaser),
        BrickSpec(row: 3, col: 6, hp: 9),
        BrickSpec(row: 4, col: 1, hp: 8),
        BrickSpec(row: 4, col: 2, hp: 8),
        BrickSpec(row: 4, col: 4, hp: 8),
        BrickSpec(row: 4, col: 5, hp: 8),
      ],
      pickups: [
        PickupSpec(row: 2, col: 3, type: PickupType.horizontalLaser),
        PickupSpec(row: 4, col: 3, type: PickupType.extraBall),
        PickupSpec(row: 3, col: 2, type: PickupType.extraBall),
      ],
    ),

    // 6. Checker Matrix
    LevelBlueprint(
      levelNumber: 6,
      name: 'Checker Matrix',
      subtitle: 'Alternating Cyber Grid',
      accentColor: NeonPalette.lime,
      startingBalls: 10,
      parTurns: 6,
      bricks: [
        for (int r = 1; r <= 4; r++)
          for (int c = 0; c < 7; c++)
            if ((r + c) % 2 == 0)
              BrickSpec(
                row: r,
                col: c,
                hp: 9 + (4 - r) * 3,
                type: (r == 2 && c == 2) || (r == 3 && c == 4)
                    ? BrickType.bomb
                    : BrickType.normal,
              ),
      ],
      pickups: const [
        PickupSpec(row: 2, col: 3, type: PickupType.extraBall),
        PickupSpec(row: 3, col: 1, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 5, type: PickupType.verticalLaser),
      ],
    ),

    // 7. Hex Core
    const LevelBlueprint(
      levelNumber: 7,
      name: 'Hex Core',
      subtitle: 'Armored Reactor Ring',
      accentColor: NeonPalette.violet,
      startingBalls: 11,
      parTurns: 6,
      bricks: [
        BrickSpec(row: 0, col: 2, hp: 18, type: BrickType.armored),
        BrickSpec(row: 0, col: 3, hp: 20, type: BrickType.armored),
        BrickSpec(row: 0, col: 4, hp: 18, type: BrickType.armored),
        BrickSpec(row: 1, col: 1, hp: 15),
        BrickSpec(row: 1, col: 5, hp: 15),
        BrickSpec(row: 2, col: 0, hp: 14),
        BrickSpec(row: 2, col: 2, hp: 12, type: BrickType.bomb),
        BrickSpec(row: 2, col: 3, hp: 24, type: BrickType.armored),
        BrickSpec(row: 2, col: 4, hp: 12, type: BrickType.bomb),
        BrickSpec(row: 2, col: 6, hp: 14),
        BrickSpec(row: 3, col: 1, hp: 14),
        BrickSpec(row: 3, col: 5, hp: 14),
        BrickSpec(row: 4, col: 2, hp: 15),
        BrickSpec(row: 4, col: 3, hp: 15),
        BrickSpec(row: 4, col: 4, hp: 15),
      ],
      pickups: [
        PickupSpec(row: 1, col: 3, type: PickupType.extraBall),
        PickupSpec(row: 3, col: 3, type: PickupType.horizontalLaser),
        PickupSpec(row: 4, col: 0, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 6, type: PickupType.extraBall),
      ],
    ),

    // 8. Fortress Wall
    LevelBlueprint(
      levelNumber: 8,
      name: 'Fortress Wall',
      subtitle: 'Breachable Bastion Ramparts',
      accentColor: NeonPalette.crimson,
      startingBalls: 12,
      parTurns: 7,
      bricks: [
        for (int c = 0; c < 7; c++)
          BrickSpec(
            row: 1,
            col: c,
            hp: 20,
            type: c.isEven ? BrickType.armored : BrickType.normal,
          ),
        for (int c = 0; c < 7; c++)
          BrickSpec(
            row: 2,
            col: c,
            hp: c == 1 || c == 5 ? 12 : 16,
            type: c == 1 || c == 5 ? BrickType.bomb : BrickType.normal,
          ),
        const BrickSpec(row: 3, col: 0, hp: 14),
        const BrickSpec(row: 3, col: 2, hp: 16),
        const BrickSpec(row: 3, col: 3, hp: 18, type: BrickType.horizontalLaser),
        const BrickSpec(row: 3, col: 4, hp: 16),
        const BrickSpec(row: 3, col: 6, hp: 14),
      ],
      pickups: const [
        PickupSpec(row: 4, col: 1, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 3, type: PickupType.verticalLaser),
        PickupSpec(row: 4, col: 5, type: PickupType.extraBall),
      ],
    ),

    // 9. Vortex Spiral
    const LevelBlueprint(
      levelNumber: 9,
      name: 'Vortex Spiral',
      subtitle: 'Diagonal Chevron Cascade',
      accentColor: NeonPalette.amber,
      startingBalls: 13,
      parTurns: 7,
      bricks: [
        BrickSpec(row: 0, col: 0, hp: 22),
        BrickSpec(row: 0, col: 6, hp: 22),
        BrickSpec(row: 1, col: 1, hp: 20),
        BrickSpec(row: 1, col: 3, hp: 24, type: BrickType.armored),
        BrickSpec(row: 1, col: 5, hp: 20),
        BrickSpec(row: 2, col: 2, hp: 18),
        BrickSpec(row: 2, col: 3, hp: 15, type: BrickType.bomb),
        BrickSpec(row: 2, col: 4, hp: 18),
        BrickSpec(row: 3, col: 1, hp: 18),
        BrickSpec(row: 3, col: 3, hp: 20, type: BrickType.verticalLaser),
        BrickSpec(row: 3, col: 5, hp: 18),
        BrickSpec(row: 4, col: 0, hp: 16),
        BrickSpec(row: 4, col: 2, hp: 16),
        BrickSpec(row: 4, col: 4, hp: 16),
        BrickSpec(row: 4, col: 6, hp: 16),
      ],
      pickups: [
        PickupSpec(row: 1, col: 2, type: PickupType.extraBall),
        PickupSpec(row: 1, col: 4, type: PickupType.extraBall),
        PickupSpec(row: 3, col: 2, type: PickupType.horizontalLaser),
        PickupSpec(row: 3, col: 4, type: PickupType.extraBall),
      ],
    ),

    // 10. Laser Citadel
    LevelBlueprint(
      levelNumber: 10,
      name: 'Laser Citadel',
      subtitle: 'Tri-Lane Emitter Grid',
      accentColor: NeonPalette.cyan,
      startingBalls: 14,
      parTurns: 7,
      bricks: [
        for (int c = 0; c < 7; c++)
          if (c != 3)
            BrickSpec(
              row: 0,
              col: c,
              hp: 26,
              type: BrickType.armored,
            ),
        const BrickSpec(row: 1, col: 1, hp: 22, type: BrickType.horizontalLaser),
        const BrickSpec(row: 1, col: 3, hp: 28, type: BrickType.armored),
        const BrickSpec(row: 1, col: 5, hp: 22, type: BrickType.horizontalLaser),
        const BrickSpec(row: 2, col: 0, hp: 20),
        const BrickSpec(row: 2, col: 2, hp: 18, type: BrickType.bomb),
        const BrickSpec(row: 2, col: 4, hp: 18, type: BrickType.bomb),
        const BrickSpec(row: 2, col: 6, hp: 20),
        const BrickSpec(row: 3, col: 1, hp: 20),
        const BrickSpec(row: 3, col: 3, hp: 22, type: BrickType.verticalLaser),
        const BrickSpec(row: 3, col: 5, hp: 20),
        const BrickSpec(row: 4, col: 2, hp: 18),
        const BrickSpec(row: 4, col: 4, hp: 18),
      ],
      pickups: const [
        PickupSpec(row: 2, col: 3, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 0, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 3, type: PickupType.horizontalLaser),
        PickupSpec(row: 4, col: 6, type: PickupType.extraBall),
      ],
    ),

    // 11. Obsidian Monolith
    LevelBlueprint(
      levelNumber: 11,
      name: 'Obsidian Monolith',
      subtitle: 'High-Density Titanium Core',
      accentColor: NeonPalette.magenta,
      startingBalls: 15,
      parTurns: 8,
      bricks: [
        for (int r = 0; r <= 3; r++)
          for (int c = 2; c <= 4; c++)
            BrickSpec(
              row: r,
              col: c,
              hp: r == 1 && c == 3 ? 38 : 26 + (3 - r) * 3,
              type: (r == 0 || r == 3) && c == 3
                  ? BrickType.armored
                  : (r == 2 && (c == 2 || c == 4))
                      ? BrickType.bomb
                      : BrickType.normal,
            ),
        const BrickSpec(row: 1, col: 0, hp: 22),
        const BrickSpec(row: 1, col: 6, hp: 22),
        const BrickSpec(row: 3, col: 0, hp: 20),
        const BrickSpec(row: 3, col: 6, hp: 20),
      ],
      pickups: const [
        PickupSpec(row: 2, col: 1, type: PickupType.extraBall),
        PickupSpec(row: 2, col: 5, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 3, type: PickupType.verticalLaser),
        PickupSpec(row: 4, col: 1, type: PickupType.extraBall),
      ],
    ),

    // 12. Boss Reactor
    const LevelBlueprint(
      levelNumber: 12,
      name: 'Boss Reactor',
      subtitle: 'Final Overdrive Mega-Core',
      accentColor: NeonPalette.crimson,
      startingBalls: 16,
      parTurns: 9,
      bricks: [
        // Top crown
        BrickSpec(row: 0, col: 1, hp: 32, type: BrickType.armored),
        BrickSpec(row: 0, col: 2, hp: 36, type: BrickType.armored),
        BrickSpec(row: 0, col: 3, hp: 48, type: BrickType.armored),
        BrickSpec(row: 0, col: 4, hp: 36, type: BrickType.armored),
        BrickSpec(row: 0, col: 5, hp: 32, type: BrickType.armored),
        // Wing shields & bombs
        BrickSpec(row: 1, col: 0, hp: 26),
        BrickSpec(row: 1, col: 2, hp: 24, type: BrickType.bomb),
        BrickSpec(row: 1, col: 3, hp: 45, type: BrickType.armored),
        BrickSpec(row: 1, col: 4, hp: 24, type: BrickType.bomb),
        BrickSpec(row: 1, col: 6, hp: 26),
        // Mid plasma conduits
        BrickSpec(row: 2, col: 0, hp: 24),
        BrickSpec(row: 2, col: 1, hp: 26, type: BrickType.horizontalLaser),
        BrickSpec(row: 2, col: 3, hp: 34, type: BrickType.verticalLaser),
        BrickSpec(row: 2, col: 5, hp: 26, type: BrickType.horizontalLaser),
        BrickSpec(row: 2, col: 6, hp: 24),
        // Lower vanguard
        BrickSpec(row: 3, col: 1, hp: 24),
        BrickSpec(row: 3, col: 2, hp: 26),
        BrickSpec(row: 3, col: 3, hp: 22, type: BrickType.bomb),
        BrickSpec(row: 3, col: 4, hp: 26),
        BrickSpec(row: 3, col: 5, hp: 24),
      ],
      pickups: [
        PickupSpec(row: 4, col: 0, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 2, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 3, type: PickupType.horizontalLaser),
        PickupSpec(row: 4, col: 4, type: PickupType.extraBall),
        PickupSpec(row: 4, col: 6, type: PickupType.extraBall),
      ],
    ),
  ];
}

class EndlessWaveGenerator {
  EndlessWaveGenerator._();

  static ({List<BrickSpec> bricks, List<PickupSpec> pickups}) generateRow({
    required int wave,
    required int cols,
    required math.Random rng,
    int row = 0,
  }) {
    final bricks = <BrickSpec>[];
    final pickups = <PickupSpec>[];

    // Pick one guaranteed column for +1 extra ball orb
    final orbCol = rng.nextInt(cols);
    pickups.add(PickupSpec(row: row, col: orbCol, type: PickupType.extraBall));

    // Optional laser pickup every 3rd wave
    int? laserCol;
    if (wave >= 2 && wave % 2 == 0) {
      final candidate = (orbCol + 2 + rng.nextInt(cols - 2)) % cols;
      if (candidate != orbCol) {
        laserCol = candidate;
        pickups.add(
          PickupSpec(
            row: row,
            col: laserCol,
            type: wave % 4 == 0
                ? PickupType.verticalLaser
                : PickupType.horizontalLaser,
          ),
        );
      }
    }

    final baseHp = math.max(2, (wave * 2.4).round());
    final fillChance = (0.58 + math.min(0.24, wave * 0.015)).clamp(0.55, 0.85);
    var placedBricks = 0;

    for (var col = 0; col < cols; col++) {
      if (col == orbCol || col == laserCol) continue;
      final mustPlace = placedBricks == 0 && col == cols - 1;
      if (!mustPlace && rng.nextDouble() > fillChance) continue;

      final roll = rng.nextDouble();
      BrickType type = BrickType.normal;
      var hp = baseHp + rng.nextInt(math.max(2, (wave * 0.8).ceil()));

      if (wave >= 3 && roll < 0.13) {
        type = BrickType.bomb;
        hp = math.max(2, (baseHp * 0.85).round());
      } else if (wave >= 4 && roll < 0.27) {
        type = BrickType.armored;
        hp = (baseHp * 1.45).round();
      } else if (wave >= 5 && roll < 0.34) {
        type = rng.nextBool()
            ? BrickType.horizontalLaser
            : BrickType.verticalLaser;
      }

      bricks.add(BrickSpec(row: row, col: col, hp: hp, type: type));
      placedBricks++;
    }

    return (bricks: bricks, pickups: pickups);
  }
}
