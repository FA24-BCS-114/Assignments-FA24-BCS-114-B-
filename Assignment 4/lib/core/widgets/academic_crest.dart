import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/veritas_theme.dart';

/// Custom-painted institutional heraldic crest for VeritasReg 114.
/// Combines a classical university shield, burnished gold trim, open ledger,
/// and subtle geometric architectural symmetry.
class AcademicCrest extends StatelessWidget {
  const AcademicCrest({
    super.key,
    this.size = 96,
    this.darkBackground = false,
  });

  final double size;
  final bool darkBackground;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: AcademicCrestPainter(darkBackground: darkBackground),
      ),
    );
  }
}

class AcademicCrestPainter extends CustomPainter {
  const AcademicCrestPainter({this.darkBackground = false});

  final bool darkBackground;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Outer subtle seal ring
    final ringPaint = Paint()
      ..color = darkBackground
          ? VeritasPalette.goldBurnished.withOpacity(0.35)
          : VeritasPalette.parchmentBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.018;
    canvas.drawCircle(Offset(cx, h * 0.5), w * 0.47, ringPaint);

    // Heraldic shield path
    final shieldPath = Path()
      ..moveTo(w * 0.16, h * 0.16)
      ..quadraticBezierTo(cx, h * 0.10, w * 0.84, h * 0.16)
      ..lineTo(w * 0.84, h * 0.48)
      ..cubicTo(w * 0.84, h * 0.72, cx + w * 0.14, h * 0.84, cx, h * 0.90)
      ..cubicTo(cx - w * 0.14, h * 0.84, w * 0.16, h * 0.72, w * 0.16, h * 0.48)
      ..close();

    // Base shield fill (Deep Forest Green)
    final shieldFill = Paint()
      ..color = darkBackground
          ? VeritasPalette.forestMid
          : VeritasPalette.forestDeep
      ..style = PaintingStyle.fill;
    canvas.drawPath(shieldPath, shieldFill);

    // Inner diagonal quarter highlight (Rich Emerald) clipped to shield
    canvas.save();
    canvas.clipPath(shieldPath);
    final quarterPath = Path()
      ..moveTo(cx, h * 0.08)
      ..lineTo(w * 0.92, h * 0.08)
      ..lineTo(w * 0.92, h * 0.95)
      ..lineTo(cx, h * 0.95)
      ..close();
    canvas.drawPath(
      quarterPath,
      Paint()..color = VeritasPalette.emeraldRich.withOpacity(0.52),
    );

    // Subtle horizontal gold ribbon band across upper shield
    canvas.drawRect(
      Rect.fromLTWH(w * 0.12, h * 0.24, w * 0.76, h * 0.03),
      Paint()..color = VeritasPalette.goldBurnished.withOpacity(0.85),
    );
    canvas.restore();

    // Burnished gold double shield outline
    final goldBorder = Paint()
      ..color = VeritasPalette.goldBurnished
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.034
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(shieldPath, goldBorder);

    // Open academic ledger/book motif in Warm Ivory
    final bookPaint = Paint()
      ..color = VeritasPalette.ivoryWarm
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leftPage = Path()
      ..moveTo(cx, h * 0.64)
      ..quadraticBezierTo(w * 0.40, h * 0.59, w * 0.28, h * 0.62)
      ..lineTo(w * 0.28, h * 0.41)
      ..quadraticBezierTo(w * 0.40, h * 0.38, cx, h * 0.43);

    final rightPage = Path()
      ..moveTo(cx, h * 0.64)
      ..quadraticBezierTo(w * 0.60, h * 0.59, w * 0.72, h * 0.62)
      ..lineTo(w * 0.72, h * 0.41)
      ..quadraticBezierTo(w * 0.60, h * 0.38, cx, h * 0.43);

    canvas.drawPath(leftPage, bookPaint);
    canvas.drawPath(rightPage, bookPaint);
    canvas.drawLine(Offset(cx, h * 0.43), Offset(cx, h * 0.64), bookPaint);

    // Ledger text lines inside book
    final linePaint = Paint()
      ..color = VeritasPalette.goldSoft.withOpacity(0.85)
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.34, h * 0.48),
      Offset(w * 0.44, h * 0.475),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.34, h * 0.54),
      Offset(w * 0.44, h * 0.535),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.56, h * 0.475),
      Offset(w * 0.66, h * 0.48),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.56, h * 0.535),
      Offset(w * 0.66, h * 0.54),
      linePaint,
    );

    // 4-point institutional gold star below the book
    _drawStar(
      canvas,
      Offset(cx, h * 0.74),
      w * 0.055,
      w * 0.022,
      Paint()..color = VeritasPalette.goldBurnished,
    );
  }

  void _drawStar(
    Canvas canvas,
    Offset center,
    double outerR,
    double innerR,
    Paint paint,
  ) {
    final path = Path();
    const points = 4;
    for (var i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerR : innerR;
      final angle = (i * math.pi / points) - (math.pi / 2);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant AcademicCrestPainter oldDelegate) =>
      oldDelegate.darkBackground != darkBackground;
}
