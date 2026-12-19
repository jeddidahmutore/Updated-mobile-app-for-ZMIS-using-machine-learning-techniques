import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// Full screen "2050" backdrop: deep space gradient, glowing nebula orbs,
/// a faint perspective grid and a scatter of stars. Painted once (no animation)
/// so it costs nothing while screens scroll.
class CosmicBackground extends StatelessWidget {
  const CosmicBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? const [Color(0xFF070B1F), Color(0xFF050816), Color(0xFF02040C)]
                  : const [Color(0xFFF9FBFF), Color(0xFFEFF3FC), Color(0xFFE3E9F7)],
            ),
          ),
        ),
        RepaintBoundary(child: CustomPaint(painter: _CosmosPainter(dark))),
        if (child != null) child!,
      ],
    );
  }
}

class _CosmosPainter extends CustomPainter {
  const _CosmosPainter(this.dark);
  final bool dark;

  void _orb(Canvas canvas, Offset c, double r, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(colors: [color, color.withAlpha(0)]).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // Nebula glows
    _orb(canvas, Offset(w * 0.05, h * 0.08), w * 0.75, dark ? const Color(0x3300E5FF) : const Color(0x2900C8F0));
    _orb(canvas, Offset(w * 1.0, h * 0.35), w * 0.70, dark ? const Color(0x2E9D6BFF) : const Color(0x229D6BFF));
    _orb(canvas, Offset(w * 0.3, h * 1.0), w * 0.80, dark ? const Color(0x262F7BFF) : const Color(0x1F2F7BFF));

    // Perspective grid on the lower part of the screen
    final grid = Paint()
      ..color = dark ? const Color(0x1400E5FF) : const Color(0x142F5BBF)
      ..strokeWidth = 1;
    final horizon = h * 0.62;
    for (var i = 0; i < 14; i++) {
      final t = i / 13;
      final y = horizon + (h - horizon) * t * t;
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }
    for (var i = -8; i <= 8; i++) {
      final x = w / 2 + i * w / 8;
      canvas.drawLine(Offset(w / 2 + i * w / 40, horizon), Offset(x * 1.0 + i * w / 6, h), grid);
    }

    // Stars
    final rnd = math.Random(2050);
    final star = Paint();
    for (var i = 0; i < 90; i++) {
      final p = Offset(rnd.nextDouble() * w, rnd.nextDouble() * h * 0.7);
      final a = 40 + rnd.nextInt(150);
      star.color = dark ? Colors.white.withAlpha(a) : const Color(0xFF2F5BBF).withAlpha(a ~/ 4);
      canvas.drawCircle(p, rnd.nextDouble() * 1.2 + 0.3, star);
    }
  }

  @override
  bool shouldRepaint(covariant _CosmosPainter oldDelegate) => oldDelegate.dark != dark;
}
