import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'attendance_calendar_viewmodel.dart';
import '../../routes/route_names.dart';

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
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          _buildStatCard('16', 'Present', const Color(0xFF15774A)),
                          const SizedBox(width: 6),
                          _buildStatCard('1', 'Absent', const Color(0xFFB42F2F)),
                          const SizedBox(width: 6),
                          _buildStatCard('1', 'Leave', const Color(0xFF1F55C4)),
                          const SizedBox(width: 6),
                          _buildStatCard('2', 'Late', const Color(0xFF8A5D00)),
                          const SizedBox(width: 6),
                          _buildStatCard('1', 'Half', const Color(0xFFD97706)),
                        ],
                      ),
                    ),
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
                          // Calendar Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Obx(() => Text(
                                DateFormat('MMMM yyyy').format(viewModel.currentMonth.value),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: primaryDarkBlue,
                                ),
                              )),
                              Container(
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
                              ),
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
                          Obx(() => _buildCalendarGrid(viewModel)),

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

                    const SizedBox(height: 16),

                    // Recent History Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Obx(() => Text(
                            'Recent history (${viewModel.recentHistoryCount.value})',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: primaryDarkBlue,
                            ),
                          )),
                          GestureDetector(
                            onTap: () {
                              Get.toNamed(RoutesName.attendance_regularization_view);
                            },
                            child: const Text(
                              'Regularize',
                              style: TextStyle(
                                color: primaryBlue,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Recent History List
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Obx(() {
                        if (viewModel.isLoading.value && viewModel.recentHistoryList.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(color: primaryBlue),
                            ),
                          );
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
                            final record = displayList[index];

                            DateTime dateObj = DateTime.now();
                            try {
                              dateObj = DateFormat('dd/MM/yyyy').parse(record.businessDate);
                            } catch (e) {
                              try {
                                dateObj = DateTime.parse(record.businessDate);
                              } catch (_) {}
                            }

                            final dateStr = DateFormat('dd').format(dateObj);
                            final monthStr = DateFormat('MMM').format(dateObj).toUpperCase();

                            String timeStr = '';
                            if (record.checkInAt != null && record.checkInAt!.isNotEmpty) {
                              timeStr += record.checkInAt!;
                            }
                            if (record.checkOutAt != null && record.checkOutAt!.isNotEmpty) {
                              timeStr += ' - ${record.checkOutAt!}';
                            }

                            Color statusColor = const Color(0xFF15774A);
                            final statusLower = record.status.toLowerCase();
                            if (statusLower == 'absent') {
                              statusColor = const Color(0xFFB42F2F);
                            } else if (statusLower == 'late') {
                              statusColor = const Color(0xFF8A5D00);
                            } else if (statusLower == 'leave') {
                              statusColor = const Color(0xFF1F55C4);
                            } else if (statusLower == 'half day') {
                              statusColor = const Color(0xFFD97706);
                            }

                            return _buildHistoryItem(
                              date: dateStr,
                              month: monthStr,
                              status: record.status.isNotEmpty
                                  ? '${record.status[0].toUpperCase()}${record.status.substring(1).toLowerCase()}'
                                  : 'Unknown',
                              statusColor: statusColor,
                              time: timeStr,
                            );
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

  // --- 1. Top Screen Header Bar ---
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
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

  Widget _buildHistoryItem({
    required String date,
    required String month,
    required String status,
    required Color statusColor,
    required String time,
  }) {
    return GestureDetector(
      onTap: () {
        Get.toNamed(RoutesName.attendance_regularization_view);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cardBorderColor),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(106, 63, 214, 0.04),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Column(
              children: [
                Text(
                  date,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: primaryDarkBlue),
                ),
                Text(
                  month,
                  style: const TextStyle(color: secondaryTextColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: primaryDarkBlue),
                  ),
                  if (time.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      time,
                      style: const TextStyle(color: secondaryTextColor, fontSize: 11.5),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                status,
                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: secondaryTextColor, size: 20),
          ],
        ),
      ),
    );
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

      Color bgColor = Colors.transparent;
      Color dotColor = Colors.transparent;

      if (i % 7 == 0 || i % 7 == 6) {
        bgColor = const Color(0xFFF3F4F6);
        dotColor = secondaryTextColor;
      } else if (i == 1 || i == 17) {
        bgColor = const Color(0xFFFBE3E3);
        dotColor = const Color(0xFFB42F2F);
      } else if (i == 3 || i == 9 || i == 19) {
        bgColor = const Color(0xFFFFF4D6);
        dotColor = const Color(0xFF8A5D00);
      } else if (i == 11) {
        bgColor = primaryLightBlue;
        dotColor = primaryBlue;
      } else {
        bgColor = const Color(0xFFDFF4E9);
        dotColor = const Color(0xFF15774A);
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
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: (i % 7 == 0 || i % 7 == 6) ? secondaryTextColor : primaryDarkBlue,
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
