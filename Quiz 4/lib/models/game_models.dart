import 'package:flutter/material.dart';

enum GameMode { campaign, endless }

enum BrickType {
  normal,
  armored,
  bomb,
  horizontalLaser,
  verticalLaser,
}

enum PickupType {
  extraBall,
  horizontalLaser,
  verticalLaser,
}

enum GamePhase {
  aiming,
  firing,
  paused,
  victory,
  gameOver,
}

class Brick {
  Brick({
    required this.id,
    required this.row,
    required this.col,
    required this.hp,
    required this.maxHp,
    this.type = BrickType.normal,
    this.hitFlash = 0.0,
  });

  final int id;
  int row;
  int col;
  int hp;
  final int maxHp;
  final BrickType type;
  double hitFlash;

  bool get isDestroyed => hp <= 0;
  double get damageRatio => maxHp > 0 ? (1.0 - (hp / maxHp)).clamp(0.0, 1.0) : 0;

  Brick copy() => Brick(
        id: id,
        row: row,
        col: col,
        hp: hp,
        maxHp: maxHp,
        type: type,
        hitFlash: hitFlash,
      );
}

class BoardPickup {
  BoardPickup({
    required this.id,
    required this.row,
    required this.col,
    required this.type,
    this.collected = false,
    this.triggeredThisTurn = false,
  });

  final int id;
  int row;
  int col;
  final PickupType type;
  bool collected;
  bool triggeredThisTurn;

  BoardPickup copy() => BoardPickup(
        id: id,
        row: row,
        col: col,
        type: type,
        collected: collected,
        triggeredThisTurn: triggeredThisTurn,
      );
}

class Ball {
  Ball({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    this.radius = 7.5,
    this.active = true,
    this.returned = false,
    this.fireball = false,
    List<Offset>? trail,
  }) : trail = trail ?? <Offset>[];

  double x;
  double y;
  double vx;
  double vy;
  final double radius;
  bool active;
  bool returned;
  bool fireball;
  final List<Offset> trail;
}

class DebrisParticle {
  DebrisParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.angle,
    required this.vAngle,
    required this.color,
    required this.life,
    required this.maxLife,
  });

  double x;
  double y;
  double vx;
  double vy;
  final double size;
  double angle;
  final double vAngle;
  final Color color;
  double life;
  final double maxLife;

  double get opacity => (life / maxLife).clamp(0.0, 1.0);
}

class ShockwaveRing {
  ShockwaveRing({
    required this.x,
    required this.y,
    required this.maxRadius,
    required this.color,
    required this.life,
    required this.maxLife,
  });

  final double x;
  final double y;
  final double maxRadius;
  final Color color;
  double life;
  final double maxLife;

  double get progress => (1.0 - (life / maxLife)).clamp(0.0, 1.0);
  double get currentRadius => 8.0 + (maxRadius - 8.0) * progress;
  double get opacity => (life / maxLife).clamp(0.0, 1.0);
}

class LaserBeamFx {
  LaserBeamFx({
    required this.horizontal,
    required this.position,
    required this.color,
    required this.life,
    required this.maxLife,
  });

  final bool horizontal;
  final double position;
  final Color color;
  double life;
  final double maxLife;

  double get opacity => (life / maxLife).clamp(0.0, 1.0);
}

class FloatingPopup {
  FloatingPopup({
    required this.x,
    required this.y,
    required this.text,
    required this.color,
    required this.life,
    required this.maxLife,
    this.scale = 1.0,
  });

  double x;
  double y;
  final String text;
  final Color color;
  double life;
  final double maxLife;
  final double scale;

  double get opacity => (life / maxLife).clamp(0.0, 1.0);
}

class BrickSpec {
  const BrickSpec({
    required this.row,
    required this.col,
    required this.hp,
    this.type = BrickType.normal,
  });

  final int row;
  final int col;
  final int hp;
  final BrickType type;
}

class PickupSpec {
  const PickupSpec({
    required this.row,
    required this.col,
    required this.type,
  });

  final int row;
  final int col;
  final PickupType type;
}

class LevelBlueprint {
  const LevelBlueprint({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.accentColor,
    required this.startingBalls,
    required this.parTurns,
    required this.bricks,
    required this.pickups,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final Color accentColor;
  final int startingBalls;
  final int parTurns;
  final List<BrickSpec> bricks;
  final List<PickupSpec> pickups;
}

class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.target,
    required this.accentColor,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int target;
  final Color accentColor;
}

class GameSettings {
  const GameSettings({
    this.bgmEnabled = true,
    this.sfxEnabled = true,
    this.hapticsEnabled = true,
    this.trajectoryGuideEnabled = true,
  });

  final bool bgmEnabled;
  final bool sfxEnabled;
  final bool hapticsEnabled;
  final bool trajectoryGuideEnabled;

  GameSettings copyWith({
    bool? bgmEnabled,
    bool? sfxEnabled,
    bool? hapticsEnabled,
    bool? trajectoryGuideEnabled,
  }) {
    return GameSettings(
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      trajectoryGuideEnabled:
          trajectoryGuideEnabled ?? this.trajectoryGuideEnabled,
    );
  }
}

class PlayerProgress {
  const PlayerProgress({
    this.highScore = 0,
    this.endlessBestScore = 0,
    this.endlessBestWave = 0,
    this.maxUnlockedLevel = 1,
    this.levelStars = const <int, int>{},
    this.levelBestScores = const <int, int>{},
    this.totalBricksDestroyed = 0,
    this.totalBombsTriggered = 0,
    this.maxComboAchieved = 0,
    this.maxBallsOwned = 5,
    this.unlockedAchievements = const <String>{},
    this.settings = const GameSettings(),
  });

  final int highScore;
  final int endlessBestScore;
  final int endlessBestWave;
  final int maxUnlockedLevel;
  final Map<int, int> levelStars;
  final Map<int, int> levelBestScores;
  final int totalBricksDestroyed;
  final int totalBombsTriggered;
  final int maxComboAchieved;
  final int maxBallsOwned;
  final Set<String> unlockedAchievements;
  final GameSettings settings;

  int get totalStars =>
      levelStars.values.fold<int>(0, (sum, stars) => sum + stars);

  int get completedLevelsCount => levelStars.length;

  PlayerProgress copyWith({
    int? highScore,
    int? endlessBestScore,
    int? endlessBestWave,
    int? maxUnlockedLevel,
    Map<int, int>? levelStars,
    Map<int, int>? levelBestScores,
    int? totalBricksDestroyed,
    int? totalBombsTriggered,
    int? maxComboAchieved,
    int? maxBallsOwned,
    Set<String>? unlockedAchievements,
    GameSettings? settings,
  }) {
    return PlayerProgress(
      highScore: highScore ?? this.highScore,
      endlessBestScore: endlessBestScore ?? this.endlessBestScore,
      endlessBestWave: endlessBestWave ?? this.endlessBestWave,
      maxUnlockedLevel: maxUnlockedLevel ?? this.maxUnlockedLevel,
      levelStars: levelStars ?? this.levelStars,
      levelBestScores: levelBestScores ?? this.levelBestScores,
      totalBricksDestroyed: totalBricksDestroyed ?? this.totalBricksDestroyed,
      totalBombsTriggered: totalBombsTriggered ?? this.totalBombsTriggered,
      maxComboAchieved: maxComboAchieved ?? this.maxComboAchieved,
      maxBallsOwned: maxBallsOwned ?? this.maxBallsOwned,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      settings: settings ?? this.settings,
    );
  }
}
