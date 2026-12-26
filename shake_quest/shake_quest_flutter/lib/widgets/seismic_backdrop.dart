import 'dart:math' as math;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/shake_quest_theme.dart';

/// Atmospheric dark obsidian backdrop with subtle seismic waves and dot grid.
class SeismicBackdrop extends StatelessWidget {
  const SeismicBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.75, -0.7),
          radius: 1.35,
          colors: [
            Color(0xFF1E2430),
            ShakeQuestColors.obsidian,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const IgnorePointer(
            child: CustomPaint(painter: _SeismicPainter()),
          ),
          child,
        ],
      ),
    );
  }
}

class _SeismicPainter extends CustomPainter {
  const _SeismicPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()
      ..color = ShakeQuestColors.gridLine.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    const spacing = 28.0;
    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.25, dotPaint);
      }
    }

    // Subtle diagonal accent stripe in top corner
    final stripePaint = Paint()
      ..color = ShakeQuestColors.voltageLime.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    final stripePath = Path()
      ..moveTo(size.width * 0.52, 0)
      ..lineTo(size.width * 0.72, 0)
      ..lineTo(size.width, size.height * 0.24)
      ..lineTo(size.width, size.height * 0.36)
      ..close();
    canvas.drawPath(stripePath, stripePaint);

    // Three layered seismic wave lines across the lower background
    _drawWave(
      canvas,
      size,
      baseY: size.height * 0.80,
      amplitude: 16,
      frequency: 2.2,
      phase: 0.3,
      color: ShakeQuestColors.voltageLime.withValues(alpha: 0.14),
      strokeWidth: 2,
    );
    _drawWave(
      canvas,
      size,
      baseY: size.height * 0.85,
      amplitude: 24,
      frequency: 3.1,
      phase: 1.4,
      color: ShakeQuestColors.teal.withValues(alpha: 0.11),
      strokeWidth: 1.5,
    );
    _drawWave(
      canvas,
      size,
      baseY: size.height * 0.90,
      amplitude: 12,
      frequency: 4.5,
      phase: 2.6,
      color: ShakeQuestColors.coral.withValues(alpha: 0.12),
      strokeWidth: 1.5,
    );
  }

  void _drawWave(
    Canvas canvas,
    Size size, {
    required double baseY,
    required double amplitude,
    required double frequency,
    required double phase,
    required Color color,
    required double strokeWidth,
  }) {
    final path = Path();
    const steps = 64;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * size.width;
      final envelope = math.sin(t * math.pi);
      final y =
          baseY +
          math.sin(t * math.pi * 2 * frequency + phase) * amplitude * envelope;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
