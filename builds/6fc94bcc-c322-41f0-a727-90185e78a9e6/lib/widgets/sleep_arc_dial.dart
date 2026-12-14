import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/sleep_theme.dart';

class SleepArcDial extends StatelessWidget {
  const SleepArcDial({
    super.key,
    required this.bedtimeMinutes,
    required this.wakeMinutes,
    required this.isTracking,
    required this.elapsedLabel,
  });

  final int bedtimeMinutes;
  final int wakeMinutes;
  final bool isTracking;
  final String elapsedLabel;

  @override
  Widget build(BuildContext context) {
    var diff = wakeMinutes - bedtimeMinutes;
    if (diff <= 0) diff += 24 * 60;
    final hours = diff ~/ 60;
    final mins = diff % 60;

    return SizedBox(
      width: 260,
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(260, 260),
            painter: _SleepArcPainter(
              bedtimeMinutes: bedtimeMinutes,
              wakeMinutes: wakeMinutes,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isTracking ? 'SESSION ACTIVE' : 'SLEEP TARGET',
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  color: SleepTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isTracking
                    ? elapsedLabel
                    : '${hours}h ${mins.toString().padLeft(2, '0')}m',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_formatClock(bedtimeMinutes)} – ${_formatClock(wakeMinutes)}',
                style: const TextStyle(
                  fontSize: 13,
                  color: SleepTheme.moonAmber,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatClock(int totalMinutes) {
    final h = (totalMinutes ~/ 60) % 24;
    final m = totalMinutes % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }
}

class _SleepArcPainter extends CustomPainter {
  _SleepArcPainter({
    required this.bedtimeMinutes,
    required this.wakeMinutes,
  });

  final int bedtimeMinutes;
  final int wakeMinutes;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 22;

    final trackPaint = Paint()
      ..color = SleepTheme.surfaceElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Subtle 24-hour tick marks
    final tickPaint = Paint()
      ..color = SleepTheme.textSecondary.withOpacity(0.28)
      ..strokeWidth = 1.5;

    for (var i = 0; i < 24; i++) {
      final angle = (i / 24.0) * 2 * math.pi - math.pi / 2;
      final inner = Offset(
        center.dx + (radius - 16) * math.cos(angle),
        center.dy + (radius - 16) * math.sin(angle),
      );
      final outer = Offset(
        center.dx + (radius - 22) * math.cos(angle),
        center.dy + (radius - 22) * math.sin(angle),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    final startAngle = (bedtimeMinutes / (24 * 60)) * 2 * math.pi - math.pi / 2;
    var spanMinutes = wakeMinutes - bedtimeMinutes;
    if (spanMinutes <= 0) spanMinutes += 24 * 60;
    final sweepAngle = (spanMinutes / (24 * 60)) * 2 * math.pi;

    final arcPaint = Paint()
      ..shader = const SweepGradient(
        colors: [SleepTheme.remIndigo, SleepTheme.moonAmber],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );

    final bedPoint = Offset(
      center.dx + radius * math.cos(startAngle),
      center.dy + radius * math.sin(startAngle),
    );
    final wakePoint = Offset(
      center.dx + radius * math.cos(startAngle + sweepAngle),
      center.dy + radius * math.sin(startAngle + sweepAngle),
    );

    canvas.drawCircle(
      bedPoint,
      11,
      Paint()..color = SleepTheme.remIndigo,
    );
    canvas.drawCircle(
      wakePoint,
      11,
      Paint()..color = SleepTheme.moonAmber,
    );
  }

  @override
  bool shouldRepaint(covariant _SleepArcPainter oldDelegate) {
    return oldDelegate.bedtimeMinutes != bedtimeMinutes ||
        oldDelegate.wakeMinutes != wakeMinutes;
  }
}
