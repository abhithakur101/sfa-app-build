import 'package:flutter/material.dart';
import '../utils/app_haptics.dart';

/// Animated bounce icon wrapper for like, favorite, bookmark, or active toggle state changes
class AppBounceIcon extends StatefulWidget {
  final Widget child;
  final bool isSelected;
  final VoidCallback? onTap;
  final HapticType hapticType;

  const AppBounceIcon({
    super.key,
    required this.child,
    required this.isSelected,
    this.onTap,
    this.hapticType = HapticType.selection,
  });

  @override
  State<AppBounceIcon> createState() => _AppBounceIconState();
}

class _AppBounceIconState extends State<AppBounceIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.28), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.28, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(AppBounceIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSelected != widget.isSelected) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onTap == null) return;
    AppHaptics.play(widget.hapticType);
    _controller.forward(from: 0.0);
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
