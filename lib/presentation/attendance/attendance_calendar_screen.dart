import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/widgets/app_shimmer.dart';
import 'attendance_calendar_viewmodel.dart';
import '../account/attendance_viewmodel.dart';
import '../../routes/route_names.dart';
import '../../data/models/day_status_response.dart';

class AttendanceCalendarScreen extends StatelessWidget {
  const AttendanceCalendarScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<AttendanceCalendarViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Header Bar
            _buildTopHeader(viewModel),

            // 2. Main Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    
                    // Top Stat Cards Row
                    Obx(() {
                      final totals = viewModel.totals.value;
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            _buildStatCard('${totals.present}', 'Present', const Color(0xFF15774A)),
                            const SizedBox(width: 6),
                            _buildStatCard('${totals.absent}', 'Absent', const Color(0xFFB42F2F)),
                            const SizedBox(width: 6),
                            _buildStatCard('${totals.approvedLeaves}', 'Leave', const Color(0xFF1F55C4)),
                            const SizedBox(width: 6),
                            _buildStatCard('${totals.late}', 'Late', const Color(0xFF8A5D00)),
                            const SizedBox(width: 6),
                            _buildStatCard('${totals.halfDay}', 'Half', const Color(0xFFD97706)),
                          ],
                        ),
                      );
                    }),
                    
                    const SizedBox(height: 12),

                    // Calendar Section Card
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 14),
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
                          // Calendar Header with Prev/Next Month Navigation
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  InkWell(
                                    onTap: viewModel.previousMonth,
                                    borderRadius: BorderRadius.circular(20),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Icon(
                                        Icons.chevron_left_rounded,
                                        color: primaryDarkBlue,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  Obx(() => Text(
                                    DateFormat('MMMM yyyy').format(viewModel.currentMonth.value),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: primaryDarkBlue,
                                    ),
                                  )),
                                  InkWell(
                                    onTap: viewModel.nextMonth,
                                    borderRadius: BorderRadius.circular(20),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Icon(
                                        Icons.chevron_right_rounded,
                                        color: primaryDarkBlue,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Obx(() => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: primaryLightBlue,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${viewModel.attendancePercentage} attendance',
                                  style: const TextStyle(
                                    color: primaryBlue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11.5,
                                  ),
                                ),
                              )),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Days of week
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                                .map((day) => Expanded(
                                      child: Center(
                                        child: Text(
                                          day,
                                          style: const TextStyle(
                                            color: secondaryTextColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 6),

                          // Calendar Grid
                          Obx(() {
                            if (viewModel.isLoading.value) {
                              return const AttendanceCalendarSkeleton();
                            }
                            return _buildCalendarGrid(viewModel);
                          }),

                          const SizedBox(height: 12),
                          const Divider(color: Color(0xFFEEF0F5), height: 1),
                          const SizedBox(height: 8),

                          // Legend
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildLegendItem(Colors.green.shade200, 'Present'),
                              _buildLegendItem(Colors.red.shade200, 'Absent'),
                              _buildLegendItem(Colors.blue.shade200, 'Leave'),
                              _buildLegendItem(Colors.grey.shade300, 'Holiday'),
                              _buildLegendItem(Colors.orange.shade200, 'Half Day'),
                              _buildLegendItem(Colors.orange.shade300, 'Late'),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Dynamic Selected Day Status Detail Card
                    _buildSelectedDayStatusCard(viewModel),

                    const SizedBox(height: 16),

                    // Recent History Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Obx(() => Text(
                            'Recent history (${viewModel.recentHistoryList.length})',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: primaryDarkBlue,
                            ),
                          )),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Recent History List
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Obx(() {
                        if (viewModel.isHistoryLoading.value && viewModel.recentHistoryList.isEmpty) {
                          return const RecentHistorySkeletonList();
                        }

                        if (viewModel.recentHistoryList.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text('No recent history found', style: TextStyle(color: secondaryTextColor)),
                            ),
                          );
                        }

                        final displayList = viewModel.recentHistoryList.take(5).toList();

                        return ListView.separated(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: displayList.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final dynamic recordRaw = displayList[index];
                            if (recordRaw is AttendanceRecord) {
                              return _buildHistoryCardItem(recordRaw);
                            }
                            return const SizedBox.shrink();
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Selected Day Status Details Card
  Widget _buildSelectedDayStatusCard(AttendanceCalendarViewModel viewModel) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(14),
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
      child: Obx(() {
        final selectedDate = viewModel.selectedDate.value;
        final dateHeaderStr = DateFormat('EEEE, dd MMM yyyy').format(selectedDate);

        if (viewModel.isDayStatusLoading.value) {
          return const SelectedDayStatusSkeletonContent();
        }

        final dayData = viewModel.selectedDayStatus.value;
        final hasError = viewModel.dayStatusError.value.isNotEmpty;
        final statusStr = dayData?.dayStatus ?? 'NO_RECORD';
        final statusColor = _getStatusColor(statusStr);
        final statusLabel = _getStatusLabel(statusStr);

        String checkInStr = 'Not recorded';
        if (dayData?.checkInLocal != null && dayData!.checkInLocal!.trim().isNotEmpty) {
          checkInStr = dayData!.checkInLocal!.trim();
        } else if (dayData?.checkInAt != null && dayData!.checkInAt!.isNotEmpty) {
          try {
            final dt = DateTime.parse(dayData.checkInAt!).toLocal();
            checkInStr = DateFormat('hh:mm a').format(dt);
          } catch (_) {
          }
        }

        String checkOutStr = 'Not recorded';
        if (dayData?.checkOutLocal != null && dayData!.checkOutLocal!.trim().isNotEmpty) {
          checkOutStr = dayData!.checkOutLocal!.trim();
        } else if (dayData?.checkOutAt != null && dayData!.checkOutAt!.isNotEmpty) {
          try {
            final dt = DateTime.parse(dayData.checkOutAt!).toLocal();
            checkOutStr = DateFormat('hh:mm a').format(dt);
          } catch (_) {
            checkOutStr = 'Not recorded';
          }
        } else if (statusStr.toUpperCase() == 'CHECKED_IN') {
          checkOutStr = 'In progress';
        }

        String durationStr = '';
        if (dayData?.workedMinutes != null && dayData!.workedMinutes! > 0) {
          final hrs = dayData.workedMinutes! ~/ 60;
          final mins = dayData.workedMinutes! % 60;
          durationStr = hrs > 0 ? '${hrs}h ${mins}m' : '${mins}m';
        }

        final regBadge = _buildRegularizationStatusBadge(dayData);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateHeaderStr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.5,
                          color: primaryDarkBlue,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Day Status Overview',
                        style: TextStyle(color: secondaryTextColor, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                _buildPill(
                  color: statusColor,
                  icon: _getStatusIcon(statusStr),
                  text: statusLabel,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFEEF0F5), height: 1),
            const SizedBox(height: 10),

            if (hasError && dayData == null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Text(
                  viewModel.dayStatusError.value,
                  style: const TextStyle(color: secondaryTextColor, fontSize: 12),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.login_rounded, size: 16, color: Color(0xFF16A34A)),
                        const SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Check-in', style: TextStyle(fontSize: 10, color: secondaryTextColor)),
                            Text(
                              checkInStr,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: primaryDarkBlue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.logout_rounded, size: 16, color: Color(0xFF4F46E5)),
                        const SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Check-out', style: TextStyle(fontSize: 10, color: secondaryTextColor)),
                            Text(
                              checkOutStr,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: primaryDarkBlue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (durationStr.isNotEmpty || (dayData?.isLate ?? false) || regBadge != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (durationStr.isNotEmpty)
                      _buildPill(
                        color: primaryBlue,
                        icon: Icons.timer_outlined,
                        text: 'Worked $durationStr',
                      ),
                    if (dayData?.isLate ?? false)
                      _buildPill(
                        color: const Color(0xFF8A5D00),
                        icon: Icons.access_time_rounded,
                        text: 'Late Entry',
                      ),
                    if (regBadge != null)
                      regBadge,
                  ],
                ),
              ],
            ],

            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _navigateToRegularize(viewModel);
                },
                icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                label: const Text('Regularize Attendance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  void _navigateToRegularize(AttendanceCalendarViewModel viewModel) {
    final dayData = viewModel.selectedDayStatus.value;
    final dateStr = dayData?.date ?? DateFormat('yyyy-MM-dd').format(viewModel.selectedDate.value);

    Get.toNamed(
      RoutesName.apply_regularization_view,
      arguments: {
        'date': dateStr,
        'attendanceUuid': dayData?.attendanceUuid,
        'checkInAt': dayData?.checkInAt,
        'checkOutAt': dayData?.checkOutAt,
        'status': dayData?.dayStatus,
      },
    );
  }

  Widget? _buildRegularizationStatusBadge(DayStatusData? dayData) {
    if (dayData == null) return null;

    final regStatusRaw = dayData.regularizationStatus?.trim();
    if (regStatusRaw == null || regStatusRaw.isEmpty) return null;

    final regStatus = regStatusRaw.toUpperCase();
    if (regStatus == 'NONE' || regStatus == 'NULL') return null;

    String text;
    Color color;

    switch (regStatus) {
      case 'APPROVED':
        text = 'REGULARIZATION APPROVED';
        color = const Color(0xFFB42F2F); // Red colour as requested
        break;
      case 'PENDING':
        text = 'REGULARIZATION PENDING';
        color = const Color(0xFF8A5D00);
        break;
      case 'REJECTED':
        text = 'REGULARIZATION REJECTED';
        color = const Color(0xFF6B7090);
        break;
      default:
        text = 'REGULARIZATION $regStatus';
        color = secondaryTextColor;
        break;
    }

    return _buildPill(
      color: color,
      icon: Icons.edit_calendar_rounded,
      text: text,
    );
  }

  // Top Screen Header Bar
  Widget _buildTopHeader(AttendanceCalendarViewModel viewModel) {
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
                  'Attendance',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 1),
                Obx(() => Text(
                  DateFormat('MMMM yyyy').format(viewModel.currentMonth.value),
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                )),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: primaryLightBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.groups_outlined, color: primaryBlue, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String count, String label, Color color) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: primaryDarkBlue),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11.5),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: secondaryTextColor, fontSize: 10, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  // Attendance History Card Widget (.card)
  Widget _buildHistoryCardItem(AttendanceRecord record) {
    final statusColor = _getStatusColor(record.status);
    final statusLabel = _getStatusLabel(record.status);
    final statusIcon = _getStatusIcon(record.status);

    final monthStr = DateFormat('MMM').format(record.businessDateObj).toUpperCase();
    final dayNumStr = DateFormat('dd').format(record.businessDateObj);
    final dayOfWeekStr = DateFormat('EEE').format(record.businessDateObj);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: cardBorderColor),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(20, 22, 60, 0.06),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (record.hasLocationDetails) {
              record.isExpanded.toggle();
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Calendar Badge Component (.cal)
                Container(
                  width: 52,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: Text(
                          monthStr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        dayNumStr,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          color: primaryDarkBlue,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        dayOfWeekStr,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: secondaryTextColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Card Main Body (.body)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Status pill + Carried badge + Chevron icon
                      Row(
                        children: [
                          _buildPill(
                            color: statusColor,
                            icon: statusIcon,
                            text: statusLabel,
                          ),
                          if (record.carriedFromPrevious) ...[
                            const SizedBox(width: 6),
                            _buildPill(
                              color: const Color(0xFF0D9488),
                              icon: Icons.sync_rounded,
                              text: 'Carried',
                            ),
                          ],
                          const Spacer(),
                          if (record.hasLocationDetails)
                            Obx(
                              () => AnimatedRotation(
                                turns: record.isExpanded.value ? 0.5 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: secondaryTextColor,
                                  size: 20,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Times Row (.times): In & Out blocks
                      Row(
                        children: [
                          // In Block
                          Expanded(
                            child: _buildTimeBlock(
                              icon: Icons.login_rounded,
                              iconColor: const Color(0xFF16A34A),
                              label: 'In',
                              value: record.checkInTimeStr,
                              fallback: record.status.toUpperCase() == 'MISSING_PUNCH'
                                  ? 'Not recorded'
                                  : null,
                            ),
                          ),

                          // Out Block
                          Expanded(
                            child: _buildTimeBlock(
                              icon: Icons.logout_rounded,
                              iconColor: const Color(0xFF4F46E5),
                              label: 'Out',
                              value: record.checkOutTimeStr,
                              fallback: record.status.toUpperCase() == 'MISSING_PUNCH'
                                  ? 'Not recorded'
                                  : (record.status.toUpperCase() == 'CHECKED_IN'
                                      ? 'In progress'
                                      : 'Not recorded'),
                            ),
                          ),
                        ],
                      ),

                      // Worked Duration (.dur)
                      if (record.workedDurationStr != null &&
                          record.workedDurationStr!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        _buildPill(
                          color: primaryBlue,
                          icon: Icons.timer_outlined,
                          text: 'Worked ${record.workedDurationStr}',
                        ),
                      ],

                      // Expandable Location Section (.loc)
                      Obx(() {
                        if (!record.isExpanded.value || !record.hasLocationDetails) {
                          return const SizedBox.shrink();
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            const Divider(color: cardBorderColor, height: 1),
                            const SizedBox(height: 8),

                            // Check-in Location Row (Green Color)
                            if (record.checkInLat != null ||
                                (record.checkInLocation.value.isNotEmpty &&
                                    record.checkInLocation.value != "Location not available"))
                              _buildLocationRow(
                                title: 'Check-in',
                                timeStr: record.checkInCapturedAtStr,
                                locationStr: record.checkInLocation.value,
                                accuracy: record.checkInAccuracy,
                                locationTextColor: const Color(0xFF16A34A),
                              ),

                            // Check-out Location Row (Red Color)
                            if (record.checkOutLat != null ||
                                (record.checkOutLocation.value.isNotEmpty &&
                                    record.checkOutLocation.value != "Location not available"))
                              _buildLocationRow(
                                title: 'Check-out',
                                timeStr: record.checkOutCapturedAtStr,
                                locationStr: record.checkOutLocation.value,
                                accuracy: record.checkOutAccuracy,
                                locationTextColor: const Color(0xFFB42F2F),
                              ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Pill Widget helper (.pill)
  Widget _buildPill({
    required Color color,
    required IconData icon,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 13),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Time Block helper (.t)
  Widget _buildTimeBlock({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String? value,
    String? fallback,
  }) {
    final bool hasValue = value != null && value.isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 16,
          color: hasValue ? iconColor : secondaryTextColor,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: secondaryTextColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (hasValue)
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: primaryDarkBlue,
                  ),
                )
              else
                Text(
                  fallback ?? 'Not recorded',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    color: secondaryTextColor,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // Location Details Row helper (.lr)
  Widget _buildLocationRow({
    required String title,
    required String? timeStr,
    required String locationStr,
    required double? accuracy,
    required Color locationTextColor,
  }) {
    final headerText = title + (timeStr != null && timeStr.isNotEmpty ? ' · $timeStr' : '');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 16,
            color: locationTextColor,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headerText,
                  style: const TextStyle(
                    fontSize: 11,
                    color: secondaryTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  locationStr,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: locationTextColor,
                  ),
                ),
              ],
            ),
          ),
          if (accuracy != null) ...[
            const SizedBox(width: 6),
            _buildPill(
              color: accuracy <= 100 ? const Color(0xFF16A34A) : const Color(0xFFF59E0B),
              icon: Icons.gps_fixed_rounded,
              text: '±${accuracy.round()} m',
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(String statusRaw) {
    final status = statusRaw.toUpperCase();
    switch (status) {
      case 'CHECKED_IN':
      case 'PRESENT':
        return const Color(0xFF16A34A);
      case 'CHECKED_OUT':
        return const Color(0xFF4F46E5);
      case 'MISSING_PUNCH':
        return const Color(0xFFF59E0B);
      case 'ABSENT':
        return const Color(0xFFB42F2F);
      case 'LEAVE':
        return const Color(0xFF1F55C4);
      case 'LATE':
        return const Color(0xFF8A5D00);
      case 'HALF_DAY':
        return const Color(0xFFD97706);
      case 'WEEKLY_OFF':
        return const Color(0xADF82349);
      default:
        return const Color(0xFF6B7090);
    }
  }

  String _getStatusLabel(String statusRaw) {
    final status = statusRaw.toUpperCase();
    switch (status) {
      case 'CHECKED_IN':
        return 'Checked In';
      case 'CHECKED_OUT':
        return 'Checked Out';
      case 'MISSING_PUNCH':
        return 'Missing Punch';
      case 'PRESENT':
        return 'Present';
      case 'ABSENT':
        return 'Absent';
      case 'LEAVE':
        return 'Leave';
      case 'LATE':
        return 'Late';
      case 'HALF_DAY':
        return 'Half Day';
      case 'WEEKLY_OFF':
        return 'Weekly Off';
      case 'PENDING':
        return 'Pending';
      default:
        return statusRaw.isNotEmpty
            ? '${statusRaw[0].toUpperCase()}${statusRaw.substring(1).toLowerCase()}'
            : 'Unknown';
    }
  }

  IconData _getStatusIcon(String statusRaw) {
    final status = statusRaw.toUpperCase();
    switch (status) {
      case 'CHECKED_IN':
      case 'PRESENT':
        return Icons.login_rounded;
      case 'CHECKED_OUT':
        return Icons.logout_rounded;
      case 'MISSING_PUNCH':
        return Icons.warning_amber_rounded;
      case 'ABSENT':
        return Icons.cancel_outlined;
      case 'LEAVE':
        return Icons.event_busy_rounded;
      case 'LATE':
        return Icons.access_time_rounded;
      case 'HALF_DAY':
        return Icons.timelapse_rounded;
      case 'WEEKLY_OFF':
        return Icons.weekend_outlined;
      default:
        return Icons.info_outline_rounded;
    }
  }

  Widget _buildCalendarGrid(AttendanceCalendarViewModel viewModel) {
    final now = viewModel.currentMonth.value;
    final firstDay = DateTime(now.year, now.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);

    final firstWeekday = firstDay.weekday;

    List<Widget> gridItems = [];

    for (int i = 1; i < firstWeekday; i++) {
      gridItems.add(const SizedBox());
    }

    for (int i = 1; i <= daysInMonth; i++) {
      final date = DateTime(now.year, now.month, i);
      final isSelected = viewModel.selectedDate.value.year == date.year &&
          viewModel.selectedDate.value.month == date.month &&
          viewModel.selectedDate.value.day == date.day;

      final dayRecord = viewModel.getCalendarDayForDate(date);

      Color bgColor = Colors.transparent;
      Color dotColor = Colors.transparent;
      bool isWeeklyOff = false;

      if (dayRecord != null) {
        final status = dayRecord.dayStatus.toUpperCase();
        switch (status) {
          case 'PRESENT':
            bgColor = const Color(0xFFDFF4E9);
            dotColor = dayRecord.isLate ? const Color(0xFF8A5D00) : const Color(0xFF15774A);
            break;
          case 'ABSENT':
            bgColor = const Color(0xFFFBE3E3);
            dotColor = const Color(0xADF82349);
            break;
          case 'LEAVE':
            bgColor = primaryLightBlue;
            dotColor = const Color(0xFF1F55C4);
            break;
          case 'LATE':
            bgColor = const Color(0xFFFFF4D6);
            dotColor = const Color(0xFF8A5D00);
            break;
          case 'HALF_DAY':
            bgColor = const Color(0xFFFFF4D6);
            dotColor = const Color(0xFFD97706);
            break;
          case 'WEEKLY_OFF':
            isWeeklyOff = true;
            bgColor = const Color(0xADF82349);
            dotColor = Colors.white;
            break;
          case 'MISSING_PUNCH':
            bgColor = const Color(0xFFFFF4D6);
            dotColor = const Color(0xFFD97706);
            break;
          case 'PENDING':
            bgColor = const Color(0xFFF3F4F6);
            dotColor = const Color(0xFF9CA3AF);
            break;
          default:
            if (date.weekday == 6 || date.weekday == 7) {
              isWeeklyOff = true;
              bgColor = const Color(0xADF82349);
              dotColor = Colors.white;
            } else {
              bgColor = const Color(0xFFDFF4E9);
              dotColor = const Color(0xFF15774A);
            }
        }
      } else {
        if (date.weekday == 6 || date.weekday == 7) {
          isWeeklyOff = true;
          bgColor = const Color(0xADF82349);
          dotColor = Colors.white;
        } else {
          bgColor = Colors.transparent;
          dotColor = Colors.transparent;
        }
      }

      gridItems.add(
        GestureDetector(
          onTap: () {
            viewModel.selectDate(date);
          },
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
              border: isSelected ? Border.all(color: primaryBlue, width: 2) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$i',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: (isSelected || isWeeklyOff) ? FontWeight.bold : FontWeight.w500,
                    color: isWeeklyOff
                        ? Colors.white
                        : ((date.weekday == 6 || date.weekday == 7) ? secondaryTextColor : primaryDarkBlue),
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: gridItems,
    );
  }
}

class AttendanceCalendarSkeleton extends StatelessWidget {
  const AttendanceCalendarSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        height: 220,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (i) => const SkeletonBox(width: 32, height: 16)),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(28, (i) => const SkeletonBox(borderRadius: 8)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SelectedDayStatusSkeletonContent extends StatelessWidget {
  const SelectedDayStatusSkeletonContent({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 140, height: 16),
                  SizedBox(height: 6),
                  SkeletonBox(width: 100, height: 12),
                ],
              ),
              SkeletonBox(width: 80, height: 24, borderRadius: 99),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFEEF0F5), height: 1),
          const SizedBox(height: 12),
          Row(
            children: const [
              Expanded(
                child: Row(
                  children: [
                    SkeletonBox(width: 16, height: 16, borderRadius: 4),
                    SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 45, height: 10),
                        SizedBox(height: 4),
                        SkeletonBox(width: 65, height: 14),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    SkeletonBox(width: 16, height: 16, borderRadius: 4),
                    SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 45, height: 10),
                        SizedBox(height: 4),
                        SkeletonBox(width: 65, height: 14),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const SkeletonBox(width: double.infinity, height: 38, borderRadius: 10),
        ],
      ),
    );
  }
}

class RecentHistorySkeletonList extends StatelessWidget {
  final int itemCount;
  const RecentHistorySkeletonList({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE6E8F0)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Calendar Badge Skeleton
                const SkeletonBox(width: 52, height: 64, borderRadius: 12),
                const SizedBox(width: 12),
                // Card Main Body Skeleton
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Pill & Chevron row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          SkeletonBox(width: 85, height: 22, borderRadius: 99),
                          SkeletonBox(width: 18, height: 18, borderRadius: 99),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Times Row: In & Out blocks
                      Row(
                        children: const [
                          Expanded(
                            child: Row(
                              children: [
                                SkeletonBox(width: 16, height: 16, borderRadius: 4),
                                SizedBox(width: 6),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SkeletonBox(width: 30, height: 10),
                                    SizedBox(height: 4),
                                    SkeletonBox(width: 60, height: 13),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                SkeletonBox(width: 16, height: 16, borderRadius: 4),
                                SizedBox(width: 6),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SkeletonBox(width: 30, height: 10),
                                    SizedBox(height: 4),
                                    SkeletonBox(width: 60, height: 13),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Worked duration pill skeleton
                      const SkeletonBox(width: 110, height: 22, borderRadius: 99),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
