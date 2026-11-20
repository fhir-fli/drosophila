import 'dart:math' as math;

import 'package:drosophila_flutter/src/theme/drosophila_theme.dart';
import 'package:material_ui/material_ui.dart';

class ScoreRing extends StatelessWidget {
  const ScoreRing({
    required this.score,
    this.size = 56,
    super.key,
  });

  final double score;
  final double size;

  Color get _color {
    if (score >= 0.7) return DrosophilaColors.scoreHigh;
    if (score >= 0.4) return DrosophilaColors.scoreMedium;
    return DrosophilaColors.scoreLow;
  }

  @override
  Widget build(BuildContext context) {
    final percent = (score * 100).round();
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(score: score, color: _color),
        child: Center(
          child: Text(
            '$percent%',
            style: TextStyle(
              fontSize: size * 0.26,
              fontWeight: FontWeight.w700,
              color: _color,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.score, required this.color});

  final double score;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 6) / 2;
    const strokeWidth = 5.0;

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = color.withValues(alpha: 0.15),
    );

    // Score arc
    // ignore: cascade_invocations
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * score,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.score != score || old.color != color;
}
