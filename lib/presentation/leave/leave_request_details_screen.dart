import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/utils/hero_tags.dart';
import '../../core/widgets/app_hero.dart';
import '../../core/widgets/app_shimmer.dart';
import 'leave_request_details_viewmodel.dart';
import '../../data/models/leave_models.dart';

class LeaveRequestDetailsScreen extends StatelessWidget {
  const LeaveRequestDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<LeaveRequestDetailsViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F4FA),
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 48,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12, top: 6, bottom: 6),
          child: GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE6E8F2)),
              ),
              child: const Icon(Icons.chevron_left, color: Color(0xFF14162E), size: 20),
            ),
          ),
        ),
        title: const Text(
          'Leave details',
          style: TextStyle(
            color: Color(0xFF14162E),
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: -0.2,
          ),
        ),
      ),
      body: Obx(() {
        final isLoading = viewModel.isLoading.value;
        final errorMessage = viewModel.errorMessage.value;
        final item = viewModel.requestData.value;

        if (isLoading && item == null) {
          return const LeaveDetailSkeleton();
        }

        if (errorMessage.isNotEmpty && item == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                errorMessage,
                style: const TextStyle(color: Color(0xFFB42335)),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (item == null) {
          return const Center(
            child: Text('No request details found', style: TextStyle(color: Color(0xFF6B6F8D))),
          );
        }

        final bool isCancellable = _isCancellable(item);

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Summary Hero Card
                        AppHero(
                          tag: HeroTags.leaveCard(item.uuid),
                          child: _buildHeroSummaryCard(item),
                        ),
                        const SizedBox(height: 10),

                        // Information and Timeline Cards
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final bool isDesktop = constraints.maxWidth >= 720;
                            if (isDesktop) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _buildInformationCard(item)),
                                  const SizedBox(width: 10),
                                  Expanded(child: _buildTimelineCard(item)),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                _buildInformationCard(item),
                                const SizedBox(height: 10),
                                _buildTimelineCard(item),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Fixed Bottom Action Bar (Cancel Request - only if Cancellable)
            if (isCancellable)
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3F4FA),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: () => _showCancelBottomSheet(context, viewModel, item),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFFB42335),
                            side: const BorderSide(color: Color(0xFFB42335), width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          icon: const Icon(Icons.close, size: 16, color: Color(0xFFB42335)),
                          label: const Text(
                            'Cancel leave request',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                              color: Color(0xFFB42335),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Summary Hero Card (.hero)
  // ---------------------------------------------------------------------------
  Widget _buildHeroSummaryCard(LeaveRequestData item) {
    final statusUpper = item.status.trim().toUpperCase();

    Color chipBg = const Color(0xFFDCF6E8);
    Color chipText = const Color(0xFF0F7A4D);
    Color dateBandColor = const Color(0xFF168A5A);
    String statusLabel = 'Approved';

    if (statusUpper == 'PENDING' || statusUpper == 'SUBMITTED' || statusUpper == 'APPLIED') {
      chipBg = const Color(0xFFFFF1DC);
      chipText = const Color(0xFFB45309);
      dateBandColor = const Color(0xFFD97706);
      statusLabel = 'Pending';
    } else if (statusUpper == 'REJECTED' || statusUpper == 'REJECT' || statusUpper == 'DECLINED') {
      chipBg = const Color(0xFFFDE4E7);
      chipText = const Color(0xFFB42335);
      dateBandColor = const Color(0xFFC9344A);
      statusLabel = 'Rejected';
    } else if (statusUpper == 'CANCELLED') {
      chipBg = const Color(0xFFFDE4E7);
      chipText = const Color(0xFFB42335);
      dateBandColor = const Color(0xFFC9344A);
      statusLabel = 'Cancelled';
    } else {
      statusLabel = item.status;
    }

    final dt = _parseDate(item.fromDate);
    final monthAbbr = dt != null ? DateFormat('MMM').format(dt) : 'FEB';
    final dayNum = dt != null ? dt.day.toString() : '1';
    final weekdayStr = dt != null ? DateFormat('EEE').format(dt) : '';

    final String fullDateStr = _formatFullDate(item);
    final String leaveTypeHeader = item.clientReference != null && item.clientReference!.isNotEmpty
        ? '${item.leaveTypeName} · #${item.clientReference}'
        : item.leaveTypeName;

    String leaveTypeSubtext = 'Single-day leave';
    if (item.halfDay) {
      leaveTypeSubtext = 'Half-day leave';
    } else if (item.totalDays > 1) {
      leaveTypeSubtext = 'Multi-day leave';
    }

    final String durationPillText = item.totalDays > 0
        ? '${item.totalDays % 1 == 0 ? item.totalDays.toInt() : item.totalDays.toStringAsFixed(1)} ${item.totalDays == 1 ? "day" : "days"}'
        : '1 day';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B1B4B), Color(0xFF4F46C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(20, 22, 46, 0.06),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row (Kind & Chip)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  leaveTypeHeader,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: chipText,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        color: chipText,
                        fontWeight: FontWeight.w600,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Date Tile & Date details
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Date tile (.date)
              Container(
                width: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      color: dateBandColor,
                      child: Text(
                        monthAbbr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      dayNum,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.15,
                        color: Color(0xFF14162E),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        weekdayStr,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF6B6F8D),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Date info
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullDateStr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      leaveTypeSubtext,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        durationPillText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Request Information Card (.card)
  // ---------------------------------------------------------------------------
  Widget _buildInformationCard(LeaveRequestData item) {
    final String appliedOnText = _formatDateTime(item.appliedAt ?? item.fromDate);
    final String reviewerName = item.reviewerName ?? item.reportingManagerName ?? 'Manager';
    final String reviewerInitials = _getInitials(reviewerName);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6E8F2)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(20, 22, 46, 0.05),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color.fromRGBO(20, 22, 46, 0.04),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Request information',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14162E),
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 4),
          _buildInfoRow('Applied on', Text(appliedOnText, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5))),
          _buildInfoRow('Reason', Text(item.reason.isNotEmpty ? item.reason : 'Not specified', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5))),
          _buildInfoRow(
            'Reviewer',
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    color: Color(0xFFECEBFF),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      reviewerInitials,
                      style: const TextStyle(
                        color: Color(0xFF4F46C8),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    reviewerName,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (item.reviewerComment != null && item.reviewerComment!.trim().isNotEmpty)
            _buildInfoRow(
              'Review comment',
              Text(
                item.reviewerComment!,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
              isLast: true,
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, Widget contentWidget, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: Color(0xFFE6E8F2))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF6B6F8D), fontSize: 13),
          ),
          const SizedBox(width: 12),
          Flexible(child: contentWidget),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Request Timeline Card (.tl)
  // ---------------------------------------------------------------------------
  Widget _buildTimelineCard(LeaveRequestData item) {
    final statusUpper = item.status.trim().toUpperCase();
    final String appliedOnText = _formatDateTime(item.appliedAt ?? item.fromDate);
    final String reviewerName = item.reviewerName ?? item.reportingManagerName ?? 'Manager';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6E8F2)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(20, 22, 46, 0.05),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color.fromRGBO(20, 22, 46, 0.04),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Request timeline',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14162E),
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 10),

          // Step 1: Request submitted (Always Done)
          _buildTimelineStep(
            state: _TimelineState.done,
            title: 'Request submitted',
            subtitle: appliedOnText,
            isLast: false,
          ),

          // Step 2: Dependent on status
          if (statusUpper == 'PENDING' || statusUpper == 'SUBMITTED' || statusUpper == 'APPLIED') ...[
            _buildTimelineStep(
              state: _TimelineState.wait,
              title: 'Awaiting approval',
              subtitle: '$reviewerName will review your request',
              isLast: true,
            ),
          ] else if (statusUpper == 'APPROVED' || statusUpper == 'ACCEPT' || statusUpper == 'ACCEPTED') ...[
            _buildTimelineStep(
              state: _TimelineState.done,
              title: 'Approved',
              subtitle: 'Approved by $reviewerName',
              isLast: true,
            ),
          ] else if (statusUpper == 'REJECTED' || statusUpper == 'REJECT' || statusUpper == 'DECLINED') ...[
            _buildTimelineStep(
              state: _TimelineState.stop,
              title: 'Rejected',
              subtitle: item.reviewerComment != null && item.reviewerComment!.isNotEmpty
                  ? 'Reason: ${item.reviewerComment}'
                  : 'Request rejected by $reviewerName',
              isLast: true,
            ),
          ] else if (statusUpper == 'CANCELLED') ...[
            _buildTimelineStep(
              state: _TimelineState.done,
              title: 'Request cancelled',
              subtitle: 'You withdrew this request',
              isLast: true,
            ),
          ] else ...[
            _buildTimelineStep(
              state: _TimelineState.done,
              title: item.status,
              subtitle: item.status,
              isLast: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimelineStep({
    required _TimelineState state,
    required String title,
    required String subtitle,
    required bool isLast,
  }) {
    Color dotBg = const Color(0xFFDCF6E8);
    Color dotColor = const Color(0xFF0F7A4D);
    IconData icon = Icons.check;

    if (state == _TimelineState.wait) {
      dotBg = const Color(0xFFFFF1DC);
      dotColor = const Color(0xFFB45309);
      icon = Icons.access_time;
    } else if (state == _TimelineState.stop) {
      dotBg = const Color(0xFFFDE4E7);
      dotColor = const Color(0xFFB42335);
      icon = Icons.close;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: dotBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: dotColor, size: 16),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: state == _TimelineState.done ? const Color(0xFF0F7A4D) : const Color(0xFFE6E8F2),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 2 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF14162E),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF6B6F8D),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Cancellation Rule Helper
  // ---------------------------------------------------------------------------
  bool _isCancellable(LeaveRequestData item) {
    final statusUpper = item.status.trim().toUpperCase();
    if (statusUpper == 'PENDING' || statusUpper == 'SUBMITTED' || statusUpper == 'APPLIED') {
      return true;
    }
    if (statusUpper == 'APPROVED' || statusUpper == 'ACCEPT' || statusUpper == 'ACCEPTED') {
      final fromDt = DateTime.tryParse(item.fromDate);
      if (fromDt != null) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final startDate = DateTime(fromDt.year, fromDt.month, fromDt.day);
        return startDate.isAfter(today);
      }
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // Cancellation Modal Bottom Sheet (.sheet)
  // ---------------------------------------------------------------------------
  void _showCancelBottomSheet(
    BuildContext context,
    LeaveRequestDetailsViewModel viewModel,
    LeaveRequestData item,
  ) {
    final String reviewerName = item.reviewerName ?? item.reportingManagerName ?? 'Manager';
    final String dateStr = _formatShortDateRange(item);
    final TextEditingController reasonController = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6E8F2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Cancel this leave request?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF14162E),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your request for $dateStr will be withdrawn and $reviewerName will no longer review it.',
                style: const TextStyle(
                  color: Color(0xFF6B6F8D),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: reasonController,
                maxLength: 500,
                maxLines: 3,
                style: const TextStyle(fontSize: 13.5, color: Color(0xFF14162E)),
                decoration: InputDecoration(
                  hintText: 'Reason for cancellation (optional)',
                  hintStyle: const TextStyle(color: Color(0xFF9EA3B8), fontSize: 13.5),
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE6E8F2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF4F46C8)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE6E8F2)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(() {
                final isBusy = viewModel.isLoading.value;
                return Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: TextButton(
                          onPressed: isBusy ? null : () => Get.back(),
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFECEBFF),
                            foregroundColor: const Color(0xFF4F46C8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text(
                            'Keep request',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: isBusy
                              ? null
                              : () => viewModel.cancelLeave(
                                    reason: reasonController.text,
                                  ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC9344A),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isBusy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Cancel request',
                                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Date Formatting Helpers
  // ---------------------------------------------------------------------------
  DateTime? _parseDate(String dateStr) {
    if (dateStr.isEmpty) return null;
    try {
      return DateTime.tryParse(dateStr);
    } catch (_) {
      return null;
    }
  }

  String _formatFullDate(LeaveRequestData item) {
    final startDt = _parseDate(item.fromDate);
    final endDt = _parseDate(item.toDate);

    if (startDt == null) return item.fromDate;

    if (endDt == null || item.toDate == item.fromDate || item.toDate.isEmpty) {
      return DateFormat('EEEE, d MMMM yyyy').format(startDt);
    }

    return '${DateFormat('d MMM yyyy').format(startDt)} – ${DateFormat('d MMM yyyy').format(endDt)}';
  }

  String _formatShortDateRange(LeaveRequestData item) {
    final startDt = _parseDate(item.fromDate);
    final endDt = _parseDate(item.toDate);

    if (startDt == null) return item.fromDate;

    if (endDt == null || item.toDate == item.fromDate || item.toDate.isEmpty) {
      return DateFormat('d MMM yyyy').format(startDt);
    }

    return '${DateFormat('d MMM').format(startDt)}–${DateFormat('d MMM yyyy').format(endDt)}';
  }

  String _formatDateTime(String dateTimeStr) {
    final dt = _parseDate(dateTimeStr);
    if (dt == null) return dateTimeStr;
    return DateFormat('d MMM yyyy, h:mm a').format(dt);
  }

  String _getInitials(String name) {
    final words = name.trim().split(' ');
    if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    if (words.isNotEmpty && words[0].isNotEmpty) {
      return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'PM';
  }
}

enum _TimelineState { done, wait, stop }

class LeaveDetailSkeleton extends StatelessWidget {
  const LeaveDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E8F2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonBox(width: 140, height: 16),
                  SizedBox(height: 10),
                  SkeletonBox(width: 200, height: 14),
                  SizedBox(height: 6),
                  SkeletonBox(width: 120, height: 12),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E8F2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonBox(width: 100, height: 14),
                  SizedBox(height: 10),
                  SkeletonBox(height: 12),
                  SizedBox(height: 6),
                  SkeletonBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
