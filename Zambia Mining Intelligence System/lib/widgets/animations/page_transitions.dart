import 'package:flutter/material.dart';

/// Custom Page Transitions
/// Collection of animated page route builders

/// Fade Page Route
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FadePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}

/// Slide Up Page Route
class SlideUpPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SlideUpPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(0.0, 1.0);
            const end = Offset.zero;
            const curve = Curves.easeOutCubic;

            var tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}

/// Scale Page Route
class ScalePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  ScalePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const curve = Curves.easeOutBack;

            var scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: curve),
            );

            var fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
            );

            return FadeTransition(
              opacity: fadeAnimation,
              child: ScaleTransition(
                scale: scaleAnimation,
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 500),
        );
}

/// Rotation Page Route
class RotationPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  RotationPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            var rotateAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
            );

            var fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
            );

            return FadeTransition(
              opacity: fadeAnimation,
              child: RotationTransition(
                turns: rotateAnimation,
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 600),
        );
}

/// Size Page Route (Expand from center)
class SizePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SizePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return Align(
              child: SizeTransition(
                sizeFactor: animation,
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
}

/// Hero Card Widget
/// Makes a card with hero animation support
class HeroCard extends StatelessWidget {
  final String heroTag;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final Color? color;
  final double elevation;

  const HeroCard({
    super.key,
    required this.heroTag,
    required this.child,
    this.onTap,
    this.padding,
    this.color,
    this.elevation = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      child: Material(
        elevation: elevation,
        borderRadius: BorderRadius.circular(12),
        color: color ?? Colors.white,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Hero Avatar Widget
/// Avatar with hero animation
class HeroAvatar extends StatelessWidget {
  final String heroTag;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final double radius;
  final VoidCallback? onTap;

  const HeroAvatar({
    super.key,
    required this.heroTag,
    required this.icon,
    this.backgroundColor = Colors.blue,
    this.iconColor = Colors.white,
    this.radius = 30,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      child: GestureDetector(
        onTap: onTap,
        child: CircleAvatar(
          radius: radius,
          backgroundColor: backgroundColor,
          child: Icon(
            icon,
            color: iconColor,
            size: radius,
          ),
        ),
      ),
    );
  }
}

/// Animated Route Navigator
/// Helper class for common navigation patterns
class AnimatedNavigator {
  /// Push with fade transition
  static Future<T?> pushFade<T>(BuildContext context, Widget page) {
    return Navigator.of(context).push(FadePageRoute<T>(page: page));
  }

  /// Push with slide up transition
  static Future<T?> pushSlideUp<T>(BuildContext context, Widget page) {
    return Navigator.of(context).push(SlideUpPageRoute<T>(page: page));
  }

  /// Push with scale transition
  static Future<T?> pushScale<T>(BuildContext context, Widget page) {
    return Navigator.of(context).push(ScalePageRoute<T>(page: page));
  }

  /// Push replacement with fade
  static Future<T?> pushReplacementFade<T, TO>(
      BuildContext context, Widget page) {
    return Navigator.of(context)
        .pushReplacement(FadePageRoute<T>(page: page));
  }

  /// Pop with custom animation duration
  static void popWithAnimation(BuildContext context) {
    Navigator.of(context).pop();
  }
}

/// Animated Fab Button
/// Floating action button with scale animation on press
class AnimatedFab extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget child;
  final Color? backgroundColor;
  final String? tooltip;

  const AnimatedFab({
    super.key,
    required this.onPressed,
    required this.child,
    this.backgroundColor,
    this.tooltip,
  });

  @override
  State<AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<AnimatedFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: FloatingActionButton(
          onPressed: null,
          backgroundColor: widget.backgroundColor,
          tooltip: widget.tooltip,
          child: widget.child,
        ),
      ),
    );
  }
}
