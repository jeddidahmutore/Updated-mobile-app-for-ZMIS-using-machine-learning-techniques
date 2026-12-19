import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// Animated holographic emblem: counter rotating neon rings around a core icon.
class HoloEmblem extends StatefulWidget {
  const HoloEmblem({super.key, this.size = 150, this.icon = Icons.diamond_outlined});

  final double size;
  final IconData icon;

  @override
  State<HoloEmblem> createState() => _HoloEmblemState();
}

class _HoloEmblemState extends State<HoloEmblem> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) => CustomPaint(painter: _RingsPainter(_c.value), child: child),
        child: Center(
          child: Container(
            width: widget.size * 0.42,
            height: widget.size * 0.42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(colors: [Color(0x6600E5FF), Color(0x0000E5FF)]),
              boxShadow: [BoxShadow(color: AppColors.accent.withAlpha(120), blurRadius: 40)],
            ),
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (r) => const LinearGradient(colors: AppColors.primaryGradient).createShader(r),
              child: Icon(widget.icon, size: widget.size * 0.28),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    void arc(double radius, double start, double sweep, Color color, double width) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..color = color;
      canvas.drawArc(Rect.fromCircle(center: c, radius: radius), start, sweep, false, p);
    }

    final a = t * 2 * math.pi;
    // outer dashed ring
    for (var i = 0; i < 36; i++) {
      final ang = a * 0.5 + i * math.pi / 18;
      arc(r * 0.96, ang, math.pi / 40, AppColors.accent.withAlpha(110), 2);
    }
    arc(r * 0.82, a, math.pi * 1.2, AppColors.accent.withAlpha(200), 2.5);
    arc(r * 0.82, a + math.pi * 1.35, math.pi * 0.4, AppColors.accentViolet.withAlpha(200), 2.5);
    arc(r * 0.68, -a * 1.4, math.pi * 0.9, AppColors.accentViolet.withAlpha(180), 2);
    arc(r * 0.68, -a * 1.4 + math.pi, math.pi * 0.6, AppColors.primary.withAlpha(180), 2);

    // orbiting node
    final node = Offset(c.dx + r * 0.82 * math.cos(a + math.pi * 1.2), c.dy + r * 0.82 * math.sin(a + math.pi * 1.2));
    canvas.drawCircle(node, 4, Paint()..color = Colors.white);
    canvas.drawCircle(node, 10, Paint()..color = AppColors.accent.withAlpha(70));
  }

  @override
  bool shouldRepaint(covariant _RingsPainter old) => old.t != t;
}
