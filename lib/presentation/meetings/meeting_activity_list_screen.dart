import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/date_time_utils.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../data/models/meeting_activity_models.dart';
import '../../routes/route_names.dart';
import 'meeting_activity_detail_dialog.dart';
import 'meeting_activity_viewmodel.dart';

class MeetingActivityListScreen extends StatelessWidget {
  const MeetingActivityListScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<MeetingActivityViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Screen Header Bar
            _buildTopHeader(context),

            // 2. Attendance Status Card & Filter Bar
            _buildAttendanceStatusCard(viewModel),
            _buildDateFilterBar(context, viewModel),

            // 3. Meeting List Body
            Expanded(
              child: Obx(() {
                if (viewModel.isLoadingList.value && viewModel.meetingList.isEmpty) {
                  return _buildListSkeleton();
                }

                if (viewModel.listError.value.isNotEmpty) {
                  return _buildErrorState(
                    viewModel.listError.value,
                    () => viewModel.fetchMeetings(isRefresh: true),
                  );
                }

                if (viewModel.meetingList.isEmpty) {
                  return _buildEmptyState(
                    'No Meetings Found',
                    viewModel.selectedDateStr.value.isNotEmpty
                        ? 'No meeting activity recorded for ${viewModel.selectedDateStr.value}.'
                        : 'No meeting activity recorded in the last 30 days.',
                  );
                }

                return NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200) {
                      viewModel.fetchMeetings(isRefresh: false);
                    }
                    return false;
                  },
                  child: RefreshIndicator(
                    onRefresh: () => viewModel.fetchMeetings(isRefresh: true),
                    color: primaryBlue,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(14),
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: viewModel.meetingList.length +
                          (viewModel.isLoadingMoreList.value ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == viewModel.meetingList.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: primaryBlue),
                              ),
                            ),
                          );
                        }

                        final item = viewModel.meetingList[index];
                        return _buildMeetingCard(context, item);
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Header Bar ---
  Widget _buildTopHeader(BuildContext context) {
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
                  'Meeting & Execution',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Record & track internal meeting activities',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed(RoutesName.create_meeting_activity_view),
            icon: const Icon(Icons.add_rounded, size: 16, color: primaryDarkBlue),
            label: const Text(
              'Add Meeting',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11.5,
                color: primaryDarkBlue,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Attendance Status Card ---
  Widget _buildAttendanceStatusCard(MeetingActivityViewModel viewModel) {
    return Obx(() {
      final status = viewModel.attendanceStatusStr.value;
      final isCheckedIn = status == 'CHECKED_IN';
      final isCheckedOut = status == 'CHECKED_OUT';

      Color bg = const Color(0xFFF3F4F6);
      Color fg = secondaryTextColor;
      IconData icon = Icons.info_outline_rounded;
      String text = 'Checking attendance status...';

      if (isCheckedIn) {
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF047857);
        icon = Icons.check_circle_rounded;
        text = 'Attendance Checked In. Meeting creation active.';
      } else if (isCheckedOut) {
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFFDC2626);
        icon = Icons.cancel_rounded;
        text = 'Attendance Checked Out. Meeting creation disabled after End Day.';
      } else if (status == 'NOT_MARKED') {
        bg = const Color(0xFFFFFBEB);
        fg = const Color(0xFFB45309);
        icon = Icons.warning_amber_rounded;
        text = 'Attendance Check-in required before recording meetings.';
      }

      return Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: fg.withAlpha(40)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // --- 3. Date Filter Bar ---
  Widget _buildDateFilterBar(BuildContext context, MeetingActivityViewModel viewModel) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
      child: Row(
        children: [
          Expanded(
            child: Obx(() {
              final dateStr = viewModel.selectedDateStr.value;
              final hasFilter = dateStr.isNotEmpty;

              return GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: viewModel.selectedDateFilter.value ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    viewModel.setDateFilter(picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: hasFilter ? primaryLightBlue : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: hasFilter ? primaryBlue : cardBorderColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded, size: 16, color: primaryBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          hasFilter ? 'Filter Date: ${DateTimeUtils.formatDisplayDate(viewModel.selectedDateFilter.value)}' : 'Filter Date: Last 30 Days (Default)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: hasFilter ? FontWeight.bold : FontWeight.w500,
                            color: hasFilter ? primaryBlue : secondaryTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down_rounded, size: 20, color: secondaryTextColor),
                    ],
                  ),
                ),
              );
            }),
          ),
          Obx(() {
            if (viewModel.selectedDateStr.value.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: GestureDetector(
                onTap: () => viewModel.clearDateFilter(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.close_rounded, size: 14, color: Colors.red),
                      SizedBox(width: 4),
                      Text(
                        'Clear',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- 4. Meeting Card Item ---
  Widget _buildMeetingCard(BuildContext context, MeetingActivityItem item) {
    return GestureDetector(
      onTap: () => MeetingActivityDetailDialog.show(context, item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cardBorderColor),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.02),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Subject & Mode Badge
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.subject,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: primaryDarkBlue,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _buildModeBadge(item.mode, item.modeLabel),
              ],
            ),
            const SizedBox(height: 8),

            // Time & Date info
            Row(
              children: [
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded, size: 14, color: primaryBlue),
                    const SizedBox(width: 4),
                    Text(
                      '${item.startTime} - ${item.endTime}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primaryDarkBlue,
                      ),
                    ),
                  ],
                ),
                if (item.durationMinutes != null && item.durationMinutes! > 0) ...[
                  const SizedBox(width: 12),
                  Text(
                    '(${item.durationMinutes} min)',
                    style: const TextStyle(fontSize: 11, color: secondaryTextColor),
                  ),
                ],
                const Spacer(),
                Text(
                  DateTimeUtils.formatDisplayDate(item.meetingDate),
                  style: const TextStyle(fontSize: 11, color: secondaryTextColor),
                ),
              ],
            ),

            if (item.description != null && item.description!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                item.description!,
                style: const TextStyle(fontSize: 11.5, color: secondaryTextColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            if (item.createdAtLocal != null && item.createdAtLocal!.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Created: ${item.createdAtLocal!.trim()}',
                style: const TextStyle(fontSize: 10.5, color: secondaryTextColor),
              ),
            ] else if (item.createdAt != null && item.createdAt!.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Created: ${DateTimeUtils.formatDisplayDateTime(item.createdAt!)}',
                style: const TextStyle(fontSize: 10.5, color: secondaryTextColor),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModeBadge(String mode, String label) {
    Color bg;
    Color fg;
    switch (mode.toUpperCase()) {
      case 'ONLINE':
        bg = const Color(0xFFEFF6FF);
        fg = const Color(0xFF1D4ED8);
        break;
      case 'OTHER':
        bg = const Color(0xFFFFFBEB);
        fg = const Color(0xFFB45309);
        break;
      case 'OFFICE':
      default:
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF047857);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildListSkeleton() {
    return AppShimmer(
      child: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: 5,
        itemBuilder: (context, index) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: SkeletonBox(height: 84, borderRadius: 14),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String title, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.event_busy_rounded,
            size: 48,
            color: secondaryTextColor,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: primaryDarkBlue,
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: secondaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorderColor),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(0, 0, 0, 0.03),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF2F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning_amber_rounded, size: 36, color: Colors.red),
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to Load Meetings',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: primaryDarkBlue,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, color: secondaryTextColor),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18, color: Colors.white),
                label: const Text('Retry Request', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
