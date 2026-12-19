import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../constants/app_colors.dart';
import 'glass.dart';

/// Holographic welcome panel at the top of every role dashboard.
class CommandHeader extends StatelessWidget {
  const CommandHeader({super.key, required this.name, required this.role, required this.color, required this.icon});

  final String name;
  final String role;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final now = DateFormat('EEE d MMM yyyy  HH:mm').format(DateTime.now()).toUpperCase();
    return GlassPanel(
      glow: color,
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          HudLabel('Command center', color: color),
          const Spacer(),
          Text(now, style: GoogleFonts.spaceMono(color: AppColors.textSecondary, fontSize: 10, letterSpacing: 1)),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          GlowIcon(icon, color: color, box: 54, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Welcome back,', style: GoogleFonts.spaceGrotesk(color: AppColors.textSecondary, fontSize: 13)),
              NeonText(name,
                  colors: [Colors.white, color],
                  style: GoogleFonts.orbitron(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _Chip(role, color),
          const _Chip('Systems online', AppColors.success, pulse: true),
          const _Chip('AI engines: 2 active', AppColors.accent),
        ]),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.color, {this.pulse = false});
  final String text;
  final Color color;
  final bool pulse;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withAlpha(28),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color.withAlpha(110)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (pulse) ...[
            Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 6)])),
            const SizedBox(width: 6),
          ],
          Text(text, style: GoogleFonts.spaceGrotesk(color: color, fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
        ]),
      );
}
