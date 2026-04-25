import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnimationHelper {
  /// A stunning, modern entrance that fades, slightly scales up, and removes blur.
  static Widget glassyEntrance(
    Widget child, {
    Duration duration = const Duration(milliseconds: 700),
    Duration delay = Duration.zero,
  }) {
    return child
        .animate(delay: delay)
        .fadeIn(duration: duration, curve: Curves.easeOutQuart)
        .scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1, 1),
          duration: duration,
          curve: Curves.easeOutCubic,
        )
        .blur(
          begin: const Offset(10, 10),
          end: const Offset(0, 0),
          duration: duration,
          curve: Curves.easeOutQuart,
        );
  }

  /// Elegant slide up from the bottom with a fade and slight blur.
  static Widget slideUpFade(
    Widget child, {
    Duration duration = const Duration(milliseconds: 600),
    Duration delay = Duration.zero,
    double beginY = 30.0,
  }) {
    return child
        .animate(delay: delay)
        .fadeIn(duration: duration, curve: Curves.easeOutQuart)
        .slideY(
          begin: beginY / 100,
          end: 0,
          duration: duration,
          curve: Curves.easeOutQuart,
        );
  }

  static Widget staggeredListEntrance(
    Widget child, {
    required int index,
    Duration staggerDelay = const Duration(milliseconds: 80),
    Duration duration = const Duration(milliseconds: 600),
  }) {
    return child
        .animate(delay: staggerDelay * index)
        .fadeIn(duration: duration, curve: Curves.easeOutQuart)
        .slideY(
          begin: 0.2,
          end: 0,
          duration: duration,
          curve: Curves.easeOutBack,
        );
  }

  /// A beautiful continuous breathing effect.
  static Widget breathing(
    Widget child, {
    Duration duration = const Duration(milliseconds: 1500),
  }) {
    return child
        .animate(onComplete: (controller) => controller.repeat(reverse: true))
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.03, 1.03),
          duration: duration,
          curve: Curves.easeInOutSine,
        );
  }

  /// A luxurious sweep of light across the widget.
  static Widget shimmerHighlight(
    Widget child, {
    Duration duration = const Duration(milliseconds: 1200),
    Color shimmerColor = Colors.white54,
    Duration delay = const Duration(milliseconds: 500),
  }) {
    return child
        .animate(onComplete: (controller) => controller.repeat(reverse: false))
        .shimmer(
          delay: delay,
          color: shimmerColor,
          duration: duration,
          blendMode: BlendMode.overlay,
        );
  }

  /// Playful, snappy pop-in animation using spring-like physics
  static Widget popIn(
    Widget child, {
    Duration duration = const Duration(milliseconds: 500),
    Duration delay = Duration.zero,
  }) {
    return child
        .animate(delay: delay)
        .scale(
          begin: const Offset(0.5, 0.5),
          end: const Offset(1, 1),
          duration: duration,
          curve: Curves.elasticOut,
        )
        .fadeIn(duration: duration ~/ 2);
  }
}

/// Wraps any widget and gives it a highly satisfying "squish" effect when pressed.
class TouchableBounceCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double shrinkScale;
  final Duration duration;

  const TouchableBounceCard({
    super.key,
    required this.child,
    this.onTap,
    this.shrinkScale = 0.94,
    this.duration = const Duration(milliseconds: 150),
  });

  @override
  State<TouchableBounceCard> createState() => _TouchableBounceCardState();
}

class _TouchableBounceCardState extends State<TouchableBounceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      reverseDuration: const Duration(milliseconds: 200),
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.shrinkScale,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeOutBack,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onTap != null) _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onTap != null) {
      _controller.reverse();
      widget.onTap!();
    }
  }

  void _onTapCancel() {
    if (widget.onTap != null) _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Smoothly lifts up and casts a colored shadow when hovered over.
class HoverLiftCard extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final double liftAmount;
  final BorderRadius borderRadius;

  const HoverLiftCard({
    super.key,
    required this.child,
    this.glowColor = const Color(0xFFFF0097),
    this.liftAmount = -8.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
  });

  @override
  State<HoverLiftCard> createState() => _HoverLiftCardState();
}

class _HoverLiftCardState extends State<HoverLiftCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutQuart,
        transform: Matrix4.translationValues(
          0,
          _isHovered ? widget.liftAmount : 0,
          0,
        ),
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: widget.glowColor.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                    spreadRadius: 2,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: widget.child,
      ),
    );
  }
}
