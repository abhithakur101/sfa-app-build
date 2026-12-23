import 'package:flutter/material.dart';
import '../utils/app_haptics.dart';

/// Reusable micro-interaction scale button wrapper providing scale-down tap feedback and native haptics
class AppScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final HapticType hapticType;
  final double scaleDown;
  final Duration duration;
  final bool enableHaptics;

  const AppScaleButton({
    super.key,
    required this.child,
    this.onTap,
    this.hapticType = HapticType.light,
    this.scaleDown = 0.96,
    this.duration = const Duration(milliseconds: 150),
    this.enableHaptics = true,
  });

  @override
  State<AppScaleButton> createState() => _AppScaleButtonState();
}

class _AppScaleButtonState extends State<AppScaleButton> {
  bool _isPressed = false;

  void _onTapDown(TapDownDetails details) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = true);
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = false);
  }

  void _onTapCancel() {
    if (widget.onTap == null) return;
    setState(() => _isPressed = false);
  }

  void _handleTap() {
    if (widget.onTap == null) return;
    if (widget.enableHaptics) {
      AppHaptics.play(widget.hapticType);
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap != null ? _handleTap : null,
      child: AnimatedScale(
        scale: _isPressed ? widget.scaleDown : 1.0,
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
