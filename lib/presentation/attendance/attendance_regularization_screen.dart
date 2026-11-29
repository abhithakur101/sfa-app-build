import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'attendance_regularization_viewmodel.dart';

class AttendanceRegularizationScreen extends StatelessWidget {
  const AttendanceRegularizationScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<AttendanceRegularizationViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Screen Header Bar
            _buildTopHeader(viewModel),

            // 2. Main Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Status Card
                    _buildStatusCard(viewModel),
                    const SizedBox(height: 10),

                    // Verification Details Card
                    _buildVerificationCard(),
                    const SizedBox(height: 16),

                    // Regularize Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => viewModel.regularize(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'Regularize Attendance',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Screen Header Bar ---
  Widget _buildTopHeader(AttendanceRegularizationViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryDarkBlue, primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Get.back(),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Daily Attendance',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 1),
                Obx(() => Text(
                  viewModel.date.value,
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Status Card ---
  Widget _buildStatusCard(AttendanceRegularizationViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(106, 63, 214, 0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Day status', style: TextStyle(color: secondaryTextColor, fontSize: 11.5)),
                  const SizedBox(height: 2),
                  Obx(() => Text(
                    viewModel.status.value,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: primaryDarkBlue),
                  )),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDFF4E9),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Obx(() => Text(
                  viewModel.status.value.toLowerCase(),
                  style: const TextStyle(color: Color(0xFF15774A), fontWeight: FontWeight.bold, fontSize: 11.5),
                )),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Login & Logout Boxes
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Login', style: TextStyle(color: secondaryTextColor, fontSize: 10.5, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Obx(() => Text(
                        viewModel.loginTime.value,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: primaryDarkBlue),
                      )),
                      const SizedBox(height: 2),
                      Obx(() => Text(
                        viewModel.loginLocation.value,
                        style: const TextStyle(color: secondaryTextColor, fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Logout', style: TextStyle(color: secondaryTextColor, fontSize: 10.5, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Obx(() => Text(
                        viewModel.logoutTime.value,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: primaryDarkBlue),
                      )),
                      const SizedBox(height: 2),
                      Obx(() => Text(
                        viewModel.logoutLocation.value,
                        style: const TextStyle(color: secondaryTextColor, fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFFEEF0F5), height: 1),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total work hours', style: TextStyle(color: secondaryTextColor, fontSize: 13, fontWeight: FontWeight.w500)),
              Obx(() => Text(
                viewModel.totalWorkHours.value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: primaryDarkBlue),
              )),
            ],
          ),
        ],
      ),
    );
  }

  // --- 3. Verification Details Card ---
  Widget _buildVerificationCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(106, 63, 214, 0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Verification details',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: primaryDarkBlue),
          ),
          const SizedBox(height: 12),
          _buildVerificationItem(
            icon: Icons.location_on_outlined,
            title: 'Location verified',
            subtitle: 'GPS accuracy: 12 metres',
          ),
          const SizedBox(height: 12),
          _buildVerificationItem(
            icon: Icons.camera_alt_outlined,
            title: 'Selfie verified',
            subtitle: 'Face match successful',
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationItem({required IconData icon, required String title, required String subtitle}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryLightBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: primaryBlue, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: primaryDarkBlue),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: secondaryTextColor, fontSize: 11.5),
              ),
            ],
          ),
        ),
        const Icon(Icons.check_circle_rounded, color: Color(0xFF15774A), size: 20),
      ],
    );
  }
}
