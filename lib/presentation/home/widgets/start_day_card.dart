import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/route_names.dart';
import '../home_viewmodel.dart';

class StartDayCard extends StatefulWidget {
  final HomeViewModel viewModel;

  const StartDayCard({
    super.key,
    required this.viewModel,
  });

  @override
  State<StartDayCard> createState() => _StartDayCardState();
}

class _StartDayCardState extends State<StartDayCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnim;
  late Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _scaleAnim = Tween<double>(begin: 1.0, end: 1.35).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );

    _opacityAnim = Tween<double>(begin: 0.7, end: 0.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final status = widget.viewModel.attendanceStatus.value.toUpperCase().trim();

      final isCheckedOut = (status == 'CHECKED_OUT' ||
          status == 'COMPLETED' ||
          status == 'CLOSED');

      final isCheckedIn = !isCheckedOut &&
          (status == 'CHECKED_IN' ||
              status == 'MARKED' ||
              status == 'PRESENT' ||
              status == 'OPEN' ||
              status == 'ACTIVE' ||
              status == 'IN_PROGRESS' ||
              widget.viewModel.isDayStarted.value);

      final isStalePreviousDay = widget.viewModel.staleOpenFromPreviousDay.value;

      final isLoading = widget.viewModel.isAttendanceLoading.value;

      String chipText;
      Color chipBg;
      Color chipFg;
      String titleText;
      String subText;
      String hintText;
      LinearGradient btnGradient;
      Color ringColor;
      Color hintColor;
      VoidCallback? onTapAction;

      if (isLoading) {
        onTapAction = null;
      }

      if (isStalePreviousDay) {
        chipText = 'PREVIOUS DAY';
        chipBg = const Color(0xFFFEF3F2);
        chipFg = const Color(0xFFD92D20);
        titleText = 'Check Out Needed';
        subText = 'Please check out from previous day';
        hintText = 'Check Out';
        btnGradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD92D20), Color(0xFFB42318)],
        );
        ringColor = const Color(0xFFFECDCA);
        hintColor = const Color(0xFFD92D20);
        if (!isLoading) {
          onTapAction = () => Get.toNamed(
                RoutesName.attendance_camera_view,
                arguments: {'isCheckIn': false},
              );
        }
      } else if (isCheckedOut) {
        chipText = 'COMPLETED';
        chipBg = const Color(0xFFECECF4);
        chipFg = const Color(0xFF50515C);
        titleText = 'Day Completed';
        subText = 'All tasks finished for today';
        hintText = 'Completed';
        btnGradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B6C78), Color(0xFF9CA3AF)],
        );
        ringColor = const Color(0xFFE5E7EB);
        hintColor = const Color(0xFF6B6C78);
        onTapAction = null;
      } else if (isCheckedIn) {
        chipText = 'ON DUTY';
        chipBg = const Color(0xFFE2F5E9);
        chipFg = const Color(0xFF146C3C);
        titleText = 'Day Started';
        subText = 'Working hours are running';
        hintText = 'End Your Day';
        // RED gradient for Attendance Marked state as requested
        btnGradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD92D20), Color(0xFFB42318)],
        );
        ringColor = const Color(0xFFFECDCA);
        hintColor = const Color(0xFFD92D20);
        if (!isLoading) {
          onTapAction = () => Get.toNamed(
                RoutesName.attendance_camera_view,
                arguments: {'isCheckIn': false},
              );
        }
      } else {
        chipText = 'NOT STARTED';
        chipBg = const Color(0xFFECECF4);
        chipFg = const Color(0xFF50515C);
        titleText = 'Ready to go?';
        subText = 'Start working hours';
        hintText = 'Tap to start';
        btnGradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3B3F94), Color(0xFF7478D0)],
        );
        ringColor = const Color(0xFFA9ACEA);
        hintColor = const Color(0xFF454A9E);
        if (!isLoading) {
          onTapAction = () => Get.toNamed(
                RoutesName.attendance_camera_view,
                arguments: {'isCheckIn': true},
              );
        }
      }

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment(-0.8, -0.6),
            end: Alignment(0.8, 0.6),
            stops: [0.4, 1.0],
            colors: [Color(0xFFFFFFFF), Color(0xFFEEF0FF)],
          ),
          border: Border.all(color: const Color(0xFFE6E7F5)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F3C4096),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left Content Column
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: chipBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      chipText,
                      style: TextStyle(
                        color: chipFg,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    titleText,
                    style: const TextStyle(
                      color: Color(0xFF2B2E6F),
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subText,
                    style: const TextStyle(
                      color: Color(0xFF62636E),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // Right Button & Pulse Ring
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Pulse Ring
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _scaleAnim.value,
                            child: Opacity(
                              opacity: _opacityAnim.value,
                              child: Container(
                                width: 68,
                                height: 68,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ringColor,
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // Button
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onTapAction,
                          borderRadius: BorderRadius.circular(34),
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: btnGradient,
                              border: Border.all(
                                color: Colors.white,
                                width: 3.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x403C4096),
                                  blurRadius: 12,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Center(
                              child: CustomPaint(
                                size: const Size(34, 34),
                                painter: _FingerprintIconPainter(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hintText,
                  style: TextStyle(
                    color: hintColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _FingerprintIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    canvas.scale(scaleX, scaleY);

    // Fingerprint paths based on SVG: M12 10a2 2 0 0 0-2 2c0 1-.1 2.5-.3 4
    final p1 = Path()
      ..moveTo(12, 10)
      ..arcToPoint(const Offset(10, 12), radius: const Radius.circular(2))
      ..cubicTo(10, 13, 9.9, 14.5, 9.7, 16);

    // M14 13.1c0 2.4 0 6.4-1 8.9
    final p2 = Path()
      ..moveTo(14, 13.1)
      ..cubicTo(14, 15.5, 14, 19.5, 13, 22);

    // M17.3 21c.1-.6.4-2.3.5-3
    final p3 = Path()
      ..moveTo(17.3, 21)
      ..cubicTo(17.4, 20.4, 17.7, 18.7, 17.8, 18);

    // M2 12a10 10 0 0 1 18-6
    final p4 = Path()
      ..moveTo(2, 12)
      ..arcToPoint(const Offset(20, 6), radius: const Radius.circular(10));

    // M2 16h.01
    final p5 = Path()
      ..moveTo(2, 16)
      ..lineTo(2.01, 16);

    // M21.8 16c.2-2 .1-5.4 0-6
    final p6 = Path()
      ..moveTo(21.8, 16)
      ..cubicTo(22, 14, 21.9, 10.6, 21.8, 10);

    // M5 19.5C5.5 18 6 15 6 12a6 6 0 0 1 .3-2
    final p7 = Path()
      ..moveTo(5, 19.5)
      ..cubicTo(5.5, 18, 6, 15, 6, 12)
      ..arcToPoint(const Offset(6.3, 10), radius: const Radius.circular(6));

    // M8.6 22c.2-.7.5-1.3.6-2
    final p8 = Path()
      ..moveTo(8.6, 22)
      ..cubicTo(8.8, 21.3, 9.1, 20.7, 9.2, 20);

    // M9 6.8a6 6 0 0 1 9 5.2v2
    final p9 = Path()
      ..moveTo(9, 6.8)
      ..arcToPoint(const Offset(18, 12), radius: const Radius.circular(6))
      ..lineTo(18, 14);

    canvas.drawPath(p1, paint);
    canvas.drawPath(p2, paint);
    canvas.drawPath(p3, paint);
    canvas.drawPath(p4, paint);
    canvas.drawPath(p5, paint);
    canvas.drawPath(p6, paint);
    canvas.drawPath(p7, paint);
    canvas.drawPath(p8, paint);
    canvas.drawPath(p9, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
