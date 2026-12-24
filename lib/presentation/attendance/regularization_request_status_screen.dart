import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/widgets/app_shimmer.dart';
import 'regularization_request_status_viewmodel.dart';

class RegularizationRequestStatusScreen extends StatelessWidget {
  const RegularizationRequestStatusScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<RegularizationRequestStatusViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Screen Header Bar
            _buildTopHeader(),

            // 2. Main Scrollable Body
            Expanded(
              child: Obx(() {
                if (viewModel.isLoading.value) {
                  return const RegularizationRequestStatusSkeleton();
                }

                if (viewModel.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        viewModel.errorMessage.value,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final data = viewModel.displayData.value;
                if (data == null) {
                  return const Center(
                    child: Text('No details found', style: TextStyle(color: secondaryTextColor)),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),

                      // Icon & Status Header
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF4D6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.access_time_rounded, color: Color(0xFF8A5D00), size: 36),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Request Submitted',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: primaryDarkBlue),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Your regularization is awaiting manager review.',
                        style: TextStyle(color: secondaryTextColor, fontSize: 12.5),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4D6),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          data.status,
                          style: const TextStyle(color: Color(0xFF8A5D00), fontWeight: FontWeight.bold, fontSize: 11.5),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Details Card
                      Container(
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
                          children: [
                            _buildDetailRow('Request ID', data.requestId),
                            const Divider(height: 16, color: Color(0xFFEEF0F5)),
                            _buildDetailRow('Attendance date', data.attendanceDate),
                            const Divider(height: 16, color: Color(0xFFEEF0F5)),
                            _buildDetailRow('Corrected time', data.correctedTime),
                            const Divider(height: 16, color: Color(0xFFEEF0F5)),
                            _buildDetailRow('Reason', data.reason),
                            const Divider(height: 16, color: Color(0xFFEEF0F5)),
                            _buildDetailRow('Reporting Manager', data.approverName, isLast: true),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                );
              }),
            ),

            // 3. Bottom Action Footer Bar
            _buildBottomDoneBar(viewModel),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Screen Header Bar ---
  Widget _buildTopHeader() {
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
              children: const [
                Text(
                  'Request Status',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Your regularization request details',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Row Item with RenderFlex Overflow Fix
  Widget _buildDetailRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: secondaryTextColor, fontSize: 12),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
                color: primaryDarkBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 3. Bottom Action Footer Bar ---
  Widget _buildBottomDoneBar(RegularizationRequestStatusViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: cardBorderColor)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () => viewModel.done(),
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text(
            'Done',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ),
    );
  }
}

class RegularizationRequestStatusSkeleton extends StatelessWidget {
  const RegularizationRequestStatusSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Header Icon Circle Skeleton
            const SkeletonBox(
              width: 64,
              height: 64,
              shape: CircleBorder(),
            ),
            const SizedBox(height: 12),
            // Title text line
            const SkeletonBox(width: 160, height: 20),
            const SizedBox(height: 8),
            // Subtitle text line
            const SkeletonBox(width: 240, height: 13),
            const SizedBox(height: 12),
            // Status badge pill skeleton
            const SkeletonBox(width: 90, height: 24, borderRadius: 99),
            const SizedBox(height: 20),

            // Details Card Container Skeleton
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E8F0)),
              ),
              child: Column(
                children: List.generate(5, (index) {
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            SkeletonBox(width: 110, height: 14),
                            SkeletonBox(width: 120, height: 14),
                          ],
                        ),
                      ),
                      if (index < 4) const Divider(height: 16, color: Color(0xFFEEF0F5)),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
