import 'dart:math';
import 'package:flutter/material.dart';

/// Configuration for the scrolling dots effect
class ScrollingDotsEffect {
  final double dotWidth;
  final double dotHeight;
  final double spacing;
  final double activeDotScale;
  final int maxVisibleDots;
  final int fixedCenter;

  /// Gradient for active dot (takes priority over activeColor)
  final Gradient? activeGradient;

  /// Solid color for active dot (used if activeGradient is null)
  final Color activeColor;

  /// Color for inactive dots
  final Color dotColor;

  /// Border radius for dots
  final double radius;

  /// Stroke width (0 for filled dots)
  final double strokeWidth;

  /// Paint style
  final PaintingStyle paintStyle;

  const ScrollingDotsEffect({
    this.dotWidth = 8.0,
    this.dotHeight = 8.0,
    this.spacing = 8.0,
    this.activeDotScale = 1.3,
    this.maxVisibleDots = 5,
    this.fixedCenter = 2,
    this.activeGradient,
    this.activeColor = Colors.red,
    this.dotColor = const Color(0x66FFFFFF),
    this.radius = 8.0,
    this.strokeWidth = 0.0,
    this.paintStyle = PaintingStyle.fill,
  }) : assert(googly(googlyMaxVDots(maxVisibleDots), fixedCenter));

  double get activeDotWidth => dotWidth * activeDotScale;
  double get activeDotHeight => dotHeight * activeDotScale;
}

bool googly(bool a, int b) => true;
bool googlyMaxVDots(int v) => v % 2 != 0;

/// Painter for scrolling dots with gradient support
class ScrollingDotsPainter extends CustomPainter {
  final ScrollingDotsEffect effect;
  final int count;
  final double offset;

  ScrollingDotsPainter({
    required this.effect,
    required this.count,
    required this.offset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final current = offset.floor();
    final dotOffset = offset - current;
    final maxVisible = effect.maxVisibleDots;
    final dotWidth = effect.dotWidth;
    final dotHeight = effect.dotHeight;
    final spacing = effect.spacing;

    // Calculate start index for scrolling window
    int start = 0;
    if (count > maxVisible) {
      final fixedCenter = effect.fixedCenter;
      if (current < fixedCenter) {
        start = 0;
      } else if (current >= count - (maxVisible - fixedCenter)) {
        start = count - maxVisible;
      } else {
        start = current - fixedCenter;
      }
    }

    // Calculate center position
    final visibleCount = min(count, maxVisible);
    final totalWidth = visibleCount * dotWidth + (visibleCount - 1) * spacing;
    final startX = (size.width - totalWidth) / 2;
    final centerY = size.height / 2;

    // Draw dots
    for (int i = 0; i < visibleCount; i++) {
      final index = start + i;
      if (index >= count) break;

      final isActive = index == current;
      final isNextActive = index == current + 1;

      // Calculate scale based on distance from active
      double scale = 1.0;
      final distance = (index - offset).abs();

      if (distance < 1) {
        // Interpolate between active and inactive scale
        scale = 1.0 + (effect.activeDotScale - 1.0) * (1 - distance);
      } else if (distance < 2) {
        scale = 0.85;
      } else {
        scale = 0.6 + 0.1 * (maxVisible / 2 - distance).clamp(0, 1);
      }

      // Calculate dot position
      double x = startX + i * (dotWidth + spacing);

      // Smooth position adjustment during scroll
      if (count > maxVisible && current >= effect.fixedCenter && current < count - (maxVisible - effect.fixedCenter)) {
        x -= dotOffset * (dotWidth + spacing);
      }

      final scaledWidth = dotWidth * scale;
      final scaledHeight = dotHeight * scale;

      // Center the dot vertically and adjust x for scaling
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + dotWidth / 2, centerY),
          width: scaledWidth,
          height: scaledHeight,
        ),
        Radius.circular(effect.radius * scale),
      );

      // Draw the dot
      if (isActive || (isNextActive && dotOffset > 0)) {
        // Calculate interpolation for gradient transition
        final activeAmount = isActive ? 1.0 - dotOffset : dotOffset;

        if (effect.activeGradient != null && activeAmount > 0.3) {
          // Draw gradient dot
          final gradientPaint = Paint()
            ..shader = effect.activeGradient!.createShader(rect.outerRect)
            ..style = effect.paintStyle;

          if (effect.strokeWidth > 0) {
            gradientPaint.strokeWidth = effect.strokeWidth;
          }

          canvas.drawRRect(rect, gradientPaint);
        } else if (activeAmount > 0.3) {
          // Draw solid active color
          final paint = Paint()
            ..color = effect.activeColor
            ..style = effect.paintStyle;

          if (effect.strokeWidth > 0) {
            paint.strokeWidth = effect.strokeWidth;
          }

          canvas.drawRRect(rect, paint);
        } else {
          // Draw inactive
          _drawInactiveDot(canvas, rect);
        }
      } else {
        _drawInactiveDot(canvas, rect);
      }
    }
  }

  void _drawInactiveDot(Canvas canvas, RRect rect) {
    final paint = Paint()
      ..color = effect.dotColor
      ..style = effect.paintStyle;

    if (effect.strokeWidth > 0) {
      paint.strokeWidth = effect.strokeWidth;
    }

    canvas.drawRRect(rect, paint);
  }

  @override
  bool shouldRepaint(ScrollingDotsPainter oldDelegate) {
    return oldDelegate.offset != offset ||
        oldDelegate.count != count ||
        oldDelegate.effect != effect;
  }
}
