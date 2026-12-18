import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_practice_sr_level/core/colors/app_colors.dart';
import 'otp_verification_viewmodel.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OtpVerificationViewModel viewModel =
        Get.find<OtpVerificationViewModel>();
    final double headerHeight =
        (MediaQuery.of(context).size.height * 0.40).clamp(310.0, 380.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section with App-Wide Blue Gradient Theme
            Container(
              width: double.infinity,
              height: headerHeight,
              decoration: const BoxDecoration(
                gradient: AppColors.premiumGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x33555ABC),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    // Top-Left Circular Back Button
                    Positioned(
                      top: 12,
                      left: 16,
                      child: GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),

                    // Central Hero Illustration (Speech Bubble + Check Shield)
                    Center(
                      child: _buildOtpHeroIllustration(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Form Body Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Verify Your OTP',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E293B),
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Formatted Masked Phone / Subtitle
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF64748B),
                        height: 1.45,
                        fontFamily: 'Roboto',
                      ),
                      children: [
                        const TextSpan(text: 'We sent a 6-digit code to '),
                        TextSpan(
                          text: _formatMaskedPhone(viewModel.maskedIdentifier),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const TextSpan(
                          text: '.\nIt will verify automatically once entered.',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // 6 OTP Input Digit Boxes
                  _buildOtpInputRow(viewModel),

                  const SizedBox(height: 32),

                  // Primary VERIFY Button
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: viewModel.isLoading.value
                            ? null
                            : viewModel.verifyOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor:
                              AppColors.primaryPurple.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: viewModel.isLoading.value
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                'VERIFY',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Resend OTP Row
                  Obx(() {
                    final resendSec = viewModel.resendCountdown.value;
                    final isBusy = viewModel.isLoading.value;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Didn't get the code? ",
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        GestureDetector(
                          onTap: (resendSec > 0 || isBusy)
                              ? null
                              : viewModel.resendOtp,
                          child: Text(
                            resendSec > 0
                                ? 'Resend in ${resendSec}s'
                                : 'Resend OTP',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: (resendSec > 0 || isBusy)
                                  ? const Color(0xFF94A3B8)
                                  : AppColors.primaryPurple,
                            ),
                          ),
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: 36),

                  // Support Note Footer
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(text: 'Trouble signing in? Call support on '),
                        TextSpan(
                          text: '1800-102-4455',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Format masked phone string e.g. "+91 ••••• •0819"
  String _formatMaskedPhone(String raw) {
    if (raw.isEmpty) return '+91 ••••• •0819';
    if (raw.contains('•')) return raw;
    if (raw.length >= 10) {
      final last4 = raw.substring(raw.length - 4);
      return '+91 ••••• •$last4';
    }
    return raw;
  }

  // 6 Digit OTP Fields Builder
  Widget _buildOtpInputRow(OtpVerificationViewModel viewModel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) {
        return SizedBox(
          width: 46,
          height: 56,
          child: KeyboardListener(
            focusNode: FocusNode(),
            onKeyEvent: (KeyEvent event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.backspace &&
                  viewModel.otpControllers[index].text.isEmpty &&
                  index > 0) {
                viewModel.otpFocusNodes[index - 1].requestFocus();
              }
            },
            child: TextField(
              controller: viewModel.otpControllers[index],
              focusNode: viewModel.otpFocusNodes[index],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                fontSize: 22,
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.w800,
              ),
              decoration: InputDecoration(
                contentPadding: EdgeInsets.zero,
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFFCBD5E1),
                    width: 1.2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.primaryPurple,
                    width: 2.0,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value.length > 1) {
                  // Handle Paste for multi-digit input
                  final cleanDigits = value.replaceAll(RegExp(r'\D'), '');
                  for (int i = 0;
                      i < cleanDigits.length && (index + i) < 6;
                      i++) {
                    viewModel.otpControllers[index + i].text = cleanDigits[i];
                  }
                  int nextFocus = index + cleanDigits.length;
                  if (nextFocus >= 6) {
                    viewModel.otpFocusNodes[5].unfocus();
                    viewModel.verifyOtp();
                  } else {
                    viewModel.otpFocusNodes[nextFocus].requestFocus();
                  }
                  return;
                }
                if (value.isNotEmpty) {
                  if (index < 5) {
                    viewModel.otpFocusNodes[index + 1].requestFocus();
                  } else {
                    viewModel.otpFocusNodes[index].unfocus();
                    viewModel.verifyOtp();
                  }
                }
              },
            ),
          ),
        );
      }),
    );
  }

  // Hero Illustration matching reference image (Speech Bubble + Check Shield)
  Widget _buildOtpHeroIllustration() {
    return SizedBox(
      width: 240,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Translucent Concentric Rings
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Container(
            width: 155,
            height: 155,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),

          // White Speech Bubble Card
          Positioned(
            left: 35,
            top: 30,
            child: CustomPaint(
              painter: _SpeechBubblePainter(),
              child: Container(
                width: 150,
                height: 105,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 50,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8B8ED3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 30,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(
                        4,
                        (index) => Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF2FF),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: const Color(0xFF8B8ED3),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: Color(0xFF555ABC),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Overlapping Golden Check Shield on Right
          Positioned(
            right: 28,
            bottom: 24,
            child: CustomPaint(
              size: const Size(64, 76),
              painter: _ShieldPainter(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFCA28), Color(0xFFFFA000)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SizedBox(
                width: 64,
                height: 76,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: Color(0xFF17193F),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painter for Speech Bubble Card
class _SpeechBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Path path = Path();
    const double radius = 18.0;

    path.moveTo(radius, 0);
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, radius);
    path.lineTo(size.width, size.height - radius);
    path.quadraticBezierTo(
      size.width,
      size.height,
      size.width - radius,
      size.height,
    );
    path.lineTo(28, size.height);
    // Speech Tail
    path.lineTo(16, size.height + 12);
    path.lineTo(18, size.height);
    path.lineTo(radius, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - radius);
    path.lineTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);
    path.close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.12), 14, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SpeechBubblePainter oldDelegate) => false;
}

// Custom Painter for Security Shield Emblem
class _ShieldPainter extends CustomPainter {
  final LinearGradient gradient;

  _ShieldPainter({required this.gradient});

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.fill;

    final Path path = Path();
    path.moveTo(size.width * 0.5, 0);
    path.lineTo(size.width, size.height * 0.18);
    path.lineTo(size.width, size.height * 0.55);
    path.cubicTo(
      size.width,
      size.height * 0.82,
      size.width * 0.5,
      size.height,
      size.width * 0.5,
      size.height,
    );
    path.cubicTo(
      size.width * 0.5,
      size.height,
      0,
      size.height * 0.82,
      0,
      size.height * 0.55,
    );
    path.lineTo(0, size.height * 0.18);
    path.close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.25), 6, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ShieldPainter oldDelegate) => false;
}
