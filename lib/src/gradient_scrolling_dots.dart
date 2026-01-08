import 'package:flutter/material.dart';
import 'effects/scrolling_dots_effect.dart';

/// A smooth scrolling dots indicator with gradient support
/// Similar to Netflix/Prime Video style
class GradientScrollingDots extends StatefulWidget {
  /// Total number of pages/dots
  final int count;

  /// Current active page index
  final int activeIndex;

  /// Effect configuration
  final ScrollingDotsEffect effect;

  /// Optional page controller for smooth scroll-based animation
  final PageController? controller;

  const GradientScrollingDots({
    super.key,
    required this.count,
    required this.activeIndex,
    this.effect = const ScrollingDotsEffect(),
    this.controller,
  });

  @override
  State<GradientScrollingDots> createState() => _GradientScrollingDotsState();
}

class _GradientScrollingDotsState extends State<GradientScrollingDots> {
  double _offset = 0;

  @override
  void initState() {
    super.initState();
    _offset = widget.activeIndex.toDouble();
    widget.controller?.addListener(_onPageScroll);
  }

  @override
  void didUpdateWidget(GradientScrollingDots oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onPageScroll);
      widget.controller?.addListener(_onPageScroll);
    }

    // If no controller, use activeIndex directly with animation
    if (widget.controller == null && oldWidget.activeIndex != widget.activeIndex) {
      _animateToIndex(widget.activeIndex);
    }
  }

  void _onPageScroll() {
    if (widget.controller?.page != null) {
      setState(() {
        _offset = widget.controller!.page!;
      });
    }
  }

  void _animateToIndex(int index) {
    // Simple animation when activeIndex changes without controller
    final start = _offset;
    final end = index.toDouble();
    final duration = const Duration(milliseconds: 300);

    final controller = AnimationController(
      vsync: Navigator.of(context),
      duration: duration,
    );

    final animation = Tween<double>(begin: start, end: end).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
    );

    animation.addListener(() {
      if (mounted) {
        setState(() {
          _offset = animation.value;
        });
      }
    });

    controller.forward().then((_) => controller.dispose());
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onPageScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // If no controller, sync offset with activeIndex
    if (widget.controller == null) {
      _offset = widget.activeIndex.toDouble();
    }

    final effect = widget.effect;
    final visibleDots = widget.count > effect.maxVisibleDots
        ? effect.maxVisibleDots
        : widget.count;

    final width = visibleDots * effect.dotWidth +
        (visibleDots - 1) * effect.spacing +
        effect.dotWidth * (effect.activeDotScale - 1);

    return CustomPaint(
      size: Size(width, effect.dotHeight * effect.activeDotScale),
      painter: ScrollingDotsPainter(
        effect: effect,
        count: widget.count,
        offset: _offset,
      ),
    );
  }
}

/// Animated version that smoothly transitions between indices
class AnimatedGradientScrollingDots extends StatelessWidget {
  /// Total number of pages/dots
  final int count;

  /// Current active page index
  final int activeIndex;

  /// Effect configuration
  final ScrollingDotsEffect effect;

  /// Animation duration
  final Duration duration;

  /// Animation curve
  final Curve curve;

  const AnimatedGradientScrollingDots({
    super.key,
    required this.count,
    required this.activeIndex,
    this.effect = const ScrollingDotsEffect(),
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeOutCubic,
  });

  @override
  Widget build(BuildContext context) {
    final visibleDots = count > effect.maxVisibleDots
        ? effect.maxVisibleDots
        : count;

    final width = visibleDots * effect.dotWidth +
        (visibleDots - 1) * effect.spacing +
        effect.dotWidth * (effect.activeDotScale - 1);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: activeIndex.toDouble(), end: activeIndex.toDouble()),
      duration: duration,
      curve: curve,
      builder: (context, offset, _) {
        return CustomPaint(
          size: Size(width, effect.dotHeight * effect.activeDotScale),
          painter: ScrollingDotsPainter(
            effect: effect,
            count: count,
            offset: offset,
          ),
        );
      },
    );
  }
}
