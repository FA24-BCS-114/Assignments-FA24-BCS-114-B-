// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/aqua_game_models_114.dart';

class CrystalGlassTubeWidget114 extends StatelessWidget {
  final GlassTubeModel114 tube;
  final int index;
  final bool isSelected;
  final bool isHintSource;
  final bool isHintDestination;
  final bool isPouringSource;
  final bool isPouringDestination;
  final bool isShaking;
  final double tiltRadians;
  final double wavePhase;
  final double drainingUnits;
  final LiquidColor114? incomingColor;
  final double incomingUnits;
  final VoidCallback onTap;

  const CrystalGlassTubeWidget114({
    super.key,
    required this.tube,
    required this.index,
    required this.isSelected,
    required this.isHintSource,
    required this.isHintDestination,
    required this.isPouringSource,
    required this.isPouringDestination,
    required this.isShaking,
    required this.tiltRadians,
    required this.wavePhase,
    this.drainingUnits = 0.0,
    this.incomingColor,
    this.incomingUnits = 0.0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final liftY = (isSelected && !isPouringSource) ? -24.0 : 0.0;
    final scale = (isSelected || isPouringSource) ? 1.06 : 1.0;
    final shakeX = isShaking ? math.sin(wavePhase * math.pi * 8) * 6.0 : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: Transform.translate(
        offset: Offset(shakeX, liftY),
        child: Transform.rotate(
          angle: tiltRadians,
          alignment: Alignment.topCenter,
          child: Transform.scale(
            scale: scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
            if (isHintSource || isHintDestination)
              Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isHintSource
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFF34D399),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isHintSource ? 'POUR' : 'TARGET',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF140F0A),
                  ),
                ),
              )
            else if (tube.isCompletedSingleColor)
              Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.workspace_premium_rounded,
                        size: 11, color: Color(0xFF140F0A)),
                    SizedBox(width: 2),
                    Text(
                      'SEALED',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF140F0A),
                      ),
                    ),
                  ],
                ),
              )
            else
              const SizedBox(height: 18),
            SizedBox(
              width: 62,
              height: 146,
              child: CustomPaint(
                painter: CrystalGlassTubePainter114(
                  tube: tube,
                  isSelected: isSelected,
                  isHintHighlighted: isHintSource || isHintDestination,
                  isPouringActive: isPouringSource || isPouringDestination,
                  wavePhase: wavePhase,
                  drainingUnits: drainingUnits,
                  incomingColor: incomingColor,
                  incomingUnits: incomingUnits,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFF59E0B).withOpacity(0.25)
                    : Colors.black26,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'VIAL ${index + 1}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: isSelected
                      ? const Color(0xFFFDE047)
                      : const Color(0xFFD6C3B3),
                ),
              ),
            ),
          ],
        ),
          ),
        ),
      ),
    );
  }
}

class CrystalGlassTubePainter114 extends CustomPainter {
  final GlassTubeModel114 tube;
  final bool isSelected;
  final bool isHintHighlighted;
  final bool isPouringActive;
  final double wavePhase;
  final double drainingUnits;
  final LiquidColor114? incomingColor;
  final double incomingUnits;

  CrystalGlassTubePainter114({
    required this.tube,
    required this.isSelected,
    required this.isHintHighlighted,
    required this.isPouringActive,
    required this.wavePhase,
    this.drainingUnits = 0.0,
    this.incomingColor,
    this.incomingUnits = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final tubeLeft = w * 0.13;
    final tubeRight = w * 0.87;
    const tubeTop = 12.0;
    final tubeBottom = h - 4.0;
    final tubeWidth = tubeRight - tubeLeft;
    final bottomRadius = tubeWidth / 2;

    final outerTubePath = Path()
      ..moveTo(tubeLeft, tubeTop)
      ..lineTo(tubeLeft, tubeBottom - bottomRadius)
      ..arcToPoint(
        Offset(tubeRight, tubeBottom - bottomRadius),
        radius: Radius.circular(bottomRadius),
        clockwise: false,
      )
      ..lineTo(tubeRight, tubeTop);

    const innerMargin = 3.2;
    final innerLeft = tubeLeft + innerMargin;
    final innerRight = tubeRight - innerMargin;
    const innerTop = tubeTop + 4.0;
    final innerBottom = tubeBottom - innerMargin;
    final innerRadius = (innerRight - innerLeft) / 2;

    final innerClipPath = Path()
      ..moveTo(innerLeft, innerTop)
      ..lineTo(innerLeft, innerBottom - innerRadius)
      ..arcToPoint(
        Offset(innerRight, innerBottom - innerRadius),
        radius: Radius.circular(innerRadius),
        clockwise: false,
      )
      ..lineTo(innerRight, innerTop)
      ..close();

    // 1. Ambient outer glow
    if (isSelected || isHintHighlighted || tube.isCompletedSingleColor) {
      final glowColor = tube.isCompletedSingleColor
          ? const Color(0xFFF59E0B)
          : isHintHighlighted
              ? const Color(0xFF34D399)
              : const Color(0xFFFDE047);
      canvas.drawPath(
        outerTubePath,
        Paint()
          ..color = glowColor.withOpacity(0.36)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13),
      );
    }

    // 2. Smoked crystal glass backing
    canvas.drawPath(
      innerClipPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            const Color(0xFFFEF3C7).withOpacity(0.12),
            Colors.white.withOpacity(0.03),
            const Color(0xFFF59E0B).withOpacity(0.12),
          ],
        ).createShader(Rect.fromLTWH(tubeLeft, tubeTop, tubeWidth, h)),
    );

    // 3. Draw clipped liquid layers (with live continuous draining / filling)
    canvas.save();
    canvas.clipPath(innerClipPath);

    final usableHeight = innerBottom - innerTop - 6.0;
    final unitHeight = usableHeight / tube.maxCapacity;

    // Build effective continuous layer stack: each entry is (color, heightInUnits)
    final stack = <MapEntry<LiquidColor114, double>>[];
    for (final c in tube.layers) {
      stack.add(MapEntry(c, 1.0));
    }

    double remainingDrain = drainingUnits;
    for (int i = stack.length - 1; i >= 0 && remainingDrain > 0; i--) {
      final cur = stack[i].value;
      if (cur <= remainingDrain) {
        remainingDrain -= cur;
        stack[i] = MapEntry(stack[i].key, 0.0);
      } else {
        stack[i] = MapEntry(stack[i].key, cur - remainingDrain);
        remainingDrain = 0;
      }
    }
    stack.removeWhere((e) => e.value <= 0.001);

    if (incomingColor != null && incomingUnits > 0.001) {
      stack.add(MapEntry(incomingColor!, incomingUnits));
    }

    double currentBottom = innerBottom;
    for (int i = 0; i < stack.length; i++) {
      final colorEnum = stack[i].key;
      final layerUnits = stack[i].value;
      final layerH = layerUnits * unitHeight;
      final layerBottom = currentBottom;
      final layerTop = layerBottom - layerH;
      currentBottom = layerTop;
      final isTopLayer = i == stack.length - 1;

      final rect = Rect.fromLTRB(
        innerLeft - 2,
        layerTop,
        innerRight + 2,
        layerBottom + 2,
      );

      final liquidPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            colorEnum.deepColor,
            colorEnum.primaryColor,
            colorEnum.highlightColor,
            colorEnum.primaryColor,
          ],
          stops: const [0.0, 0.28, 0.72, 1.0],
        ).createShader(rect);

      if (isTopLayer) {
        final wavePath = Path()
          ..moveTo(innerLeft - 2, layerBottom + 2)
          ..lineTo(innerLeft - 2, layerTop);
        const segments = 12;
        final stepWidth = (innerRight - innerLeft + 4) / segments;
        for (int s = 0; s <= segments; s++) {
          final x = innerLeft - 2 + s * stepWidth;
          final waveAmp = (isSelected || isPouringActive) ? 3.2 : 1.4;
          final y = layerTop +
              math.sin((s / segments) * math.pi * 2 + wavePhase * math.pi * 2) *
                  waveAmp;
          wavePath.lineTo(x, y);
        }
        wavePath.lineTo(innerRight + 2, layerBottom + 2);
        wavePath.close();
        canvas.drawPath(wavePath, liquidPaint);

        canvas.drawOval(
          Rect.fromCenter(
            center: Offset((innerLeft + innerRight) / 2, layerTop + 1),
            width: innerRight - innerLeft - 3,
            height: 4.5,
          ),
          Paint()
            ..color = colorEnum.highlightColor.withOpacity(0.82)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      } else {
        canvas.drawRect(rect, liquidPaint);
      }

      // Effervescent bubbles
      final bubblePaint = Paint()..color = Colors.white.withOpacity(0.42);
      for (int b = 0; b < 2; b++) {
        final bx = innerLeft +
            6 +
            ((i * 11 + b * 17) % (innerRight - innerLeft - 12));
        final animatedOffset =
            ((wavePhase + i * 0.25 + b * 0.5) % 1.0) *
                math.max(4.0, layerH - 4);
        final by = layerBottom - 3 - animatedOffset;
        canvas.drawCircle(Offset(bx, by), 1.6 + (b * 0.7), bubblePaint);
      }
    }

    canvas.restore();

    // 4. Golden brass graduation rings
    final tickPaint = Paint()
      ..color = const Color(0xFFFBBF24).withOpacity(0.45)
      ..strokeWidth = 1.2;
    for (int t = 1; t < tube.maxCapacity; t++) {
      final ty = innerBottom - t * unitHeight;
      canvas.drawLine(
        Offset(tubeRight - 9, ty),
        Offset(tubeRight - 2, ty),
        tickPaint,
      );
    }

    // 5. Left vertical specular glass reflection highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(tubeLeft + 4.5, tubeTop + 10, 3.4, h * 0.65),
        const Radius.circular(3),
      ),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withOpacity(0.62),
            Colors.white.withOpacity(0.16),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(tubeLeft + 4, tubeTop + 8, 4, h * 0.7)),
    );

    // 6. Outer glass tube outline (Brushed Gold & Crystal)
    final borderColor = tube.isCompletedSingleColor
        ? const Color(0xFFFBBF24)
        : isSelected
            ? const Color(0xFFFDE047)
            : isHintHighlighted
                ? const Color(0xFF34D399)
                : const Color(0xFFFDE68A).withOpacity(0.68);

    final outlinePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (isSelected || isHintHighlighted) ? 2.7 : 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(outerTubePath, outlinePaint);

    // 7. Flared brass/crystal rim lip at top
    final rimRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(tubeLeft - 3.5, tubeTop - 4.5, tubeWidth + 7.0, 6.2),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      rimRect,
      Paint()..color = const Color(0xFFFBBF24).withOpacity(0.24),
    );
    canvas.drawRRect(rimRect, outlinePaint);

    // 8. Golden Alchemical Stopper Cork when tube is solved
    if (tube.isCompletedSingleColor) {
      final corkRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(tubeLeft + 4, 1.5, tubeWidth - 8, 9.5),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        corkRect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFDE047), Color(0xFFD97706)],
          ).createShader(corkRect.outerRect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CrystalGlassTubePainter114 oldDelegate) => true;
}

/// Paints the live physical flowing liquid stream from the tilted source bottle mouth
/// directly down into the destination bottle during a pour!
class LivePourStreamOverlayPainter114 extends CustomPainter {
  final Offset spoutPoint;
  final Offset targetPoint;
  final LiquidColor114 color;
  final double wavePhase;

  LivePourStreamOverlayPainter114({
    required this.spoutPoint,
    required this.targetPoint,
    required this.color,
    required this.wavePhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final streamPath = Path()..moveTo(spoutPoint.dx, spoutPoint.dy);
    const steps = 16;
    for (int i = 1; i <= steps; i++) {
      final t = i / steps;
      final x = spoutPoint.dx +
          (targetPoint.dx - spoutPoint.dx) * t +
          math.sin(t * math.pi * 3 - wavePhase * math.pi * 6) * 2.2;
      final y = spoutPoint.dy + (targetPoint.dy - spoutPoint.dy) * t;
      streamPath.lineTo(x, y);
    }

    // Outer glow of pouring stream
    canvas.drawPath(
      streamPath,
      Paint()
        ..color = color.highlightColor.withOpacity(0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Core liquid stream
    canvas.drawPath(
      streamPath,
      Paint()
        ..color = color.primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );

    // Specular highlight thread inside stream
    canvas.drawPath(
      streamPath,
      Paint()
        ..color = color.highlightColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Splash droplets at target impact point
    final splashPaint = Paint()..color = color.highlightColor;
    for (int d = 0; d < 5; d++) {
      final angle = -math.pi + (d / 4.0) * math.pi;
      final dist = 5.0 + ((wavePhase * 3 + d * 0.2) % 1.0) * 11.0;
      final dx = targetPoint.dx + math.cos(angle) * dist;
      final dy = targetPoint.dy + math.sin(angle) * dist * 0.6;
      canvas.drawCircle(Offset(dx, dy), 2.3, splashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant LivePourStreamOverlayPainter114 oldDelegate) =>
      true;
}

class PouringStreamBanner114 extends StatelessWidget {
  final LiquidColor114 color;
  final int fromTubeNumber;
  final int toTubeNumber;
  final int layerCount;

  const PouringStreamBanner114({
    super.key,
    required this.color,
    required this.fromTubeNumber,
    required this.toTubeNumber,
    required this.layerCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color.primaryColor.withOpacity(0.24),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.highlightColor, width: 1.4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.water_drop_rounded, color: color.highlightColor, size: 16),
          const SizedBox(width: 7),
          Text(
            'Pouring $layerCount x ${color.label}: Vial #$fromTubeNumber to Vial #$toTubeNumber',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class VictoryConfettiPainter114 extends CustomPainter {
  final double progress;

  VictoryConfettiPainter114({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      const Color(0xFFFBBF24),
      const Color(0xFFF97316),
      const Color(0xFF34D399),
      const Color(0xFFFB7185),
      const Color(0xFF38BDF8),
      const Color(0xFFFDE047),
    ];

    final rng = math.Random(114);
    for (int i = 0; i < 45; i++) {
      final baseX = rng.nextDouble() * size.width;
      final speed = 0.5 + rng.nextDouble() * 0.8;
      final y = ((rng.nextDouble() + progress * speed) % 1.0) * size.height;
      final drift = math.sin(progress * math.pi * 2 + i) * 14;
      final paint = Paint()
        ..color = colors[i % colors.length].withOpacity(0.85);

      if (i % 2 == 0) {
        canvas.drawCircle(Offset(baseX + drift, y), 4.2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(baseX + drift, y),
              width: 8.5,
              height: 4.5,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant VictoryConfettiPainter114 oldDelegate) =>
      oldDelegate.progress != progress;
}
