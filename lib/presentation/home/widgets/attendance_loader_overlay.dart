import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home_viewmodel.dart';

class AttendanceLoaderOverlay extends StatefulWidget {
  final HomeViewModel viewModel;

  const AttendanceLoaderOverlay({
    super.key,
    required this.viewModel,
  });

  @override
  State<AttendanceLoaderOverlay> createState() => _AttendanceLoaderOverlayState();
}

class _AttendanceLoaderOverlayState extends State<AttendanceLoaderOverlay>
    with TickerProviderStateMixin {
  late AnimationController _bobController;
  late Animation<double> _bobAnimation;

  late AnimationController _rippleController;

  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  late AnimationController _checkDrawController;
  late Animation<double> _checkDrawAnimation;

  @override
  void initState() {
    super.initState();

    // Bobbing animation for GPS pin
    _bobController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _bobAnimation = Tween<double>(begin: 0.0, end: -14.0).animate(
      CurvedAnimation(parent: _bobController, curve: Curves.easeInOut),
    );

    // Ripple animation for 2D rings
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    // Progress bar sliding animation
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _progressAnimation = Tween<double>(begin: -1.0, end: 2.5).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    // Checkmark/Cross drawing animation for result phase
    _checkDrawController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();

    _checkDrawAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _checkDrawController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _bobController.dispose();
    _rippleController.dispose();
    _progressController.dispose();
    _checkDrawController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = widget.viewModel.loaderState.value;

      if (state == AttendanceLoaderState.hidden) {
        return const IgnorePointer(ignoring: true, child: SizedBox.shrink());
      }

      if (state == AttendanceLoaderState.success ||
          state == AttendanceLoaderState.failure) {
        _checkDrawController.reset();
        _checkDrawController.forward();
      }

      final stepText = widget.viewModel.loaderStepText.value;
      final errorMsg = widget.viewModel.loaderErrorMessage.value;

      return Positioned.fill(
        child: Material(
          color: Colors.transparent,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              color: const Color(0x99111432),
              alignment: Alignment.center,
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (state == AttendanceLoaderState.loading) ...[
                      // GPS Pin & Ripple Rings Illustration
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_bobController, _rippleController]),
                          builder: (context, child) {
                            return CustomPaint(
                              painter: _GpsPinPainter(
                                bobOffset: _bobAnimation.value,
                                rippleProgress: _rippleController.value,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        widget.viewModel.loaderTitleText.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        stepText,
                        style: const TextStyle(
                          color: Color(0xD9FFFFFF),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Sliding Progress Bar
                      SizedBox(
                        width: 220,
                        height: 4,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Stack(
                            children: [
                              Container(color: const Color(0x33FFFFFF)),
                              AnimatedBuilder(
                                animation: _progressController,
                                builder: (context, child) {
                                  return FractionalTranslation(
                                    translation: Offset(_progressAnimation.value, 0),
                                    child: Container(
                                      width: 88,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF8F95F0),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Please do not close the application.',
                        style: TextStyle(
                          color: Color(0xB3FFFFFF),
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ] else if (state == AttendanceLoaderState.success) ...[
                      // Animated Success Circle & Checkmark
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: AnimatedBuilder(
                          animation: _checkDrawController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: _ResultCheckmarkPainter(
                                drawProgress: _checkDrawAnimation.value,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        widget.viewModel.loaderSuccessTitleText.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.viewModel.loaderSuccessMessageText.value,
                        style: const TextStyle(
                          color: Color(0xD9FFFFFF),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ] else if (state == AttendanceLoaderState.failure) ...[
                      // Animated Failure Circle & Cross
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: AnimatedBuilder(
                          animation: _checkDrawController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: _ResultCrossPainter(
                                drawProgress: _checkDrawAnimation.value,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Attendance Not Marked',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        errorMsg.isNotEmpty
                            ? errorMsg
                            : 'Attendance was not confirmed. Check your status before trying again.',
                        style: const TextStyle(
                          color: Color(0xD9FFFFFF),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _GpsPinPainter extends CustomPainter {
  final double bobOffset;
  final double rippleProgress;

  _GpsPinPainter({
    required this.bobOffset,
    required this.rippleProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final groundY = 180.0;

    // Draw 3 staggered ripple rings at the base (ellipse cx: 110, cy: 180, rx: 90, ry: 30)
    for (int i = 0; i < 3; i++) {
      final p = (rippleProgress + (i * 0.33)) % 1.0;
      final scale = 0.15 + (p * 1.05);
      final opacity = (1.0 - p).clamp(0.0, 1.0);

      final ringPaint = Paint()
        ..color = const Color(0xFF8F95F0).withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      final rect = Rect.fromCenter(
        center: Offset(centerX, groundY),
        width: 180.0 * scale,
        height: 60.0 * scale,
      );
      canvas.drawOval(rect, ringPaint);
    }

    // Draw Bouncing GPS Pin
    canvas.save();
    canvas.translate(0, bobOffset);

    final scaleX = size.width / 220.0;
    final scaleY = size.height / 220.0;
    canvas.scale(scaleX, scaleY);

    final pinPaint = Paint()
      ..color = const Color(0xFF8F95F0)
      ..style = PaintingStyle.fill;

    // Path matching HTML: M110 178C90 140 62 112 62 80a48 48 0 0 1 96 0c0 32-28 60-48 98zM110 60a20 20 0 1 0 0 40 20 20 0 0 0 0-40z
    final path = Path()
      ..moveTo(110, 178)
      ..cubicTo(90, 140, 62, 112, 62, 80)
      ..arcToPoint(
        const Offset(158, 80),
        radius: const Radius.circular(48),
        clockwise: true,
      )
      ..cubicTo(158, 112, 130, 140, 110, 178)
      ..close()
      ..moveTo(110, 60)
      ..addOval(
        Rect.fromCircle(center: const Offset(110, 80), radius: 20),
      );

    path.fillType = PathFillType.evenOdd;
    canvas.drawPath(path, pinPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GpsPinPainter oldDelegate) {
    return oldDelegate.bobOffset != bobOffset ||
        oldDelegate.rippleProgress != rippleProgress;
  }
}

class _ResultCheckmarkPainter extends CustomPainter {
  final double drawProgress;

  _ResultCheckmarkPainter({required this.drawProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final circlePaint = Paint()
      ..color = const Color(0xFF1F9D60)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 64, circlePaint);

    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Checkmark path: M80 112l20 20 40-42
    final fullPath = Path()
      ..moveTo(80, 112)
      ..lineTo(100, 132)
      ..lineTo(140, 90);

    final metrics = fullPath.computeMetrics().first;
    final extractPath = metrics.extractPath(0.0, metrics.length * drawProgress);

    canvas.drawPath(extractPath, checkPaint);
  }

  @override
  bool shouldRepaint(covariant _ResultCheckmarkPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress;
  }
}

class _ResultCrossPainter extends CustomPainter {
  final double drawProgress;

  _ResultCrossPainter({required this.drawProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final circlePaint = Paint()
      ..color = const Color(0xFFD93D42)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, 64, circlePaint);

    final crossPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0
      ..strokeCap = StrokeCap.round;

    // Cross path: M88 88l44 44M132 88l-44 44
    final fullPath = Path()
      ..moveTo(88, 88)
      ..lineTo(132, 132)
      ..moveTo(132, 88)
      ..lineTo(88, 132);

    for (final metric in fullPath.computeMetrics()) {
      final extractPath = metric.extractPath(0.0, metric.length * drawProgress);
      canvas.drawPath(extractPath, crossPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ResultCrossPainter oldDelegate) {
    return oldDelegate.drawProgress != drawProgress;
  }
}
