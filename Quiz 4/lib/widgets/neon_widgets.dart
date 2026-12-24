import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme/neon_theme.dart';

class NeonBevelButton extends StatelessWidget {
  const NeonBevelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.color = NeonPalette.cyan,
    this.compact = false,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final activeColor = enabled ? color : NeonPalette.panelBorder;
    final bevelDark = NeonPalette.darken(activeColor, 0.28);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 18,
            vertical: compact ? 11 : 14,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                activeColor.withOpacity(enabled ? 0.28 : 0.08),
                NeonPalette.panelGlass,
              ],
            ),
            border: Border.all(
              color: activeColor.withOpacity(enabled ? 0.85 : 0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: bevelDark,
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
              if (enabled)
                BoxShadow(
                  color: activeColor.withOpacity(0.24),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: activeColor, size: compact ? 18 : 22),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: subtitle != null
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NeonTheme.display(
                        size: compact ? 13 : 15,
                        color: enabled
                            ? NeonPalette.textPrimary
                            : NeonPalette.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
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
            ],
          ),
        ),
      ),
    );
  }
}

class NeonGlassCard extends StatelessWidget {
  const NeonGlassCard({
    super.key,
    required this.child,
    this.accentColor = NeonPalette.cyan,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final Color accentColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            NeonPalette.panelGlass.withOpacity(0.95),
            NeonPalette.graphite.withOpacity(0.92),
          ],
        ),
        border: Border.all(
          color: accentColor.withOpacity(0.38),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
            offset: const Offset(0, 6),
            blurRadius: 12,
          ),
        ],
      ),
      child: child,
    );
  }
}

class Mini3DBrickIcon extends StatelessWidget {
  const Mini3DBrickIcon({
    super.key,
    required this.label,
    required this.color,
    this.brickType = BrickType.normal,
    this.width = 56,
    this.height = 38,
  });

  final String label;
  final Color color;
  final BrickType brickType;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width + 6,
      height: height + 6,
      child: CustomPaint(
        painter: _Mini3DBrickPainter(
          label: label,
          color: color,
          brickType: brickType,
        ),
      ),
    );
  }
}

class _Mini3DBrickPainter extends CustomPainter {
  _Mini3DBrickPainter({
    required this.label,
    required this.color,
    required this.brickType,
  });

  final String label;
  final Color color;
  final BrickType brickType;

  @override
  void paint(Canvas canvas, Size size) {
    const depth = 5.0;
    final rect = Rect.fromLTWH(0, 0, size.width - depth, size.height - depth);
    final darkBottom = NeonPalette.darken(color, 0.28);
    final darkRight = NeonPalette.darken(color, 0.20);

    // Bottom 3D bevel
    final bottomPath = Path()
      ..moveTo(rect.left + 4, rect.bottom)
      ..lineTo(rect.right - 2, rect.bottom)
      ..lineTo(rect.right + depth - 2, rect.bottom + depth)
      ..lineTo(rect.left + depth + 2, rect.bottom + depth)
      ..close();
    canvas.drawPath(bottomPath, Paint()..color = darkBottom);

    // Right 3D bevel
    final rightPath = Path()
      ..moveTo(rect.right, rect.top + 4)
      ..lineTo(rect.right + depth, rect.top + depth + 2)
      ..lineTo(rect.right + depth, rect.bottom + depth - 2)
      ..lineTo(rect.right, rect.bottom - 1)
      ..close();
    canvas.drawPath(rightPath, Paint()..color = darkRight);

    // Front face
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(6));
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            NeonPalette.lighten(color, 0.12),
            color,
            NeonPalette.darken(color, 0.14),
          ],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = Colors.white.withOpacity(0.6),
    );

    if (brickType == BrickType.armored) {
      final rivet = Paint()..color = Colors.white.withOpacity(0.85);
      canvas.drawCircle(Offset(rect.left + 5, rect.top + 5), 1.8, rivet);
      canvas.drawCircle(Offset(rect.right - 5, rect.top + 5), 1.8, rivet);
      canvas.drawCircle(Offset(rect.left + 5, rect.bottom - 5), 1.8, rivet);
      canvas.drawCircle(Offset(rect.right - 5, rect.bottom - 5), 1.8, rivet);
    }

    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontFamily: 'Roboto',
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w900,
          shadows: [Shadow(color: Colors.black87, blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _Mini3DBrickPainter oldDelegate) => false;
}

class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.stars,
    this.size = 18,
  });

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final filled = index < stars;
        return Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: filled ? NeonPalette.amber : NeonPalette.panelBorder,
        );
      }),
    );
  }
}
