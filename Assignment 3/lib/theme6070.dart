// ignore_for_file: deprecated_member_use

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'models/weather_models_114.dart';

/// Solaris 114 Luxury Sunset-Amber, Terracotta & Volcanic Espresso Design System
/// Built for Harry (FA24-BCS-114) — Completely distinct from standard blue/navy UIs
class Theme6070 {
  static const Color espressoDark = Color(0xFF110C09);
  static const Color volcanicSurface = Color(0xFF1B130E);
  static const Color bronzeCard = Color(0xFF251A13);
  static const Color smokedGlass = Color(0xFF2E2017);

  static const Color solarGold = Color(0xFFF59E0B);
  static const Color amberBright = Color(0xFFFBBF24);
  static const Color terracotta = Color(0xFFF97316);
  static const Color sunsetRose = Color(0xFFFB7185);
  static const Color desertSand = Color(0xFFFEF3C7);
  static const Color oasisMint = Color(0xFF34D399);
  static const Color warmMuted = Color(0xFFD6C3B3);

  // Legacy aliases for compatibility
  static const Color neonCyan = amberBright;
  static const Color neonPurple = terracotta;
  static const Color neonPink = sunsetRose;
  static const Color neonGreen = Color(0xFF34D399);
  static const Color neonOrange = terracotta;
  static const Color neonYellow = amberBright;
  static const Color neonBlue = Color(0xFF38BDF8);
  static const Color spaceObsidian = espressoDark;
  static const Color spaceNavy = volcanicSurface;

  static LinearGradient getHeroBannerGradient(String condition) {
    final lower = condition.toLowerCase();
    if (lower.contains('rain') || lower.contains('thunder')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF2B1B18),
          Color(0xFF3D221A),
          Color(0xFF1A1210),
        ],
      );
    } else if (lower.contains('cloud')) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF332016),
          Color(0xFF472A1A),
          Color(0xFF1E140F),
        ],
      );
    }
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF452310),
        Color(0xFF6B3212),
        Color(0xFF28150C),
      ],
    );
  }

  static BoxDecoration getBronzeCard({
    Color? borderAccent,
    double radius = 24,
  }) {
    final accent = borderAccent ?? solarGold;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF281C15),
          Color(0xFF1B130E),
        ],
      ),
      border: Border.all(
        color: accent.withOpacity(0.32),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.42),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}

class WeatherIcon6070 {
  static IconData getMaterialIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
      case 'sunny':
        return Icons.wb_sunny_rounded;
      case 'clouds':
      case 'cloudy':
        return Icons.wb_cloudy_rounded;
      case 'rain':
      case 'rainy':
      case 'drizzle':
        return Icons.grain_rounded;
      case 'thunderstorm':
        return Icons.thunderstorm_rounded;
      case 'snow':
        return Icons.ac_unit_rounded;
      default:
        return Icons.wb_twilight_rounded;
    }
  }

  static Color getIconColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
      case 'sunny':
        return Theme6070.amberBright;
      case 'clouds':
      case 'cloudy':
        return const Color(0xFFFDBA74);
      case 'rain':
      case 'rainy':
      case 'drizzle':
        return const Color(0xFF38BDF8);
      case 'thunderstorm':
        return Theme6070.sunsetRose;
      default:
        return Theme6070.terracotta;
    }
  }
}

/// Custom vector weather artwork with warm golden sun, terracotta clouds & dynamic particles
class HolographicWeatherArt114 extends StatelessWidget {
  final String condition;
  final double size;
  final double phase;

  const HolographicWeatherArt114({
    super.key,
    required this.condition,
    this.size = 96,
    this.phase = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SolarisWeatherArtPainter114(
          condition: condition,
          phase: phase,
        ),
      ),
    );
  }
}

class _SolarisWeatherArtPainter114 extends CustomPainter {
  final String condition;
  final double phase;

  _SolarisWeatherArtPainter114({
    required this.condition,
    required this.phase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.28;
    final lower = condition.toLowerCase();

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          Theme6070.amberBright.withOpacity(0.38),
          Theme6070.terracotta.withOpacity(0.12),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.48));
    canvas.drawCircle(center, size.width * 0.48, glow);

    if (lower.contains('clear') || lower.contains('sun')) {
      _drawGoldenOrb(canvas, center, r * 1.05);
    } else if (lower.contains('rain') || lower.contains('drizzle')) {
      _drawGoldenOrb(
        canvas,
        Offset(center.dx - r * 0.4, center.dy - r * 0.42),
        r * 0.62,
      );
      _drawWarmCloud(canvas, Offset(center.dx + 4, center.dy - 2), r * 1.05);
      _drawRainDrops(canvas, center, r);
    } else if (lower.contains('thunder')) {
      _drawWarmCloud(canvas, Offset(center.dx, center.dy - 4), r * 1.1);
      _drawLightning(canvas, center, r);
    } else {
      _drawGoldenOrb(
        canvas,
        Offset(center.dx - r * 0.35, center.dy - r * 0.32),
        r * 0.72,
      );
      _drawWarmCloud(canvas, Offset(center.dx + 5, center.dy + 4), r * 1.05);
    }
  }

  void _drawGoldenOrb(Canvas canvas, Offset c, double radius) {
    final rayPaint = Paint()
      ..color = Theme6070.amberBright.withOpacity(0.85)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi / 6) + (phase * math.pi * 2);
      final p1 = Offset(
        c.dx + math.cos(angle) * (radius * 1.2),
        c.dy + math.sin(angle) * (radius * 1.2),
      );
      final p2 = Offset(
        c.dx + math.cos(angle) * (radius * 1.48),
        c.dy + math.sin(angle) * (radius * 1.48),
      );
      canvas.drawLine(p1, p2, rayPaint);
    }

    final sunPaint = Paint()
      ..shader = const RadialGradient(
        colors: [
          Color(0xFFFFFBEB),
          Color(0xFFFBBF24),
          Color(0xFFEA580C),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: radius));
    canvas.drawCircle(c, radius, sunPaint);
  }

  void _drawWarmCloud(Canvas canvas, Offset c, double scale) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            c.dx - scale * 0.85,
            c.dy - scale * 0.14,
            c.dx + scale * 0.85,
            c.dy + scale * 0.42,
          ),
          Radius.circular(scale * 0.35),
        ),
      )
      ..addOval(
        Rect.fromCircle(
          center: Offset(c.dx - scale * 0.32, c.dy - scale * 0.18),
          radius: scale * 0.44,
        ),
      )
      ..addOval(
        Rect.fromCircle(
          center: Offset(c.dx + scale * 0.22, c.dy - scale * 0.28),
          radius: scale * 0.52,
        ),
      );

    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFFBEB),
          Color(0xFFFED7AA),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: scale));

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(
      path,
      Paint()
        ..color = Theme6070.amberBright.withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawRainDrops(Canvas canvas, Offset c, double r) {
    final dropPaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    for (int i = -1; i <= 1; i++) {
      final start = Offset(c.dx + i * (r * 0.46), c.dy + r * 0.62);
      final end = Offset(start.dx - r * 0.16, start.dy + r * 0.42);
      canvas.drawLine(start, end, dropPaint);
    }
  }

  void _drawLightning(Canvas canvas, Offset c, double r) {
    final bolt = Path()
      ..moveTo(c.dx + 2, c.dy + r * 0.3)
      ..lineTo(c.dx - r * 0.3, c.dy + r * 0.85)
      ..lineTo(c.dx + 2, c.dy + r * 0.85)
      ..lineTo(c.dx - r * 0.15, c.dy + r * 1.38)
      ..lineTo(c.dx + r * 0.38, c.dy + r * 0.72)
      ..lineTo(c.dx + 4, c.dy + r * 0.72)
      ..close();
    canvas.drawPath(bolt, Paint()..color = Theme6070.amberBright);
  }

  @override
  bool shouldRepaint(covariant _SolarisWeatherArtPainter114 oldDelegate) =>
      oldDelegate.condition != condition || oldDelegate.phase != phase;
}

/// Interactive 24-Hour Cubic Bezier Spline Temperature & Rain Curve Chart
class SolarisSplineChart114 extends StatelessWidget {
  final List<HourlyPoint114> hourly;
  final bool useFahrenheit;
  final int selectedIndex;
  final ValueChanged<int> onSelectSlot;

  const SolarisSplineChart114({
    super.key,
    required this.hourly,
    required this.useFahrenheit,
    required this.selectedIndex,
    required this.onSelectSlot,
  });

  @override
  Widget build(BuildContext context) {
    if (hourly.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: Theme6070.getBronzeCard(
        borderAccent: Theme6070.amberBright,
        radius: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.timeline_rounded,
                      color: Theme6070.amberBright,
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '24-HR THERMAL SPLINE',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: Theme6070.desertSand,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme6070.terracotta.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: Theme6070.terracotta.withOpacity(0.5)),
                ),
                child: Text(
                  '${hourly[selectedIndex].timeLabel} • ${_fmtTemp(hourly[selectedIndex].tempCelsius)} • Rain ${hourly[selectedIndex].popPercent}%',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Theme6070.amberBright,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 132,
            width: double.infinity,
            child: CustomPaint(
              painter: _BezierThermalChartPainter114(
                hourly: hourly,
                useFahrenheit: useFahrenheit,
                selectedIndex: selectedIndex,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(hourly.length, (i) {
              final h = hourly[i];
              final isSel = i == selectedIndex;
              return GestureDetector(
                onTap: () => onSelectSlot(i),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                  decoration: BoxDecoration(
                    color: isSel
                        ? Theme6070.solarGold.withOpacity(0.24)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: isSel
                        ? Border.all(
                            color: Theme6070.amberBright.withOpacity(0.7),
                          )
                        : null,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        WeatherIcon6070.getMaterialIcon(h.condition),
                        size: 15,
                        color: isSel
                            ? Theme6070.amberBright
                            : Theme6070.warmMuted,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        i == 0 ? 'NOW' : h.timeLabel,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight:
                              isSel ? FontWeight.w900 : FontWeight.w600,
                          color: isSel
                              ? Theme6070.desertSand
                              : Theme6070.warmMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  String _fmtTemp(double c) {
    final v = useFahrenheit ? (c * 9 / 5) + 32 : c;
    return '${v.toStringAsFixed(1)}${useFahrenheit ? "°F" : "°C"}';
  }
}

class _BezierThermalChartPainter114 extends CustomPainter {
  final List<HourlyPoint114> hourly;
  final bool useFahrenheit;
  final int selectedIndex;

  _BezierThermalChartPainter114({
    required this.hourly,
    required this.useFahrenheit,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (hourly.length < 2) return;

    final values = hourly
        .map((e) => useFahrenheit ? (e.tempCelsius * 9 / 5) + 32 : e.tempCelsius)
        .toList();
    double minV = values.reduce(math.min);
    double maxV = values.reduce(math.max);
    if ((maxV - minV).abs() < 1.0) {
      maxV += 2.0;
      minV -= 2.0;
    }

    const topPad = 24.0;
    const bottomPad = 14.0;
    final chartH = size.height - topPad - bottomPad;
    final stepX = size.width / (values.length - 1);

    final pts = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final norm = (values[i] - minV) / (maxV - minV);
      final x = i * stepX;
      final y = topPad + chartH * (1.0 - norm);
      pts.add(Offset(x, y));
    }

    // Horizontal reference grid lines
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.07)
      ..strokeWidth = 1;
    for (int g = 0; g < 3; g++) {
      final gy = topPad + (chartH / 2) * g;
      canvas.drawLine(Offset(0, gy), Offset(size.width, gy), gridPaint);
    }

    // Smooth cubic Bezier path
    final curvePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      curvePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(curvePath)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme6070.solarGold.withOpacity(0.42),
            Theme6070.terracotta.withOpacity(0.08),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    canvas.drawPath(
      curvePath,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Theme6070.amberBright,
            Theme6070.terracotta,
            Theme6070.sunsetRose,
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // Draw nodes and temperature labels
    for (int i = 0; i < pts.length; i++) {
      final p = pts[i];
      final isSel = i == selectedIndex;
      if (isSel) {
        canvas.drawLine(
          Offset(p.dx, topPad - 6),
          Offset(p.dx, size.height),
          Paint()
            ..color = Theme6070.amberBright.withOpacity(0.35)
            ..strokeWidth = 1.4,
        );
        canvas.drawCircle(
          p,
          8,
          Paint()..color = Theme6070.amberBright.withOpacity(0.28),
        );
      }
      canvas.drawCircle(
        p,
        isSel ? 5.0 : 3.4,
        Paint()
          ..color = isSel ? Theme6070.desertSand : Theme6070.amberBright,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '${values[i].round()}°',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: isSel ? 11.5 : 10,
            fontWeight: isSel ? FontWeight.w900 : FontWeight.w700,
            color: isSel ? Theme6070.desertSand : Theme6070.warmMuted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          (p.dx - tp.width / 2).clamp(0.0, size.width - tp.width),
          p.dy - 19,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BezierThermalChartPainter114 oldDelegate) =>
      true;
}

/// Custom Painted Solar Horizon Arc & 360° Wind Vector Compass Dial Row
class SolarisAstronomyAndCompassRow114 extends StatelessWidget {
  final TelemetryWeather114 weather;

  const SolarisAstronomyAndCompassRow114({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: Theme6070.getBronzeCard(
              borderAccent: Theme6070.solarGold,
              radius: 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.wb_twilight_rounded,
                      color: Theme6070.amberBright,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'SOLAR HORIZON ARC',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: Theme6070.desertSand,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 76,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _SolarHorizonArcPainter114(),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Rise ${weather.formatClock(weather.sunriseUnix)}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Theme6070.amberBright,
                      ),
                    ),
                    Text(
                      'Set ${weather.formatClock(weather.sunsetUnix)}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Theme6070.sunsetRose,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: Theme6070.getBronzeCard(
              borderAccent: Theme6070.terracotta,
              radius: 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.explore_rounded,
                      color: Theme6070.terracotta,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      '360° WIND COMPASS',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: Theme6070.desertSand,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 76,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _WindCompassPainter114(
                      degree: weather.windDegree,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${weather.windSpeed.toStringAsFixed(1)} m/s',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Theme6070.amberBright,
                      ),
                    ),
                    Text(
                      '${weather.windDirectionCardinal} (${weather.windDegree}°)',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Theme6070.warmMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SolarHorizonArcPainter114 extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 8);
    final radius = math.min(size.width * 0.42, size.height - 16);

    // Horizon baseline
    canvas.drawLine(
      Offset(8, center.dy),
      Offset(size.width - 8, center.dy),
      Paint()
        ..color = Colors.white24
        ..strokeWidth = 1.2,
    );

    final arcRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      arcRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Theme6070.amberBright,
            Theme6070.terracotta,
            Theme6070.sunsetRose,
          ],
        ).createShader(arcRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    // Sun position at 62% of daylight arc
    const sunAngle = math.pi + (math.pi * 0.62);
    final sunOffset = Offset(
      center.dx + math.cos(sunAngle) * radius,
      center.dy + math.sin(sunAngle) * radius,
    );
    canvas.drawCircle(
      sunOffset,
      11,
      Paint()..color = Theme6070.amberBright.withOpacity(0.28),
    );
    canvas.drawCircle(
      sunOffset,
      5.5,
      Paint()..color = Theme6070.desertSand,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WindCompassPainter114 extends CustomPainter {
  final int degree;

  _WindCompassPainter114({required this.degree});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.44;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Theme6070.solarGold.withOpacity(0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    for (int i = 0; i < 12; i++) {
      final a = i * (math.pi / 6);
      final p1 = Offset(
        center.dx + math.cos(a) * (radius * 0.82),
        center.dy + math.sin(a) * (radius * 0.82),
      );
      final p2 = Offset(
        center.dx + math.cos(a) * radius,
        center.dy + math.sin(a) * radius,
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = Colors.white30
          ..strokeWidth = 1.2,
      );
    }

    final rad = (degree - 90) * (math.pi / 180.0);
    final tip = Offset(
      center.dx + math.cos(rad) * (radius * 0.76),
      center.dy + math.sin(rad) * (radius * 0.76),
    );
    final tail = Offset(
      center.dx - math.cos(rad) * (radius * 0.45),
      center.dy - math.sin(rad) * (radius * 0.45),
    );

    canvas.drawLine(
      tail,
      tip,
      Paint()
        ..color = Theme6070.terracotta
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(tip, 4.0, Paint()..color = Theme6070.amberBright);
    canvas.drawCircle(center, 3.0, Paint()..color = Theme6070.desertSand);
  }

  @override
  bool shouldRepaint(covariant _WindCompassPainter114 oldDelegate) =>
      oldDelegate.degree != degree;
}
