import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// Custom Refresh Indicator
/// Mining-themed pull-to-refresh animation
class MiningRefreshIndicator extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color color;
  final Color? _backgroundColor;
  Color get backgroundColor => _backgroundColor ?? AppColors.surface;

  const MiningRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.color = AppColors.primary,
    Color? backgroundColor,
  }) : _backgroundColor = backgroundColor;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: color,
      backgroundColor: backgroundColor,
      strokeWidth: 3,
      displacement: 60,
      child: child,
    );
  }
}

/// Animated Refresh Header
/// Custom header that shows during pull-to-refresh
class AnimatedRefreshHeader extends StatefulWidget {
  final double pullDistance;
  final bool isRefreshing;
  final String? pullingText;
  final String? refreshingText;
  final String? completeText;

  const AnimatedRefreshHeader({
    super.key,
    required this.pullDistance,
    required this.isRefreshing,
    this.pullingText = 'Pull down to refresh',
    this.refreshingText = 'Refreshing data...',
    this.completeText = 'Refresh complete!',
  });

  @override
  State<AnimatedRefreshHeader> createState() => _AnimatedRefreshHeaderState();
}

class _AnimatedRefreshHeaderState extends State<AnimatedRefreshHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);
  }

  @override
  void didUpdateWidget(AnimatedRefreshHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRefreshing && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isRefreshing && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = (widget.pullDistance / 100).clamp(0.0, 1.0);

    return Container(
      height: 80,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.isRefreshing)
            RotationTransition(
              turns: _rotationAnimation,
              child: const Icon(
                Icons.diamond,
                color: AppColors.primary,
                size: 30,
              ),
            )
          else
            Transform.rotate(
              angle: progress * 3.14159,
              child: Icon(
                Icons.arrow_downward,
                color: AppColors.primary.withAlpha((255 * progress).toInt()),
                size: 30,
              ),
            ),
          const SizedBox(width: 16),
          Text(
            widget.isRefreshing
                ? widget.refreshingText!
                : progress >= 1.0
                    ? 'Release to refresh'
                    : widget.pullingText!,
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sliver Refresh Indicator
/// For use with CustomScrollView
class SliverRefreshControl extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const SliverRefreshControl({
    super.key,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        height: 0,
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Pull Down Refresh Wrapper
/// Wraps any scrollable widget with pull-to-refresh
class PullDownRefresh extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final bool showIndicatorOnTop;

  const PullDownRefresh({
    super.key,
    required this.child,
    required this.onRefresh,
    this.showIndicatorOnTop = true,
  });

  @override
  State<PullDownRefresh> createState() => _PullDownRefreshState();
}

class _PullDownRefreshState extends State<PullDownRefresh> {
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;

    setState(() => _isRefreshing = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          displacement: 60,
          child: widget.child,
        ),
        if (widget.showIndicatorOnTop && _isRefreshing)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              backgroundColor: AppColors.primary.withAlpha(51),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
      ],
    );
  }
}

/// Animated List Refresh
/// List view with animated refresh and item insertion
class AnimatedRefreshListView<T> extends StatefulWidget {
  final List<T> items;
  final Widget Function(BuildContext, T, int) itemBuilder;
  final Future<void> Function() onRefresh;
  final EdgeInsets? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const AnimatedRefreshListView({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onRefresh,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  State<AnimatedRefreshListView<T>> createState() =>
      _AnimatedRefreshListViewState<T>();
}

class _AnimatedRefreshListViewState<T>
    extends State<AnimatedRefreshListView<T>> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List<T> _internalList = [];

  @override
  void initState() {
    super.initState();
    _internalList = List.from(widget.items);
  }

  @override
  void didUpdateWidget(AnimatedRefreshListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.length != _internalList.length) {
      _updateList();
    }
  }

  void _updateList() {
    // Add new items with animation
    final newItems = widget.items.length - _internalList.length;
    if (newItems > 0) {
      for (int i = 0; i < newItems; i++) {
        final index = _internalList.length;
        _internalList.add(widget.items[index]);
        _listKey.currentState?.insertItem(
          index,
          duration: Duration(milliseconds: 300 + (i * 100)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MiningRefreshIndicator(
      onRefresh: widget.onRefresh,
      child: AnimatedList(
        key: _listKey,
        initialItemCount: _internalList.length,
        padding: widget.padding,
        shrinkWrap: widget.shrinkWrap,
        physics: widget.physics ?? const AlwaysScrollableScrollPhysics(),
        itemBuilder: (context, index, animation) {
          return SlideTransition(
            position: animation.drive(
              Tween(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: FadeTransition(
              opacity: animation,
              child: widget.itemBuilder(context, _internalList[index], index),
            ),
          );
        },
      ),
    );
  }
}

/// Success Checkmark Animation
/// Shows after successful refresh
class SuccessCheckmark extends StatefulWidget {
  final double size;
  final Color color;
  final VoidCallback? onComplete;

  const SuccessCheckmark({
    super.key,
    this.size = 60,
    this.color = Colors.green,
    this.onComplete,
  });

  @override
  State<SuccessCheckmark> createState() => _SuccessCheckmarkState();
}

class _SuccessCheckmarkState extends State<SuccessCheckmark>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _checkAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _checkAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 1, curve: Curves.easeOut),
      ),
    );

    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color.withAlpha(51),
            ),
            child: Center(
              child: CustomPaint(
                size: Size(widget.size * 0.5, widget.size * 0.5),
                painter: _CheckmarkPainter(
                  progress: _checkAnimation.value,
                  color: widget.color,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CheckmarkPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();

    // First line of checkmark
    if (progress > 0) {
      final firstLineProgress = (progress * 2).clamp(0.0, 1.0);
      path.moveTo(size.width * 0.15, size.height * 0.5);
      path.lineTo(
        size.width * 0.15 + (size.width * 0.25 * firstLineProgress),
        size.height * 0.5 + (size.height * 0.25 * firstLineProgress),
      );
    }

    // Second line of checkmark
    if (progress > 0.5) {
      final secondLineProgress = ((progress - 0.5) * 2).clamp(0.0, 1.0);
      path.lineTo(
        size.width * 0.4 + (size.width * 0.45 * secondLineProgress),
        size.height * 0.75 - (size.height * 0.55 * secondLineProgress),
      );
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
