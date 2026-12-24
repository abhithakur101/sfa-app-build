import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/widgets/app_shimmer.dart';
import 'attendance_viewmodel.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../data/datasource/remote/attendance_api_service.dart';

// Attendance List Screen - New Design Integration
class AttendanceListScreen extends StatefulWidget {
  const AttendanceListScreen({super.key});

  @override
  State<AttendanceListScreen> createState() => _AttendanceListScreenState();
}

class _AttendanceListScreenState extends State<AttendanceListScreen> {
  late final AttendanceViewModel viewModel;
  final ScrollController _scrollController = ScrollController();

  static const Color primaryBlue = Color(0xFF4A4FB5);
  static const Color primaryDarkBlue = Color(0xFF14163A);
  static const Color secondaryTextColor = Color(0xFF6B7090);
  static const Color cardBorderColor = Color(0xFFE4E6F2);
  static const Color pageBgColor = Color(0xFFEEF0F8);

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AttendanceViewModel>()) {
      viewModel = Get.find<AttendanceViewModel>();
    } else {
      final apiService = AttendanceApiService();
      final repository = AttendanceRepositoryImpl(apiService);
      viewModel = Get.put(AttendanceViewModel(repository));
    }
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      viewModel.fetchHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Header Bar
            _buildTopHeader(),

            // 2. Main Content Body
            Expanded(
              child: Column(
                children: [
                  // Section title row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        const Text(
                          'Recent history',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: primaryDarkBlue,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Obx(
                          () => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: cardBorderColor,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${viewModel.totalElements.value}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: secondaryTextColor,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),

                  // History List
                  Expanded(
                    child: Obx(() {
                      if (viewModel.isLoading.value && viewModel.attendanceRecords.isEmpty) {
                        return const AttendanceHistorySkeletonList();
                      }

                      if (viewModel.errorMessage.value.isNotEmpty &&
                          viewModel.attendanceRecords.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  viewModel.errorMessage.value,
                                  style: const TextStyle(color: Colors.red),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: () => viewModel.fetchHistory(isRefresh: true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryBlue,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (viewModel.attendanceRecords.isEmpty) {
                        return const Center(
                          child: Text(
                            'No attendance records found',
                            style: TextStyle(fontSize: 15, color: secondaryTextColor),
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () => viewModel.fetchHistory(isRefresh: true),
                        color: primaryBlue,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          physics: const BouncingScrollPhysics(),
                          itemCount: viewModel.attendanceRecords.length +
                              (viewModel.hasMoreData ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == viewModel.attendanceRecords.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12.0),
                                child: AppShimmer(
                                  child: SkeletonBox(height: 70, borderRadius: 14),
                                ),
                              );
                            }
                            final record = viewModel.attendanceRecords[index];
                            return _buildCardItem(record);
                          },
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Header Bar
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
                Text(
                  DateFormat('MMMM yyyy').format(DateTime.now()),
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Attendance History Card
  Widget _buildCardItem(AttendanceRecord record) {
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

                      // Expandable Location Details (.loc)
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

  // Helpers for status colors, labels & icons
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
        return const Color(0xFF991B1B);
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
}

class AttendanceHistorySkeletonList extends StatelessWidget {
  const AttendanceHistorySkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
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
                const SkeletonBox(width: 52, height: 64, borderRadius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          SkeletonBox(width: 85, height: 22, borderRadius: 99),
                          SkeletonBox(width: 18, height: 18, borderRadius: 99),
                        ],
                      ),
                      const SizedBox(height: 10),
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
