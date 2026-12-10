import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'leave_request_details_viewmodel.dart';

class LeaveRequestDetailsScreen extends StatelessWidget {
  const LeaveRequestDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<LeaveRequestDetailsViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FAFB),
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 16),
          ),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Leave Details',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Obx(() => Text(
              viewModel.requestData.value?.uuid ?? '',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            )),
          ],
        ),
      ),
      body: Obx(() {
        if (viewModel.isLoading.value && viewModel.requestData.value == null) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF555ABC)));
        }

        if (viewModel.errorMessage.value.isNotEmpty && viewModel.requestData.value == null) {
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

        final item = viewModel.requestData.value;
        if (item == null) {
          return const Center(child: Text('No request details found', style: TextStyle(color: Colors.grey)));
        }

        final statusUpper = item.status.toUpperCase();
        Color statusColor = Colors.green;
        Color statusBg = const Color(0xFFECFDF5);
        if (statusUpper == 'PENDING') {
          statusColor = Colors.orange;
          statusBg = const Color(0xFFFFF7ED);
        } else if (statusUpper == 'REJECTED') {
          statusColor = Colors.red;
          statusBg = const Color(0xFFFEF2F2);
        } else if (statusUpper == 'CANCELLED') {
          statusColor = Colors.purple;
          statusBg = const Color(0xFFF3E8FF);
        }

        String dateRangeStr = item.fromDate;
        if (item.toDate.isNotEmpty && item.toDate != item.fromDate) {
          dateRangeStr = '${item.fromDate} – ${item.toDate}';
        }

        String durStr = item.totalDays > 0
            ? '${item.totalDays.toStringAsFixed(item.totalDays % 1 == 0 ? 0 : 1)} ${item.totalDays == 1 ? "day" : "days"}'
            : '1 day';
        if (item.halfDay) {
          durStr += ' · Half Day';
        }

        final bool hasReviewer = item.reviewerName != null && item.reviewerName!.trim().isNotEmpty;
        final bool hasReviewerComment = item.reviewerComment != null && item.reviewerComment!.trim().isNotEmpty;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Details Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item.leaveTypeName, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.status,
                            style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(dateRangeStr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                    const SizedBox(height: 4),
                    Text(durStr, style: const TextStyle(color: Colors.grey, fontSize: 14)),

                    const SizedBox(height: 24),
                    const Divider(color: Color(0xFFF0F0F0)),
                    const SizedBox(height: 24),

                    if (item.appliedAt != null && item.appliedAt!.isNotEmpty) ...[
                      _buildDetailRow('Applied on', item.appliedAt!),
                      const SizedBox(height: 24),
                    ],
                    _buildDetailRow('Reason', item.reason.isNotEmpty ? item.reason : 'Not specified'),

                    if (hasReviewer) ...[
                      const SizedBox(height: 24),
                      _buildDetailRow('Reviewer', item.reviewerName!),
                    ],

                    if (hasReviewerComment) ...[
                      const SizedBox(height: 24),
                      _buildDetailRow('Review Comment', item.reviewerComment!),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Timeline Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Request timeline', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 24),

                    _buildTimelineItem(
                      icon: Icons.check,
                      iconColor: Colors.green,
                      iconBg: const Color(0xFFECFDF5),
                      title: 'Request submitted',
                      subtitle: item.appliedAt ?? item.fromDate,
                      isLast: statusUpper == 'PENDING',
                    ),

                    if (statusUpper == 'PENDING') ...[
                      _buildTimelineItem(
                        icon: Icons.access_time,
                        iconColor: Colors.orange,
                        iconBg: const Color(0xFFFFF7ED),
                        title: 'Awaiting approval',
                        subtitle: hasReviewer
                            ? '${item.reviewerName} will review your request'
                            : 'Awaiting manager review',
                        isLast: true,
                      ),
                    ] else if (statusUpper == 'APPROVED') ...[
                      _buildTimelineItem(
                        icon: Icons.check_circle_outline,
                        iconColor: Colors.green,
                        iconBg: const Color(0xFFECFDF5),
                        title: 'Approved',
                        subtitle: hasReviewer
                            ? 'Approved by ${item.reviewerName}${item.reviewedAt != null ? " on ${item.reviewedAt}" : ""}'
                            : (item.reviewedAt ?? 'Approved'),
                        isLast: true,
                      ),
                    ] else if (statusUpper == 'REJECTED') ...[
                      _buildTimelineItem(
                        icon: Icons.cancel_outlined,
                        iconColor: Colors.red,
                        iconBg: const Color(0xFFFEF2F2),
                        title: 'Rejected',
                        subtitle: hasReviewerComment
                            ? 'Reason: ${item.reviewerComment}'
                            : (item.reviewedAt ?? 'Rejected'),
                        isLast: true,
                      ),
                    ] else if (statusUpper == 'CANCELLED') ...[
                      _buildTimelineItem(
                        icon: Icons.close,
                        iconColor: Colors.purple,
                        iconBg: const Color(0xFFF3E8FF),
                        title: 'Request cancelled',
                        subtitle: 'Cancelled',
                        isLast: true,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Cancel Button (only if pending)
              if (statusUpper == 'PENDING')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showCancelBottomSheet(context, viewModel),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFEF2F2),
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Cancel Leave Request',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 16),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: Colors.grey.shade200,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              if (!isLast) const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }

  void _showCancelBottomSheet(BuildContext context, LeaveRequestDetailsViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Cancel leave?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 12),
            const Text(
              'This request will be withdrawn and your leave balance will be restored.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: const Text('Keep Request', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => viewModel.cancelLeave(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFEF2F2),
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text('Cancel Leave', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
