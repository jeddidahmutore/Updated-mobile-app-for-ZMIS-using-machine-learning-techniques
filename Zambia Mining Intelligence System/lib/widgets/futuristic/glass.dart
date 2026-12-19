import 'dart:ui';

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// Frosted glass panel with a thin neon edge.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.glow,
    this.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? glow;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final edge = glow ?? AppColors.accent;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [BoxShadow(color: edge.withAlpha(AppColors.isDark ? 40 : 34), blurRadius: 24, spreadRadius: -6)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.isDark
                    ? [(tint ?? const Color(0xFF16224A)).withAlpha(170), const Color(0xFF0A1028).withAlpha(150)]
                    : [Colors.white.withAlpha(225), (tint ?? const Color(0xFFEAF1FF)).withAlpha(190)],
              ),
              border: Border.all(color: edge.withAlpha(70), width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Text painted with the neon gradient.
class NeonText extends StatelessWidget {
  const NeonText(this.text, {super.key, this.style, this.colors = AppColors.primaryGradient, this.textAlign});

  final String text;
  final TextStyle? style;
  final List<Color> colors;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (r) => LinearGradient(colors: colors).createShader(r),
      child: Text(text, style: style, textAlign: textAlign),
    );
  }
}

/// Icon inside a glowing ring.
class GlowIcon extends StatelessWidget {
  const GlowIcon(this.icon, {super.key, Color? color, this.size = 22, this.box = 44}) : _color = color;

  final IconData icon;
  final Color? _color;
  Color get color => _color ?? AppColors.accent;
  final double size;
  final double box;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: box,
      height: box,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color.withAlpha(70), color.withAlpha(10)]),
        border: Border.all(color: color.withAlpha(140), width: 1),
        boxShadow: [BoxShadow(color: color.withAlpha(90), blurRadius: 18, spreadRadius: -2)],
      ),
      child: Icon(icon, color: color, size: size),
    );
  }
}

/// Small uppercase label used above sections, e.g. "SYSTEM STATUS".
class HudLabel extends StatelessWidget {
  const HudLabel(this.text, {super.key, Color? color}) : _color = color;

  final String text;
  final Color? _color;
  Color get color => _color ?? AppColors.accent;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 8)])),
      const SizedBox(width: 8),
      Text(text.toUpperCase(),
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2.2)),
    ]);
  }
}
