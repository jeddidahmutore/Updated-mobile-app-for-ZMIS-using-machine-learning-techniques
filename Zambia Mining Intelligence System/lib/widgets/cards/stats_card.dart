import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../futuristic/glass.dart';

/// Stats Card Widget
/// Neon glass tile: glowing icon, uppercase label, large Orbitron value, optional trend.
class StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? color;
  final String? subtitle;
  final String? trend;
  final bool isTrendPositive;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.color,
    this.subtitle,
    this.trend,
    this.isTrendPositive = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accent;
    final trendColor = isTrendPositive ? AppColors.success : AppColors.error;

    return GlassPanel(
      glow: c,
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Stack(children: [
        // corner accent
        Positioned(
          right: -4,
          top: -4,
          child: Icon(icon, size: 64, color: c.withAlpha(22)),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              GlowIcon(icon, color: c, box: 36, size: 18),
              const Spacer(),
              if (trend != null)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: trendColor.withAlpha(30),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: trendColor.withAlpha(100)),
                    ),
                    child: Text(
                      '${isTrendPositive ? '▲' : '▼'} $trend',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: trendColor),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            Text(
              title.toUpperCase(),
              style: GoogleFonts.spaceGrotesk(fontSize: 10.5, color: AppColors.textSecondary, fontWeight: FontWeight.w700, letterSpacing: 1.4),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: GoogleFonts.orbitron(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textStrong,
                  shadows: [Shadow(color: c.withAlpha(AppColors.isDark ? 255 : 90), blurRadius: 14)],
                ),
                maxLines: 1,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(fontSize: 10.5, color: c.withAlpha(220)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            // progress style underline
            Container(
              height: 3,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: LinearGradient(colors: [c, c.withAlpha(0)]),
              ),
            ),
          ],
        ),
      ]),
    );
  }
}
