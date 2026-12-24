import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/vault_theme.dart';

/// Draws the signature geometric VaultID 114 Shield Crest.
class VaultLogoPainter extends CustomPainter {
  const VaultLogoPainter({
    this.primaryColor = VaultColors.deepNavy,
    this.secondaryColor = VaultColors.electricBlue,
    this.accentColor = VaultColors.softCyan,
    this.onDark = false,
  });

  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Outer hexagonal/pointed shield silhouette
    final shieldPath = Path()
      ..moveTo(cx, h * 0.08)
      ..lineTo(w * 0.86, h * 0.22)
      ..quadraticBezierTo(w * 0.88, h * 0.62, cx, h * 0.92)
      ..quadraticBezierTo(w * 0.12, h * 0.62, w * 0.14, h * 0.22)
      ..close();

    final shieldPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: onDark
            ? [
                const Color(0xFF1A3A6E),
                VaultColors.electricBlue,
              ]
            : [
                primaryColor,
                secondaryColor,
              ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(shieldPath, shieldPaint);

    // Inner beveled shield outline
    final innerShieldPath = Path()
      ..moveTo(cx, h * 0.15)
      ..lineTo(w * 0.78, h * 0.265)
      ..quadraticBezierTo(w * 0.79, h * 0.59, cx, h * 0.84)
      ..quadraticBezierTo(w * 0.21, h * 0.59, w * 0.22, h * 0.265)
      ..close();

    final innerBorderPaint = Paint()
      ..color = accentColor.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, w * 0.018);
    canvas.drawPath(innerShieldPath, innerBorderPaint);

    // Subtle geometric diagonal highlight facet
    final facetPath = Path()
      ..moveTo(cx, h * 0.15)
      ..lineTo(w * 0.78, h * 0.265)
      ..lineTo(cx, cy)
      ..close();

    final facetPaint = Paint()..color = Colors.white.withOpacity(0.11);
    canvas.drawPath(facetPath, facetPaint);

    // Geometric vault diamond aperture
    final diamondRadius = w * 0.19;
    final diamondPath = Path()
      ..moveTo(cx, cy - diamondRadius)
      ..lineTo(cx + diamondRadius, cy)
      ..lineTo(cx, cy + diamondRadius)
      ..lineTo(cx - diamondRadius, cy)
      ..close();

    final diamondStroke = Paint()
      ..color = Colors.white.withOpacity(0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.8, w * 0.026)
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(diamondPath, diamondStroke);

    // Precision cyan keyhole core
    final coreDotPaint = Paint()..color = accentColor;
    canvas.drawCircle(Offset(cx, cy - h * 0.02), w * 0.055, coreDotPaint);

    final stemPath = Path()
      ..moveTo(cx - w * 0.026, cy + h * 0.015)
      ..lineTo(cx + w * 0.026, cy + h * 0.015)
      ..lineTo(cx + w * 0.038, cy + h * 0.10)
      ..lineTo(cx - w * 0.038, cy + h * 0.10)
      ..close();
    canvas.drawPath(stemPath, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant VaultLogoPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.onDark != onDark;
  }
}

/// Draws a precision orbital cyan security ring around the crest.
class _SecurityRingPainter extends CustomPainter {
  const _SecurityRingPainter({
    required this.angle,
    required this.ringColor,
  });

  final double angle;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 4;

    // Subtle track
    final trackPaint = Paint()
      ..color = ringColor.withOpacity(0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawCircle(center, radius, trackPaint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);

    // Two opposing sweeping cyan arcs
    final arcPaint = Paint()
      ..shader = SweepGradient(
        colors: [
          ringColor.withOpacity(0.05),
          ringColor,
          ringColor.withOpacity(0.1),
        ],
        stops: const [0.0, 0.35, 0.65],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 0.62, false, arcPaint);
    canvas.drawArc(rect, math.pi, math.pi * 0.52, false, arcPaint);

    // Luminous security nodes on the ring
    final nodePaint = Paint()..color = ringColor;
    canvas.drawCircle(Offset(radius, 0), 3.2, nodePaint);
    canvas.drawCircle(
      Offset(-radius, 0),
      2.4,
      Paint()..color = ringColor.withOpacity(0.75),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SecurityRingPainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.ringColor != ringColor;
  }
}

/// Animated VaultID 114 emblem with optional rotating cyan security ring.
class VaultCrestLogo extends StatefulWidget {
  const VaultCrestLogo({
    super.key,
    this.size = 96,
    this.animateRing = true,
    this.onDark = false,
  });

  final double size;
  final bool animateRing;
  final bool onDark;

  @override
  State<VaultCrestLogo> createState() => _VaultCrestLogoState();
}

class _VaultCrestLogoState extends State<VaultCrestLogo>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animateRing) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 9),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shieldSize = widget.animateRing ? widget.size * 0.7 : widget.size;

    final shield = CustomPaint(
      size: Size.square(shieldSize),
      painter: VaultLogoPainter(onDark: widget.onDark),
    );

    if (!widget.animateRing || _controller == null) {
      return SizedBox.square(
        dimension: widget.size,
        child: Center(child: shield),
      );
    }

    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller!,
        builder: (context, child) {
          return CustomPaint(
            painter: _SecurityRingPainter(
              angle: _controller!.value * 2 * math.pi,
              ringColor: VaultColors.softCyan,
            ),
            child: Center(child: child),
          );
        },
        child: shield,
      ),
    );
  }
}

/// Bespoke fintech geometric illustrations for the 3-step onboarding carousel.
enum OnboardingArtVariant {
  vaultShield,
  emailVerification,
  identityVault,
}

class OnboardingArt extends StatelessWidget {
  const OnboardingArt({
    super.key,
    required this.variant,
    this.size = 210,
  });

  final OnboardingArtVariant variant;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _OnboardingArtPainter(variant: variant),
          ),
          if (variant == OnboardingArtVariant.vaultShield)
            VaultCrestLogo(
              size: size * 0.66,
              animateRing: true,
              onDark: false,
            ),
        ],
      ),
    );
  }
}

class _OnboardingArtPainter extends CustomPainter {
  const _OnboardingArtPainter({required this.variant});

  final OnboardingArtVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Ambient fintech geometric halo
    final bgHalo = Paint()
      ..shader = RadialGradient(
        colors: [
          VaultColors.electricBlue.withOpacity(0.14),
          VaultColors.softCyan.withOpacity(0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: w * 0.5));
    canvas.drawCircle(center, w * 0.48, bgHalo);

    // Subtle precision grid rings
    final ringPaint = Paint()
      ..color = VaultColors.hairlineBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, w * 0.42, ringPaint);
    canvas.drawCircle(center, w * 0.30, ringPaint);

    switch (variant) {
      case OnboardingArtVariant.vaultShield:
        _paintOrbitAccents(canvas, size);
      case OnboardingArtVariant.emailVerification:
        _paintVerificationEnvelope(canvas, size);
      case OnboardingArtVariant.identityVault:
        _paintIdentityCard(canvas, size);
    }
  }

  void _paintOrbitAccents(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final dotPaint = Paint()..color = VaultColors.electricBlue;
    canvas.drawCircle(Offset(w * 0.16, h * 0.28), 5, dotPaint);
    canvas.drawCircle(
      Offset(w * 0.85, h * 0.70),
      4,
      Paint()..color = VaultColors.softCyan,
    );
    canvas.drawCircle(
      Offset(w * 0.80, h * 0.22),
      3.5,
      Paint()..color = VaultColors.deepNavy.withOpacity(0.55),
    );
  }

  void _paintVerificationEnvelope(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final cardRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.54),
        width: w * 0.64,
        height: h * 0.44,
      ),
      const Radius.circular(18),
    );

    canvas.drawRRect(
      cardRect,
      Paint()
        ..shader = VaultGradients.heroCard.createShader(cardRect.outerRect),
    );

    // Envelope V-flap
    final flapPath = Path()
      ..moveTo(cardRect.left + 14, cardRect.top + 14)
      ..lineTo(w * 0.5, h * 0.56)
      ..lineTo(cardRect.right - 14, cardRect.top + 14);

    canvas.drawPath(
      flapPath,
      Paint()
        ..color = VaultColors.softCyan.withOpacity(0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Verified floating seal badge
    final badgeCenter = Offset(w * 0.76, h * 0.30);
    canvas.drawCircle(
      badgeCenter,
      w * 0.125,
      Paint()..color = VaultColors.surfaceWhite,
    );
    canvas.drawCircle(
      badgeCenter,
      w * 0.105,
      Paint()..color = VaultColors.success,
    );

    final checkPath = Path()
      ..moveTo(badgeCenter.dx - 8, badgeCenter.dy)
      ..lineTo(badgeCenter.dx - 2, badgeCenter.dy + 6)
      ..lineTo(badgeCenter.dx + 9, badgeCenter.dy - 6);
    canvas.drawPath(
      checkPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintIdentityCard(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back tilted security card
    canvas.save();
    canvas.translate(w * 0.5, h * 0.5);
    canvas.rotate(-0.10);
    final backRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w * 0.64, height: h * 0.42),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      backRect,
      Paint()..color = VaultColors.electricBlue.withOpacity(0.18),
    );
    canvas.restore();

    // Front private-banking vault pass
    final frontRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.52),
        width: w * 0.68,
        height: h * 0.44,
      ),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      frontRect,
      Paint()
        ..shader = VaultGradients.heroCard.createShader(frontRect.outerRect),
    );

    // Cyan security chip
    final chipRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        frontRect.left + 18,
        frontRect.top + 18,
        24,
        18,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      chipRect,
      Paint()..color = VaultColors.softCyan.withOpacity(0.9),
    );

    // Identity lines
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(frontRect.left + 18, frontRect.bottom - 30),
      Offset(frontRect.left + 84, frontRect.bottom - 30),
      linePaint,
    );
    canvas.drawLine(
      Offset(frontRect.left + 18, frontRect.bottom - 18),
      Offset(frontRect.left + 58, frontRect.bottom - 18),
      Paint()
        ..color = Colors.white.withOpacity(0.45)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3,
    );

    // Status pulse dot
    canvas.drawCircle(
      Offset(frontRect.right - 22, frontRect.top + 24),
      5,
      Paint()..color = VaultColors.success,
    );
  }

  @override
  bool shouldRepaint(covariant _OnboardingArtPainter oldDelegate) {
    return oldDelegate.variant != variant;
  }
}
