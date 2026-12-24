import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../data/level_blueprints.dart';
import '../models/game_models.dart';
import '../services/audio_service.dart';
import '../theme/neon_theme.dart';

class BreakerEngine extends ChangeNotifier {
  BreakerEngine({
    required this.mode,
    this.levelNumber = 1,
    AudioService? audio,
    int? randomSeed,
    this.onMatchEnded,
  })  : _audio = audio,
        _rng = math.Random(randomSeed ?? DateTime.now().millisecondsSinceEpoch) {
    _initSession();
  }

  static const double arenaWidth = 420.0;
  static const double arenaHeight = 580.0;
  static const int cols = 7;
  static const int rows = 10;
  static const int dangerRow = 9;
  static const double sidePadding = 10.0;
  static const double topPadding = 14.0;
  static const double cellGap = 6.0;
  static const double ballRadius = 7.5;
  static const double ballSpeed = 620.0;
  static const double launchInterval = 0.058;

  static double get cellWidth =>
      (arenaWidth - sidePadding * 2 - cellGap * (cols - 1)) / cols;
  static double get cellHeight => 44.0;
  static double get dangerLineY =>
      topPadding + dangerRow * (cellHeight + cellGap) - 3.0;
  static double get launcherY => arenaHeight - 20.0;

  final GameMode mode;
  int levelNumber;
  final AudioService? _audio;
  final math.Random _rng;
  final void Function(BreakerEngine engine)? onMatchEnded;

  GamePhase phase = GamePhase.aiming;
  GamePhase _phaseBeforePause = GamePhase.aiming;

  late LevelBlueprint? currentBlueprint;

  final List<Brick> bricks = <Brick>[];
  final List<BoardPickup> pickups = <BoardPickup>[];
  final List<Ball> balls = <Ball>[];
  final List<DebrisParticle> particles = <DebrisParticle>[];
  final List<ShockwaveRing> shockwaves = <ShockwaveRing>[];
  final List<LaserBeamFx> laserBeams = <LaserBeamFx>[];
  final List<FloatingPopup> popups = <FloatingPopup>[];

  int _nextId = 1;

  // Player & turn metrics
  int score = 0;
  int wave = 1;
  int turnsTaken = 0;
  int ownedBalls = 6;
  int pendingExtraBalls = 0;
  int turnCombo = 0;
  int maxCombo = 0;
  int bricksDestroyedCount = 0;
  int bombsTriggeredCount = 0;
  int maxBallsAchieved = 6;
  int earnedStars = 0;

  // Launcher & aiming state
  double launcherX = arenaWidth / 2;
  double? nextLauncherX;
  bool isAiming = false;
  double aimAngle = -math.pi / 2; // Straight up default
  List<Offset> trajectoryPoints = <Offset>[];

  // Firing queue
  int _ballsRemainingToLaunch = 0;
  double _launchTimer = 0.0;
  double _launchDirX = 0.0;
  double _launchDirY = -1.0;

  // Controls & Tactical Boosters
  bool fastForward = false;
  bool fireballActive = false;
  int fireballCharges = 2;
  int ballSurgeCharges = 2;
  int rowBlastCharges = 2;

  // Screen shake & visual clock
  double screenShake = 0.0;
  double elapsedClock = 0.0;
  bool _endCallbackFired = false;

  int get activeBallsInFlight =>
      balls.where((b) => b.active).length + _ballsRemainingToLaunch;

  double get speedMultiplier => fastForward ? 2.0 : 1.0;

  void _initSession() {
    bricks.clear();
    pickups.clear();
    balls.clear();
    particles.clear();
    shockwaves.clear();
    laserBeams.clear();
    popups.clear();

    score = 0;
    wave = 1;
    turnsTaken = 0;
    pendingExtraBalls = 0;
    turnCombo = 0;
    maxCombo = 0;
    bricksDestroyedCount = 0;
    bombsTriggeredCount = 0;
    earnedStars = 0;
    launcherX = arenaWidth / 2;
    nextLauncherX = null;
    isAiming = false;
    aimAngle = -math.pi / 2;
    trajectoryPoints = <Offset>[];
    _ballsRemainingToLaunch = 0;
    _launchTimer = 0.0;
    fastForward = false;
    fireballActive = false;
    fireballCharges = 2;
    ballSurgeCharges = 2;
    rowBlastCharges = 2;
    screenShake = 0.0;
    phase = GamePhase.aiming;
    _endCallbackFired = false;

    if (mode == GameMode.campaign) {
      final bp = LevelBlueprints.byNumber(levelNumber);
      currentBlueprint = bp;
      ownedBalls = bp.startingBalls;
      maxBallsAchieved = ownedBalls;

      for (final spec in bp.bricks) {
        bricks.add(
          Brick(
            id: _nextId++,
            row: spec.row,
            col: spec.col,
            hp: spec.hp,
            maxHp: spec.hp,
            type: spec.type,
          ),
        );
      }
      for (final p in bp.pickups) {
        pickups.add(
          BoardPickup(
            id: _nextId++,
            row: p.row,
            col: p.col,
            type: p.type,
          ),
        );
      }
    } else {
      currentBlueprint = null;
      ownedBalls = 6;
      maxBallsAchieved = ownedBalls;
      // Spawn initial 2 waves for immediate action
      _spawnEndlessWaveRow(row: 1, waveNum: 1);
      _spawnEndlessWaveRow(row: 0, waveNum: 2);
      wave = 2;
    }

    notifyListeners();
  }

  void restart({int? newLevel}) {
    if (newLevel != null) {
      levelNumber = newLevel.clamp(1, LevelBlueprints.totalLevels);
    }
    _initSession();
  }

  Rect brickRect(int row, int col) {
    final left = sidePadding + col * (cellWidth + cellGap);
    final top = topPadding + row * (cellHeight + cellGap);
    return Rect.fromLTWH(left, top, cellWidth, cellHeight);
  }

  Offset cellCenter(int row, int col) => brickRect(row, col).center;

  void beginAim(Offset arenaPos) {
    if (phase != GamePhase.aiming) return;
    isAiming = true;
    updateAim(arenaPos);
  }

  void updateAim(Offset arenaPos) {
    if (phase != GamePhase.aiming) return;
    isAiming = true;
    final dx = arenaPos.dx - launcherX;
    final dy = arenaPos.dy - launcherY;
    // If user drags below launcher (slingshot pull), invert vector; otherwise aim toward touch
    double angle;
    if (dy > 14.0) {
      angle = math.atan2(-dy, -dx);
    } else {
      angle = math.atan2(dy, dx);
    }
    setAimAngle(angle);
  }

  void setAimAngle(double rawAngle) {
    // Clamp strictly upward between -168 deg and -12 deg so balls never loop horizontally
    const minAngle = -math.pi + 0.21;
    const maxAngle = -0.21;
    aimAngle = rawAngle.clamp(minAngle, maxAngle);
    isAiming = true;
    _computeTrajectoryPreview();
    notifyListeners();
  }

  void cancelAim() {
    isAiming = false;
    trajectoryPoints = <Offset>[];
    notifyListeners();
  }

  void fireVolley() {
    if (phase != GamePhase.aiming) return;
    isAiming = false;
    trajectoryPoints = <Offset>[];

    phase = GamePhase.firing;
    turnsTaken++;
    turnCombo = 0;
    nextLauncherX = null;
    balls.clear();

    _launchDirX = math.cos(aimAngle);
    _launchDirY = math.sin(aimAngle);
    _ballsRemainingToLaunch = ownedBalls;
    _launchTimer = 0.0;

    // Launch first ball immediately for crisp responsiveness
    _launchOneBall();
    notifyListeners();
  }

  void _launchOneBall() {
    if (_ballsRemainingToLaunch <= 0) return;
    _ballsRemainingToLaunch--;
    balls.add(
      Ball(
        x: launcherX,
        y: launcherY,
        vx: _launchDirX * ballSpeed,
        vy: _launchDirY * ballSpeed,
        radius: ballRadius,
        fireball: fireballActive,
      ),
    );
    _audio?.playSfx(SfxEvent.shoot, volume: 0.55);
  }

  void _computeTrajectoryPreview() {
    final points = <Offset>[];
    var x = launcherX;
    var y = launcherY;
    var dx = math.cos(aimAngle);
    var dy = math.sin(aimAngle);
    points.add(Offset(x, y));

    const step = 4.0;
    var bounces = 0;
    const maxDistance = 760.0;
    var traveled = 0.0;

    while (traveled < maxDistance && bounces <= 1) {
      x += dx * step;
      y += dy * step;
      traveled += step;

      // Wall bounce left/right
      if (x <= ballRadius) {
        x = ballRadius;
        dx = dx.abs();
        points.add(Offset(x, y));
        bounces++;
        continue;
      } else if (x >= arenaWidth - ballRadius) {
        x = arenaWidth - ballRadius;
        dx = -dx.abs();
        points.add(Offset(x, y));
        bounces++;
        continue;
      }

      // Ceiling bounce
      if (y <= ballRadius) {
        y = ballRadius;
        dy = dy.abs();
        points.add(Offset(x, y));
        bounces++;
        continue;
      }

      // Stop preview at first brick intersection
      var hitBrick = false;
      for (final brick in bricks) {
        if (brick.isDestroyed) continue;
        final rect = brickRect(brick.row, brick.col);
        final closestX = x.clamp(rect.left, rect.right);
        final closestY = y.clamp(rect.top, rect.bottom);
        final distSq = (x - closestX) * (x - closestX) +
            (y - closestY) * (y - closestY);
        if (distSq <= ballRadius * ballRadius) {
          points.add(Offset(x, y));
          hitBrick = true;
          break;
        }
      }
      if (hitBrick) break;
    }

    if (points.length == 1 || (points.last - Offset(x, y)).distance > 4) {
      points.add(Offset(x, y));
    }
    trajectoryPoints = points;
  }

  /// Main simulation step (called at 60fps from Ticker or directly from unit tests).
  void step(double dt) {
    final clampedDt = dt.clamp(0.0, 0.05);
    elapsedClock += clampedDt;

    if (phase == GamePhase.paused ||
        phase == GamePhase.victory ||
        phase == GamePhase.gameOver) {
      _updateFxOnly(clampedDt);
      notifyListeners();
      return;
    }

    // Decay screen shake and brick hit flashes
    if (screenShake > 0) {
      screenShake = math.max(0.0, screenShake - clampedDt * 28.0);
    }
    for (final b in bricks) {
      if (b.hitFlash > 0) {
        b.hitFlash = math.max(0.0, b.hitFlash - clampedDt * 5.5);
      }
    }

    _updateFxOnly(clampedDt);

    if (phase == GamePhase.firing) {
      final simDt = clampedDt * speedMultiplier;

      // Staggered ball launcher stream
      if (_ballsRemainingToLaunch > 0) {
        _launchTimer += simDt;
        while (_launchTimer >= launchInterval && _ballsRemainingToLaunch > 0) {
          _launchTimer -= launchInterval;
          _launchOneBall();
        }
      }

      // Move active balls with sub-stepping to prevent tunneling
      const maxMove = ballRadius * 0.65;
      final subSteps = math.max(1, ((ballSpeed * simDt) / maxMove).ceil());
      final subDt = simDt / subSteps;

      for (final ball in balls) {
        if (!ball.active) continue;

        for (var s = 0; s < subSteps; s++) {
          if (!ball.active) break;
          _stepBall(ball, subDt);
        }

        // Record trail point once per frame
        if (ball.active) {
          ball.trail.add(Offset(ball.x, ball.y));
          if (ball.trail.length > 10) {
            ball.trail.removeAt(0);
          }
        }
      }

      // Check turn completion
      final anyActive = balls.any((b) => b.active);
      if (!anyActive && _ballsRemainingToLaunch == 0) {
        _finishTurn();
      }
    }

    notifyListeners();
  }

  void _stepBall(Ball ball, double dt) {
    ball.x += ball.vx * dt;
    ball.y += ball.vy * dt;

    // Left / Right walls
    if (ball.x - ball.radius < 0) {
      ball.x = ball.radius;
      ball.vx = ball.vx.abs();
      _ensureNonHorizontal(ball);
      _audio?.playSfx(SfxEvent.bounce, volume: 0.4);
    } else if (ball.x + ball.radius > arenaWidth) {
      ball.x = arenaWidth - ball.radius;
      ball.vx = -ball.vx.abs();
      _ensureNonHorizontal(ball);
      _audio?.playSfx(SfxEvent.bounce, volume: 0.4);
    }

    // Top wall
    if (ball.y - ball.radius < 0) {
      ball.y = ball.radius;
      ball.vy = ball.vy.abs();
      _ensureNonHorizontal(ball);
      _audio?.playSfx(SfxEvent.bounce, volume: 0.4);
    }

    // Bottom return line
    if (ball.y >= launcherY + 6.0 && ball.vy > 0) {
      ball.y = launcherY;
      ball.active = false;
      ball.returned = true;
      ball.trail.clear();
      nextLauncherX ??= ball.x.clamp(24.0, arenaWidth - 24.0);
      return;
    }

    // Pickup checks (non-bouncing pass-through sensors)
    for (final pickup in pickups) {
      if (pickup.collected) continue;
      final center = cellCenter(pickup.row, pickup.col);
      final dx = ball.x - center.dx;
      final dy = ball.y - center.dy;
      const pickupR = 14.0;
      if (dx * dx + dy * dy <= (ball.radius + pickupR) * (ball.radius + pickupR)) {
        _triggerPickup(pickup, center);
      }
    }

    // Brick circle-vs-AABB collision
    for (final brick in bricks) {
      if (brick.isDestroyed) continue;
      final rect = brickRect(brick.row, brick.col);

      final closestX = ball.x.clamp(rect.left, rect.right);
      final closestY = ball.y.clamp(rect.top, rect.bottom);
      final dx = ball.x - closestX;
      final dy = ball.y - closestY;
      final distSq = dx * dx + dy * dy;

      if (distSq <= ball.radius * ball.radius) {
        // Compute accurate reflection normal
        if (distSq > 0.0001) {
          final dist = math.sqrt(distSq);
          final nx = dx / dist;
          final ny = dy / dist;
          final overlap = ball.radius - dist;
          ball.x += nx * overlap;
          ball.y += ny * overlap;

          if (nx.abs() > ny.abs()) {
            ball.vx = nx > 0 ? ball.vx.abs() : -ball.vx.abs();
          } else {
            ball.vy = ny > 0 ? ball.vy.abs() : -ball.vy.abs();
          }
        } else {
          // Ball center inside rect fallback: push out along minimal axis
          final overlapLeft = (ball.x - rect.left).abs();
          final overlapRight = (rect.right - ball.x).abs();
          final overlapTop = (ball.y - rect.top).abs();
          final overlapBottom = (rect.bottom - ball.y).abs();
          final minX = math.min(overlapLeft, overlapRight);
          final minY = math.min(overlapTop, overlapBottom);
          if (minX < minY) {
            ball.vx = -ball.vx;
          } else {
            ball.vy = -ball.vy;
          }
        }

        _ensureNonHorizontal(ball);

        final damage = ball.fireball ? 2 : 1;
        _damageBrick(brick, damage, hitPos: Offset(closestX, closestY));
        break; // At most one brick collision per sub-step
      }
    }
  }

  void _ensureNonHorizontal(Ball ball) {
    final speed = math.sqrt(ball.vx * ball.vx + ball.vy * ball.vy);
    if (speed <= 0.01) return;
    const minVyRatio = 0.14;
    if (ball.vy.abs() < speed * minVyRatio) {
      final signY = ball.vy >= 0 ? 1.0 : -1.0;
      final signX = ball.vx >= 0 ? 1.0 : -1.0;
      ball.vy = signY * speed * minVyRatio;
      ball.vx = signX * math.sqrt(math.max(0.0, speed * speed - ball.vy * ball.vy));
    }
  }

  void _triggerPickup(BoardPickup pickup, Offset center) {
    if (pickup.type == PickupType.extraBall) {
      pickup.collected = true;
      pendingExtraBalls++;
      final totalProjected = ownedBalls + pendingExtraBalls;
      if (totalProjected > maxBallsAchieved) {
        maxBallsAchieved = totalProjected;
      }
      _audio?.playSfx(SfxEvent.powerup, volume: 0.8);
      shockwaves.add(
        ShockwaveRing(
          x: center.dx,
          y: center.dy,
          maxRadius: 34,
          color: NeonPalette.lime,
          life: 0.35,
          maxLife: 0.35,
        ),
      );
      popups.add(
        FloatingPopup(
          x: center.dx,
          y: center.dy - 10,
          text: '+1 BALL',
          color: NeonPalette.lime,
          life: 0.85,
          maxLife: 0.85,
        ),
      );
    } else if (pickup.type == PickupType.horizontalLaser) {
      pickup.triggeredThisTurn = true;
      _fireLaser(horizontal: true, row: pickup.row, col: pickup.col);
    } else if (pickup.type == PickupType.verticalLaser) {
      pickup.triggeredThisTurn = true;
      _fireLaser(horizontal: false, row: pickup.row, col: pickup.col);
    }
  }

  void _fireLaser({
    required bool horizontal,
    required int row,
    required int col,
    int damage = 2,
  }) {
    final center = cellCenter(row, col);
    final beamColor = horizontal ? NeonPalette.cyan : NeonPalette.magenta;
    laserBeams.add(
      LaserBeamFx(
        horizontal: horizontal,
        position: horizontal ? center.dy : center.dx,
        color: beamColor,
        life: 0.32,
        maxLife: 0.32,
      ),
    );
    _audio?.playSfx(SfxEvent.powerup, volume: 0.75);

    final targets = bricks
        .where((b) =>
            !b.isDestroyed && (horizontal ? b.row == row : b.col == col))
        .toList();
    for (final target in targets) {
      _damageBrick(
        target,
        damage,
        hitPos: cellCenter(target.row, target.col),
        fromChain: true,
      );
    }
  }

  void _damageBrick(
    Brick brick,
    int damage, {
    required Offset hitPos,
    bool fromChain = false,
  }) {
    if (brick.isDestroyed) return;

    brick.hp = math.max(0, brick.hp - damage);
    brick.hitFlash = 1.0;

    turnCombo++;
    if (turnCombo > maxCombo) {
      maxCombo = turnCombo;
    }

    final comboMult = 1 + (turnCombo ~/ 5).clamp(0, 6);
    final points = (damage * 10 * comboMult);
    score += points;

    if (brick.isDestroyed) {
      bricksDestroyedCount++;
      final bonus = brick.type == BrickType.armored ? 80 : 30;
      score += bonus * comboMult;
      _audio?.playSfx(SfxEvent.breakBrick, volume: 0.8);

      final rect = brickRect(brick.row, brick.col);
      final baseColor = brick.type == BrickType.bomb
          ? NeonPalette.crimson
          : NeonPalette.hpTierColor(brick.maxHp);
      _spawnDebris(rect.center, baseColor, count: 10);

      popups.add(
        FloatingPopup(
          x: rect.center.dx,
          y: rect.center.dy,
          text: turnCombo >= 5 && turnCombo % 3 == 0
              ? 'x$comboMult COMBO!'
              : '+${points + bonus * comboMult}',
          color: turnCombo >= 5 ? NeonPalette.amber : baseColor,
          life: 0.78,
          maxLife: 0.78,
          scale: turnCombo >= 5 ? 1.18 : 1.0,
        ),
      );

      // Special brick destruction triggers
      if (brick.type == BrickType.bomb) {
        _detonateBomb(brick);
      } else if (brick.type == BrickType.horizontalLaser && !fromChain) {
        _fireLaser(horizontal: true, row: brick.row, col: brick.col, damage: 4);
      } else if (brick.type == BrickType.verticalLaser && !fromChain) {
        _fireLaser(horizontal: false, row: brick.row, col: brick.col, damage: 4);
      }
    } else {
      _audio?.playSfx(SfxEvent.bounce, volume: 0.5);
      _spawnDebris(hitPos, NeonPalette.hpTierColor(brick.hp), count: 3);
    }
  }

  void _detonateBomb(Brick bombBrick) {
    bombsTriggeredCount++;
    screenShake = 9.0;
    final center = cellCenter(bombBrick.row, bombBrick.col);
    shockwaves.add(
      ShockwaveRing(
        x: center.dx,
        y: center.dy,
        maxRadius: 96.0,
        color: NeonPalette.crimson,
        life: 0.45,
        maxLife: 0.45,
      ),
    );
    _spawnDebris(center, NeonPalette.amber, count: 16);
    popups.add(
      FloatingPopup(
        x: center.dx,
        y: center.dy - 14,
        text: 'BOOM 3x3!',
        color: NeonPalette.crimson,
        life: 0.95,
        maxLife: 0.95,
        scale: 1.25,
      ),
    );

    final blastDamage = math.max(5, wave * 2 + 3);
    final neighbors = bricks
        .where((b) =>
            !b.isDestroyed &&
            b.id != bombBrick.id &&
            (b.row - bombBrick.row).abs() <= 1 &&
            (b.col - bombBrick.col).abs() <= 1)
        .toList();

    for (final neighbor in neighbors) {
      _damageBrick(
        neighbor,
        blastDamage,
        hitPos: cellCenter(neighbor.row, neighbor.col),
        fromChain: true,
      );
    }
  }

  void _spawnDebris(Offset origin, Color color, {int count = 8}) {
    for (var i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * math.pi * 2;
      final speed = 70 + _rng.nextDouble() * 190;
      particles.add(
        DebrisParticle(
          x: origin.dx + (_rng.nextDouble() - 0.5) * 14,
          y: origin.dy + (_rng.nextDouble() - 0.5) * 10,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed - 40,
          size: 4.5 + _rng.nextDouble() * 5.0,
          angle: _rng.nextDouble() * math.pi,
          vAngle: (_rng.nextDouble() - 0.5) * 10,
          color: color,
          life: 0.45 + _rng.nextDouble() * 0.25,
          maxLife: 0.70,
        ),
      );
    }
    if (particles.length > 140) {
      particles.removeRange(0, particles.length - 140);
    }
  }

  void _updateFxOnly(double dt) {
    for (final p in particles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 380 * dt; // Gravity for 3D tumble
      p.angle += p.vAngle * dt;
      p.life -= dt;
    }
    particles.removeWhere((p) => p.life <= 0);

    for (final ring in shockwaves) {
      ring.life -= dt;
    }
    shockwaves.removeWhere((r) => r.life <= 0);

    for (final beam in laserBeams) {
      beam.life -= dt;
    }
    laserBeams.removeWhere((b) => b.life <= 0);

    for (final pop in popups) {
      pop.y -= 38 * dt;
      pop.life -= dt;
    }
    popups.removeWhere((p) => p.life <= 0);
  }

  void _finishTurn() {
    bricks.removeWhere((b) => b.isDestroyed);
    pickups.removeWhere((p) => p.collected || p.triggeredThisTurn);

    if (nextLauncherX != null) {
      launcherX = nextLauncherX!;
      nextLauncherX = null;
    }

    if (pendingExtraBalls > 0) {
      ownedBalls += pendingExtraBalls;
      pendingExtraBalls = 0;
      if (ownedBalls > maxBallsAchieved) {
        maxBallsAchieved = ownedBalls;
      }
    }

    // Fireball lasts for one full volley turn
    fireballActive = false;
    fastForward = false;

    // Campaign Victory check before descending
    if (mode == GameMode.campaign && bricks.isEmpty) {
      earnedStars = _calculateStars();
      phase = GamePhase.victory;
      _audio?.playSfx(SfxEvent.victory, volume: 0.9);
      _fireMatchEndedOnce();
      return;
    }

    // Descend all remaining bricks and pickups by 1 row
    for (final brick in bricks) {
      brick.row += 1;
    }
    for (final pickup in pickups) {
      pickup.row += 1;
    }
    pickups.removeWhere((p) => p.row >= dangerRow);

    // Endless Mode spawns a new escalating row at row 0
    if (mode == GameMode.endless) {
      wave += 1;
      _spawnEndlessWaveRow(row: 0, waveNum: wave);
    }

    // Danger line Game Over check
    final breached = bricks.any((b) => !b.isDestroyed && b.row >= dangerRow);
    if (breached) {
      phase = GamePhase.gameOver;
      screenShake = 11.0;
      _audio?.playSfx(SfxEvent.gameOver, volume: 0.9);
      _fireMatchEndedOnce();
      return;
    }

    phase = GamePhase.aiming;
  }

  void _spawnEndlessWaveRow({required int row, required int waveNum}) {
    final generated = EndlessWaveGenerator.generateRow(
      wave: waveNum,
      cols: cols,
      rng: _rng,
      row: row,
    );
    for (final spec in generated.bricks) {
      bricks.add(
        Brick(
          id: _nextId++,
          row: spec.row,
          col: spec.col,
          hp: spec.hp,
          maxHp: spec.hp,
          type: spec.type,
        ),
      );
    }
    for (final p in generated.pickups) {
      pickups.add(
        BoardPickup(
          id: _nextId++,
          row: p.row,
          col: p.col,
          type: p.type,
        ),
      );
    }
  }

  int _calculateStars() {
    final par = currentBlueprint?.parTurns ?? 5;
    if (turnsTaken <= par) return 3;
    if (turnsTaken <= par + 2) return 2;
    return 1;
  }

  void _fireMatchEndedOnce() {
    if (_endCallbackFired) return;
    _endCallbackFired = true;
    onMatchEnded?.call(this);
  }

  // --- Controls & Tactical HUD Boosters ---

  void togglePause() {
    if (phase == GamePhase.victory || phase == GamePhase.gameOver) return;
    if (phase == GamePhase.paused) {
      phase = _phaseBeforePause;
    } else {
      _phaseBeforePause = phase;
      phase = GamePhase.paused;
    }
    notifyListeners();
  }

  void toggleFastForward() {
    if (phase != GamePhase.firing) return;
    fastForward = !fastForward;
    notifyListeners();
  }

  void recallBalls() {
    if (phase != GamePhase.firing) return;
    _ballsRemainingToLaunch = 0;
    for (final ball in balls) {
      if (ball.active) {
        nextLauncherX ??= ball.x.clamp(24.0, arenaWidth - 24.0);
        ball.active = false;
        ball.returned = true;
        ball.trail.clear();
      }
    }
    _finishTurn();
    notifyListeners();
  }

  bool activateFireball() {
    if (fireballCharges <= 0 || fireballActive) return false;
    if (phase != GamePhase.aiming && phase != GamePhase.firing) return false;
    fireballCharges--;
    fireballActive = true;
    for (final ball in balls) {
      ball.fireball = true;
    }
    _audio?.playSfx(SfxEvent.powerup, volume: 0.9);
    popups.add(
      FloatingPopup(
        x: launcherX,
        y: launcherY - 40,
        text: '2x FIREBALL!',
        color: NeonPalette.amber,
        life: 1.0,
        maxLife: 1.0,
        scale: 1.2,
      ),
    );
    notifyListeners();
    return true;
  }

  bool activateBallSurge() {
    if (ballSurgeCharges <= 0) return false;
    if (phase != GamePhase.aiming && phase != GamePhase.firing) return false;
    ballSurgeCharges--;
    ownedBalls += 5;
    if (ownedBalls > maxBallsAchieved) {
      maxBallsAchieved = ownedBalls;
    }
    if (phase == GamePhase.firing) {
      _ballsRemainingToLaunch += 5;
    }
    _audio?.playSfx(SfxEvent.powerup, volume: 0.9);
    shockwaves.add(
      ShockwaveRing(
        x: launcherX,
        y: launcherY,
        maxRadius: 65,
        color: NeonPalette.lime,
        life: 0.4,
        maxLife: 0.4,
      ),
    );
    popups.add(
      FloatingPopup(
        x: launcherX,
        y: launcherY - 40,
        text: '+5 BALL SURGE!',
        color: NeonPalette.lime,
        life: 1.0,
        maxLife: 1.0,
        scale: 1.2,
      ),
    );
    notifyListeners();
    return true;
  }

  bool activateRowBlast() {
    if (rowBlastCharges <= 0) return false;
    if (phase != GamePhase.aiming && phase != GamePhase.firing) return false;
    final alive = bricks.where((b) => !b.isDestroyed).toList();
    if (alive.isEmpty) return false;

    rowBlastCharges--;
    final lowestRow = alive.map((b) => b.row).reduce(math.max);
    final rowY = cellCenter(lowestRow, 3).dy;

    laserBeams.add(
      LaserBeamFx(
        horizontal: true,
        position: rowY,
        color: NeonPalette.crimson,
        life: 0.42,
        maxLife: 0.42,
      ),
    );
    screenShake = 8.0;
    _audio?.playSfx(SfxEvent.breakBrick, volume: 0.95);

    final rowBricks = alive.where((b) => b.row == lowestRow).toList();
    for (final brick in rowBricks) {
      final dmg = math.max(8, (brick.maxHp * 0.6).ceil());
      _damageBrick(
        brick,
        dmg,
        hitPos: cellCenter(brick.row, brick.col),
        fromChain: true,
      );
    }

    bricks.removeWhere((b) => b.isDestroyed);
    if (mode == GameMode.campaign && bricks.isEmpty) {
      earnedStars = _calculateStars();
      phase = GamePhase.victory;
      _audio?.playSfx(SfxEvent.victory, volume: 0.9);
      _fireMatchEndedOnce();
    }

    notifyListeners();
    return true;
  }
}
