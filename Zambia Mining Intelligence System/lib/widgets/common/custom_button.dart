import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';

/// Custom Button Widget
/// Neon gradient button with a soft glow (2050 style). Outlined buttons are glass with a neon edge.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final Color? color;
  final Color? textColor;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.color,
    this.textColor,
    this.icon,
    this.width,
    this.height = 52.0,
    this.borderRadius = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    final base = color ?? AppColors.primary;
    final gradient = color == null
        ? AppColors.primaryGradient
        : [Color.lerp(base, Colors.white, 0.18)!, base, Color.lerp(base, AppColors.accentViolet, 0.35)!];
    final enabled = onPressed != null && !isLoading;
    final fg = textColor ?? (isOutlined ? (color ?? AppColors.accent) : Colors.white);

    return SizedBox(
      width: width,
      height: height,
      child: Opacity(
        opacity: enabled || isLoading ? 1 : 0.5,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: isOutlined ? null : LinearGradient(colors: gradient),
            color: isOutlined ? fg.withAlpha(18) : null,
            border: Border.all(color: isOutlined ? fg.withAlpha(150) : Colors.white.withAlpha(50), width: isOutlined ? 1.4 : 1),
            boxShadow: isOutlined ? null : [BoxShadow(color: gradient.first.withAlpha(110), blurRadius: 22, spreadRadius: -4, offset: const Offset(0, 6))],
          ),
          child: Semantics(
            button: true,
            enabled: enabled,
            child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(borderRadius),
              onTap: enabled ? onPressed : null,
              child: Center(child: _buildButtonContent(fg)),
            ),
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildButtonContent(Color textColor) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(textColor)),
      );
    }
    final label = Text(
      text,
      style: GoogleFonts.spaceGrotesk(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: textColor),
    );
    if (icon == null) return label;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [Icon(icon, size: 20, color: textColor), const SizedBox(width: 10), label],
    );
  }
}
