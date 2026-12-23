import 'package:flutter/material.dart';

/// Reusable Hero animation wrapper providing transparent flight shuttle building
/// to prevent text underline jumps, layout shifts, or background clipping during transit flight
class AppHero extends StatelessWidget {
  final String tag;
  final Widget child;

  const AppHero({
    super.key,
    required this.tag,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (tag.isEmpty) return child;

    return Hero(
      tag: tag,
      flightShuttleBuilder: (
        flightContext,
        animation,
        flightDirection,
        fromHeroContext,
        toHeroContext,
      ) {
        return Material(
          color: Colors.transparent,
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: toHeroContext.widget,
          ),
        );
      },
      child: child,
    );
  }
}
