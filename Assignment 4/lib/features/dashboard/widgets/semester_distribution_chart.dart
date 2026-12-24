import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/veritas_theme.dart';

/// CustomPainter horizontal bar chart visualizing active enrollment across Semesters 1–8.
class SemesterDistributionChart extends StatelessWidget {
  const SemesterDistributionChart({
    super.key,
    required this.distribution,
  });

  final Map<int, int> distribution;

  @override
  Widget build(BuildContext context) {
    final total = distribution.values.fold<int>(0, (sum, v) => sum + v);
    if (total == 0) {
      return Container(
        height: 168,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VeritasPalette.ivoryWarm,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: VeritasPalette.parchmentBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.bar_chart_rounded,
              color: VeritasPalette.goldBurnished,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              'No semester enrollment data yet',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: VeritasPalette.inkSecondary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              'Add student records to populate the distribution ledger.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 232,
      width: double.infinity,
      child: CustomPaint(
        painter: _SemesterBarChartPainter(
          distribution: distribution,
          labelStyle: Theme.of(context).textTheme.labelMedium!.copyWith(
                color: VeritasPalette.inkSecondary,
                fontFeatures: VeritasTheme.tabularFigures,
              ),
          valueStyle: Theme.of(context).textTheme.labelMedium!.copyWith(
                color: VeritasPalette.forestDeep,
                fontWeight: FontWeight.w800,
                fontFeatures: VeritasTheme.tabularFigures,
              ),
        ),
      ),
    );
  }
}

class _SemesterBarChartPainter extends CustomPainter {
  const _SemesterBarChartPainter({
    required this.distribution,
    required this.labelStyle,
    required this.valueStyle,
  });

  final Map<int, int> distribution;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  @override
  void paint(Canvas canvas, Size size) {
    const semesters = <int>[1, 2, 3, 4, 5, 6, 7, 8];
    const leftLabelWidth = 54.0;
    const rightCountWidth = 36.0;
    const verticalPadding = 6.0;

    const chartLeft = leftLabelWidth;
    final chartRight = math.max(chartLeft + 40, size.width - rightCountWidth);
    final chartWidth = chartRight - chartLeft;

    final maxCount = distribution.values.fold<int>(
      1,
      (prev, value) => value > prev ? value : prev,
    );

    final rowHeight = (size.height - verticalPadding * 2) / semesters.length;
    final barHeight = math.min(14.0, rowHeight * 0.56);

    // Subtle vertical parchment gridlines (0%, 25%, 50%, 75%, 100%)
    final gridPaint = Paint()
      ..color = VeritasPalette.parchmentBorder.withOpacity(0.75)
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final gx = chartLeft + (chartWidth * i / 4);
      canvas.drawLine(
        Offset(gx, verticalPadding),
        Offset(gx, size.height - verticalPadding),
        gridPaint,
      );
    }

    final trackPaint = Paint()..color = VeritasPalette.ivoryWarm;

    for (var idx = 0; idx < semesters.length; idx++) {
      final sem = semesters[idx];
      final count = distribution[sem] ?? 0;
      final rowTop = verticalPadding + idx * rowHeight;
      final centerY = rowTop + rowHeight / 2;

      // Left semester label ("Sem 1")
      final labelPainter = TextPainter(
        text: TextSpan(text: 'Sem $sem', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: leftLabelWidth - 8);
      labelPainter.paint(
        canvas,
        Offset(0, centerY - labelPainter.height / 2),
      );

      // Track background
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          chartLeft,
          centerY - barHeight / 2,
          chartWidth,
          barHeight,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(trackRect, trackPaint);

      // Filled bar in Forest Green / Rich Emerald / Burnished Gold cadence
      if (count > 0) {
        final fraction = (count / maxCount).clamp(0.06, 1.0);
        final barColor = sem.isEven
            ? VeritasPalette.emeraldRich
            : (sem == 1 || sem == 5
                ? VeritasPalette.forestDeep
                : VeritasPalette.goldBurnished);

        final fillRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            chartLeft,
            centerY - barHeight / 2,
            chartWidth * fraction,
            barHeight,
          ),
          const Radius.circular(6),
        );
        canvas.drawRRect(fillRect, Paint()..color = barColor);
      }

      // Right tabular count
      final valuePainter = TextPainter(
        text: TextSpan(text: '$count', style: valueStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rightCountWidth - 4);
      valuePainter.paint(
        canvas,
        Offset(
          size.width - valuePainter.width,
          centerY - valuePainter.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SemesterBarChartPainter oldDelegate) {
    if (oldDelegate.distribution.length != distribution.length) return true;
    for (final entry in distribution.entries) {
      if (oldDelegate.distribution[entry.key] != entry.value) return true;
    }
    return false;
  }
}
