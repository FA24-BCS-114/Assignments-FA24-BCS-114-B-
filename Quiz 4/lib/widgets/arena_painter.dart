import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../engine/breaker_engine.dart';
import '../models/game_models.dart';
import '../theme/neon_theme.dart';

class ArenaPainter extends CustomPainter {
  ArenaPainter({
    required this.engine,
    required this.showTrajectoryGuide,
  }) : super(repaint: engine);

  final BreakerEngine engine;
  final bool showTrajectoryGuide;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / BreakerEngine.arenaWidth;
    final scaleY = size.height / BreakerEngine.arenaHeight;

    canvas.save();
    canvas.scale(scaleX, scaleY);

    // Subtle screen shake impulse on bomb explosions
    if (engine.screenShake > 0.1) {
      final dx = math.sin(engine.elapsedClock * 75) * engine.screenShake * 0.6;
      final dy = math.cos(engine.elapsedClock * 90) * engine.screenShake * 0.6;
      canvas.translate(dx, dy);
    }

    _drawCyberBackdrop(canvas);
    _drawDangerZoneLine(canvas);
    _drawLaserBeams(canvas);
    _drawPickups(canvas);
    _draw3DBricks(canvas);
    _drawShockwaves(canvas);
    _drawTrajectoryGuide(canvas);
    _drawBalls(canvas);
    _draw3DTurretLauncher(canvas);
    _draw3DDebrisParticles(canvas);
    _drawFloatingPopups(canvas);

    canvas.restore();
  }

  void _drawCyberBackdrop(Canvas canvas) {
    const rect = Rect.fromLTWH(
      0,
      0,
      BreakerEngine.arenaWidth,
      BreakerEngine.arenaHeight,
    );

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0A1124),
          Color(0xFF070B16),
          Color(0xFF0E162B),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Ambient top radial glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.75),
        radius: 0.9,
        colors: [
          NeonPalette.cyan.withOpacity(0.11),
          NeonPalette.magenta.withOpacity(0.04),
          Colors.transparent,
        ],
      ).createShader(rect);
    canvas.drawRect(rect, glowPaint);

    // Subtle 3D perspective floor grid
    final gridPaint = Paint()
      ..color = NeonPalette.cyan.withOpacity(0.065)
      ..strokeWidth = 1.0;

    for (var c = 0; c <= BreakerEngine.cols; c++) {
      final x = BreakerEngine.sidePadding +
          c * (BreakerEngine.cellWidth + BreakerEngine.cellGap) -
          BreakerEngine.cellGap / 2;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, BreakerEngine.arenaHeight),
        gridPaint,
      );
    }
    for (var r = 0; r <= BreakerEngine.rows; r++) {
      final y = BreakerEngine.topPadding +
          r * (BreakerEngine.cellHeight + BreakerEngine.cellGap) -
          BreakerEngine.cellGap / 2;
      canvas.drawLine(
        Offset(0, y),
        Offset(BreakerEngine.arenaWidth, y),
        gridPaint,
      );
    }
  }

  void _drawDangerZoneLine(Canvas canvas) {
    final y = BreakerEngine.dangerLineY;
    final hasCloseBrick = engine.bricks.any((b) => !b.isDestroyed && b.row >= 7);
    final pulse = 0.55 + 0.45 * math.sin(engine.elapsedClock * 6.0);
    final color = hasCloseBrick
        ? NeonPalette.crimson.withOpacity(0.45 + 0.45 * pulse)
        : NeonPalette.crimson.withOpacity(0.28);

    // Danger glow strip
    final glowPaint = Paint()
      ..color = color.withOpacity(0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawRect(
      Rect.fromLTWH(0, y - 3, BreakerEngine.arenaWidth, 6),
      glowPaint,
    );

    // Dashed laser threshold
    final dashPaint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    const dashW = 12.0;
    const gapW = 8.0;
    var x = 8.0;
    while (x < BreakerEngine.arenaWidth - 8.0) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dashW, BreakerEngine.arenaWidth - 8.0), y),
        dashPaint,
      );
      x += dashW + gapW;
    }
  }

  void _draw3DBricks(Canvas canvas) {
    const depth = 6.0;

    for (final brick in engine.bricks) {
      if (brick.isDestroyed) continue;
      final rect = engine.brickRect(brick.row, brick.col);

      Color baseColor;
      switch (brick.type) {
        case BrickType.bomb:
          baseColor = NeonPalette.crimson;
        case BrickType.armored:
          baseColor = const Color(0xFF4C6B9E);
        case BrickType.horizontalLaser:
          baseColor = NeonPalette.cyan;
        case BrickType.verticalLaser:
          baseColor = NeonPalette.magenta;
        case BrickType.normal:
          baseColor = NeonPalette.hpTierColor(brick.hp);
      }

      if (brick.hitFlash > 0) {
        baseColor = Color.lerp(baseColor, Colors.white, brick.hitFlash * 0.65)!;
      }

      final darkBottom = NeonPalette.darken(baseColor, 0.28);
      final darkRight = NeonPalette.darken(baseColor, 0.20);
      final lightFace = NeonPalette.lighten(baseColor, 0.10);

      // 1. Soft 3D cast drop shadow underneath
      final shadowRRect = RRect.fromRectAndRadius(
        rect.shift(const Offset(4, 7)),
        const Radius.circular(7),
      );
      canvas.drawRRect(
        shadowRRect,
        Paint()
          ..color = Colors.black.withOpacity(0.52)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );

      // 2. Extruded 3D bottom bevel wall
      final bottomWall = Path()
        ..moveTo(rect.left + 4, rect.bottom)
        ..lineTo(rect.right - 2, rect.bottom)
        ..lineTo(rect.right + depth - 2, rect.bottom + depth)
        ..lineTo(rect.left + depth + 2, rect.bottom + depth)
        ..close();
      canvas.drawPath(bottomWall, Paint()..color = darkBottom);

      // 3. Extruded 3D right bevel wall
      final rightWall = Path()
        ..moveTo(rect.right, rect.top + 4)
        ..lineTo(rect.right + depth, rect.top + depth + 2)
        ..lineTo(rect.right + depth, rect.bottom + depth - 2)
        ..lineTo(rect.right, rect.bottom - 1)
        ..close();
      canvas.drawPath(rightWall, Paint()..color = darkRight);

      // 4. Front glossy face with gradient
      final faceRRect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      final facePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            lightFace,
            baseColor,
            NeonPalette.darken(baseColor, 0.14),
          ],
        ).createShader(rect);
      canvas.drawRRect(faceRRect, facePaint);

      // 5. Glass sheen diagonal band on upper face
      final sheenRect = Rect.fromLTWH(
        rect.left + 3,
        rect.top + 2.5,
        rect.width - 6,
        rect.height * 0.36,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(sheenRect, const Radius.circular(4)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withOpacity(0.32),
              Colors.white.withOpacity(0.02),
            ],
          ).createShader(sheenRect),
      );

      // 6. Crisp specular top-left bevel highlight edge
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withOpacity(0.55);
      canvas.drawRRect(faceRRect, rimPaint);

      // 7. Special brick emblems (Armored rivets / Bomb crosshair / Laser arrows)
      _drawBrickEmblem(canvas, rect, brick.type);

      // 8. Glowing damage crack fractures when hp < maxHp
      if (brick.hp < brick.maxHp) {
        _drawCracks(canvas, rect, brick.damageRatio);
      }

      // 9. Bold centered HP numeral with shadow
      final hpText = '${brick.hp}';
      final tp = TextPainter(
        text: TextSpan(
          text: hpText,
          style: TextStyle(
            fontFamily: 'Roboto',
            color: Colors.white,
            fontSize: brick.hp >= 100 ? 13 : 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
            shadows: const [
              Shadow(
                color: Color(0xCC000000),
                offset: Offset(0, 1.5),
                blurRadius: 3,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(
        canvas,
        Offset(
          rect.center.dx - tp.width / 2,
          rect.center.dy - tp.height / 2,
        ),
      );
    }
  }

  void _drawBrickEmblem(Canvas canvas, Rect rect, BrickType type) {
    if (type == BrickType.normal) return;

    if (type == BrickType.armored) {
      // Metallic corner rivets + inner bevel frame
      final rivetPaint = Paint()..color = const Color(0xFFD8E6FF);
      const inset = 5.5;
      for (final corner in [
        Offset(rect.left + inset, rect.top + inset),
        Offset(rect.right - inset, rect.top + inset),
        Offset(rect.left + inset, rect.bottom - inset),
        Offset(rect.right - inset, rect.bottom - inset),
      ]) {
        canvas.drawCircle(corner, 2.0, rivetPaint);
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.deflate(3.5), const Radius.circular(4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFF9EC5FF).withOpacity(0.6),
      );
    } else if (type == BrickType.bomb) {
      // Glowing radial warning ring
      final pulse = 0.6 + 0.4 * math.sin(engine.elapsedClock * 8.0);
      canvas.drawCircle(
        rect.center,
        14.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = NeonPalette.amber.withOpacity(0.55 + 0.35 * pulse),
      );
      // Corner blast ticks
      final tickPaint = Paint()
        ..color = NeonPalette.amber
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(rect.left + 4, rect.top + 4),
        Offset(rect.left + 9, rect.top + 9),
        tickPaint,
      );
      canvas.drawLine(
        Offset(rect.right - 4, rect.top + 4),
        Offset(rect.right - 9, rect.top + 9),
        tickPaint,
      );
      canvas.drawLine(
        Offset(rect.left + 4, rect.bottom - 4),
        Offset(rect.left + 9, rect.bottom - 9),
        tickPaint,
      );
      canvas.drawLine(
        Offset(rect.right - 4, rect.bottom - 4),
        Offset(rect.right - 9, rect.bottom - 9),
        tickPaint,
      );
    } else if (type == BrickType.horizontalLaser ||
        type == BrickType.verticalLaser) {
      final linePaint = Paint()
        ..color = Colors.white.withOpacity(0.75)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      if (type == BrickType.horizontalLaser) {
        canvas.drawLine(
          Offset(rect.left + 4, rect.center.dy),
          Offset(rect.left + 12, rect.center.dy),
          linePaint,
        );
        canvas.drawLine(
          Offset(rect.right - 12, rect.center.dy),
          Offset(rect.right - 4, rect.center.dy),
          linePaint,
        );
      } else {
        canvas.drawLine(
          Offset(rect.center.dx, rect.top + 3),
          Offset(rect.center.dx, rect.top + 10),
          linePaint,
        );
        canvas.drawLine(
          Offset(rect.center.dx, rect.bottom - 10),
          Offset(rect.center.dx, rect.bottom - 3),
          linePaint,
        );
      }
    }
  }

  void _drawCracks(Canvas canvas, Rect rect, double ratio) {
    final crackPaint = Paint()
      ..color = Colors.white.withOpacity(0.45 + ratio * 0.4)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final p1 = Path()
      ..moveTo(rect.left + rect.width * 0.22, rect.top + 2)
      ..lineTo(rect.left + rect.width * 0.34, rect.top + rect.height * 0.38)
      ..lineTo(rect.left + rect.width * 0.26, rect.top + rect.height * 0.62);
    canvas.drawPath(p1, crackPaint);

    if (ratio > 0.4) {
      final p2 = Path()
        ..moveTo(rect.right - rect.width * 0.18, rect.bottom - 2)
        ..lineTo(rect.right - rect.width * 0.30, rect.bottom - rect.height * 0.42)
        ..lineTo(rect.right - rect.width * 0.14, rect.bottom - rect.height * 0.65);
      canvas.drawPath(p2, crackPaint);
    }
  }

  void _drawPickups(Canvas canvas) {
    final pulse = 0.5 + 0.5 * math.sin(engine.elapsedClock * 6.5);

    for (final pickup in engine.pickups) {
      if (pickup.collected) continue;
      final center = engine.cellCenter(pickup.row, pickup.col);

      final color = switch (pickup.type) {
        PickupType.extraBall => NeonPalette.lime,
        PickupType.horizontalLaser => NeonPalette.cyan,
        PickupType.verticalLaser => NeonPalette.magenta,
      };

      // Outer pulsing halo
      canvas.drawCircle(
        center,
        14.5 + pulse * 3.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = color.withOpacity(0.35 + pulse * 0.45),
      );

      // Soft neon bloom
      canvas.drawCircle(
        center,
        13.0,
        Paint()
          ..color = color.withOpacity(0.24)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );

      // Glossy 3D orb core
      final orbRect = Rect.fromCircle(center: center, radius: 11.5);
      canvas.drawCircle(
        center,
        11.5,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.35),
            colors: [
              Colors.white,
              color,
              NeonPalette.darken(color, 0.3),
            ],
          ).createShader(orbRect),
      );

      // Symbol inside orb
      if (pickup.type == PickupType.extraBall) {
        final tp = TextPainter(
          text: const TextSpan(
            text: '+1',
            style: TextStyle(
              fontFamily: 'Roboto',
              color: NeonPalette.obsidian,
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
        );
      } else {
        // Draw crisp vector double-arrow for horizontal or vertical plasma laser orb
        final arrowPaint = Paint()
          ..color = NeonPalette.obsidian
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;
        if (pickup.type == PickupType.horizontalLaser) {
          canvas.drawLine(
            Offset(center.dx - 6, center.dy),
            Offset(center.dx + 6, center.dy),
            arrowPaint,
          );
          final leftTip = Path()
            ..moveTo(center.dx - 3, center.dy - 3.5)
            ..lineTo(center.dx - 6.5, center.dy)
            ..lineTo(center.dx - 3, center.dy + 3.5);
          final rightTip = Path()
            ..moveTo(center.dx + 3, center.dy - 3.5)
            ..lineTo(center.dx + 6.5, center.dy)
            ..lineTo(center.dx + 3, center.dy + 3.5);
          canvas.drawPath(leftTip, arrowPaint);
          canvas.drawPath(rightTip, arrowPaint);
        } else {
          canvas.drawLine(
            Offset(center.dx, center.dy - 6),
            Offset(center.dx, center.dy + 6),
            arrowPaint,
          );
          final topTip = Path()
            ..moveTo(center.dx - 3.5, center.dy - 3)
            ..lineTo(center.dx, center.dy - 6.5)
            ..lineTo(center.dx + 3.5, center.dy - 3);
          final botTip = Path()
            ..moveTo(center.dx - 3.5, center.dy + 3)
            ..lineTo(center.dx, center.dy + 6.5)
            ..lineTo(center.dx + 3.5, center.dy + 3);
          canvas.drawPath(topTip, arrowPaint);
          canvas.drawPath(botTip, arrowPaint);
        }
      }
    }
  }

  void _drawTrajectoryGuide(Canvas canvas) {
    if (!showTrajectoryGuide || !engine.isAiming) return;
    final pts = engine.trajectoryPoints;
    if (pts.length < 2) return;

    final guideColor =
        engine.fireballActive ? NeonPalette.amber : NeonPalette.cyan;

    // Dotted glowing laser beam along all reflected segments
    const spacing = 14.0;
    var dotIndex = 0;

    for (var seg = 0; seg < pts.length - 1; seg++) {
      final a = pts[seg];
      final b = pts[seg + 1];
      final diff = b - a;
      final dist = diff.distance;
      if (dist < 1) continue;
      final dir = diff / dist;

      // Subtle continuous laser filament
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = guideColor.withOpacity(0.24)
          ..strokeWidth = 2.0,
      );

      var d = 10.0;
      while (d < dist) {
        final pos = a + dir * d;
        final fade = (1.0 - (dotIndex * 0.018)).clamp(0.22, 1.0);
        canvas.drawCircle(
          pos,
          3.4,
          Paint()
            ..color = guideColor.withOpacity(fade * 0.45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        canvas.drawCircle(
          pos,
          2.6,
          Paint()..color = Colors.white.withOpacity(fade),
        );
        d += spacing;
        dotIndex++;
      }

      // Draw bounce node ring on reflection point
      if (seg < pts.length - 2) {
        canvas.drawCircle(
          b,
          7.0,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..color = guideColor,
        );
      }
    }

    // Target reticle at final impact point
    final end = pts.last;
    canvas.drawCircle(
      end,
      9.0,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = guideColor.withOpacity(0.85),
    );
    canvas.drawCircle(
      end,
      3.5,
      Paint()..color = Colors.white,
    );
  }

  void _drawBalls(Canvas canvas) {
    for (final ball in engine.balls) {
      if (!ball.active) continue;
      final coreColor =
          ball.fireball ? NeonPalette.amber : NeonPalette.cyan;
      final outerColor =
          ball.fireball ? NeonPalette.crimson : const Color(0xFF0077FF);

      // Motion neon trail
      for (var i = 0; i < ball.trail.length; i++) {
        final t = (i + 1) / (ball.trail.length + 1);
        canvas.drawCircle(
          ball.trail[i],
          ball.radius * (0.38 + 0.52 * t),
          Paint()..color = coreColor.withOpacity(0.32 * t),
        );
      }

      // Soft cast shadow
      canvas.drawCircle(
        Offset(ball.x + 2.5, ball.y + 4.0),
        ball.radius,
        Paint()
          ..color = Colors.black.withOpacity(0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );

      // Neon aura glow
      canvas.drawCircle(
        Offset(ball.x, ball.y),
        ball.radius + 3.0,
        Paint()
          ..color = coreColor.withOpacity(0.38)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );

      // 3D glossy shaded sphere
      final ballRect = Rect.fromCircle(
        center: Offset(ball.x, ball.y),
        radius: ball.radius,
      );
      canvas.drawCircle(
        Offset(ball.x, ball.y),
        ball.radius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.38, -0.38),
            radius: 0.9,
            colors: [
              Colors.white,
              coreColor,
              outerColor,
            ],
          ).createShader(ballRect),
      );

      // Specular highlight dot
      canvas.drawCircle(
        Offset(ball.x - ball.radius * 0.32, ball.y - ball.radius * 0.32),
        ball.radius * 0.28,
        Paint()..color = Colors.white.withOpacity(0.92),
      );
    }
  }

  void _draw3DTurretLauncher(Canvas canvas) {
    final baseCenter = Offset(engine.launcherX, BreakerEngine.launcherY);
    final accent =
        engine.fireballActive ? NeonPalette.amber : NeonPalette.cyan;

    // Rotating cannon nozzle
    canvas.save();
    canvas.translate(baseCenter.dx, baseCenter.dy);
    canvas.rotate(engine.aimAngle + math.pi / 2);

    final barrelRect = Rect.fromCenter(
      center: const Offset(0, -14),
      width: 11,
      height: 22,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(barrelRect, const Radius.circular(4)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            NeonPalette.darken(accent, 0.2),
            Colors.white,
            accent,
          ],
        ).createShader(barrelRect),
    );
    canvas.restore();

    // Glowing turret base halo
    canvas.drawCircle(
      baseCenter,
      16.0,
      Paint()
        ..color = accent.withOpacity(0.26)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // 3D shaded sphere turret core
    final baseRect = Rect.fromCircle(center: baseCenter, radius: 13.0);
    canvas.drawCircle(
      baseCenter,
      13.0,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            Colors.white,
            accent,
            NeonPalette.panelGlass,
          ],
        ).createShader(baseRect),
    );

    // Next-turn ball landing indicator
    if (engine.nextLauncherX != null && engine.phase == GamePhase.firing) {
      final landing = Offset(engine.nextLauncherX!, BreakerEngine.launcherY);
      canvas.drawCircle(
        landing,
        8.0,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = NeonPalette.lime,
      );
    }

    // Floating ball counter pill beside launcher
    final count = engine.phase == GamePhase.firing
        ? engine.activeBallsInFlight
        : engine.ownedBalls;
    final label = 'x$count';
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: accent,
          fontSize: 12.5,
          fontWeight: FontWeight.w900,
          shadows: const [
            Shadow(color: Colors.black, blurRadius: 4),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final badgeX = (baseCenter.dx + 18 + tp.width > BreakerEngine.arenaWidth - 8)
        ? baseCenter.dx - 18 - tp.width
        : baseCenter.dx + 18;
    tp.paint(canvas, Offset(badgeX, baseCenter.dy - tp.height / 2));
  }

  void _drawLaserBeams(Canvas canvas) {
    for (final beam in engine.laserBeams) {
      final alpha = beam.opacity;
      if (beam.horizontal) {
        final rect = Rect.fromLTWH(
          0,
          beam.position - 10,
          BreakerEngine.arenaWidth,
          20,
        );
        canvas.drawRect(
          rect,
          Paint()
            ..color = beam.color.withOpacity(0.42 * alpha)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
        );
        canvas.drawLine(
          Offset(0, beam.position),
          Offset(BreakerEngine.arenaWidth, beam.position),
          Paint()
            ..color = Colors.white.withOpacity(0.95 * alpha)
            ..strokeWidth = 4.0 * alpha,
        );
      } else {
        final rect = Rect.fromLTWH(
          beam.position - 10,
          0,
          20,
          BreakerEngine.arenaHeight,
        );
        canvas.drawRect(
          rect,
          Paint()
            ..color = beam.color.withOpacity(0.42 * alpha)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
        );
        canvas.drawLine(
          Offset(beam.position, 0),
          Offset(beam.position, BreakerEngine.arenaHeight),
          Paint()
            ..color = Colors.white.withOpacity(0.95 * alpha)
            ..strokeWidth = 4.0 * alpha,
        );
      }
    }
  }

  void _drawShockwaves(Canvas canvas) {
    for (final ring in engine.shockwaves) {
      canvas.drawCircle(
        Offset(ring.x, ring.y),
        ring.currentRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5 * ring.opacity
          ..color = ring.color.withOpacity(0.85 * ring.opacity),
      );
    }
  }

  void _draw3DDebrisParticles(Canvas canvas) {
    for (final p in engine.particles) {
      canvas.save();
      canvas.translate(p.x, p.y);
      canvas.rotate(p.angle);
      final half = p.size / 2;

      // Extruded shadow face of tumbling cube shard
      canvas.drawRect(
        Rect.fromLTWH(-half + 2, -half + 2, p.size, p.size),
        Paint()..color = NeonPalette.darken(p.color, 0.3).withOpacity(p.opacity),
      );
      // Bright front face
      canvas.drawRect(
        Rect.fromLTWH(-half, -half, p.size, p.size),
        Paint()..color = p.color.withOpacity(p.opacity),
      );
      canvas.restore();
    }
  }

  void _drawFloatingPopups(Canvas canvas) {
    for (final pop in engine.popups) {
      final tp = TextPainter(
        text: TextSpan(
          text: pop.text,
          style: TextStyle(
            fontFamily: 'Roboto',
            color: pop.color.withOpacity(pop.opacity),
            fontSize: 13.5 * pop.scale,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(pop.opacity),
                offset: const Offset(0, 1.5),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pop.x - tp.width / 2, pop.y - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant ArenaPainter oldDelegate) => true;
}
