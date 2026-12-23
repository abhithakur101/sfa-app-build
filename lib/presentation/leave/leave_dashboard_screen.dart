import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/utils/hero_tags.dart';
import '../../core/widgets/app_hero.dart';
import '../../core/widgets/app_shimmer.dart';
import 'leave_dashboard_viewmodel.dart';
import '../../data/models/leave_models.dart';

class LeaveDashboardScreen extends StatelessWidget {
  const LeaveDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<LeaveDashboardViewModel>();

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Leave',
              style: TextStyle(
                color: Color(0xFF14162E),
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: -0.2,
              ),
            ),
            Text(
              DateFormat('dd MMMM yyyy').format(DateTime.now()),
              style: const TextStyle(color: Color(0xFF6B6F8D), fontSize: 11.5),
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (viewModel.isLoading.value && viewModel.balance.value == null && viewModel.history.isEmpty) {
          return const LeaveDashboardSkeleton();
        }

        return RefreshIndicator(
          onRefresh: () => viewModel.fetchData(),
          color: const Color(0xFF4F46C8),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1040),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final bool isDesktop = constraints.maxWidth >= 860;

                    if (isDesktop) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 340,
                            child: _buildHeroCard(context, viewModel),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildHistorySection(context, viewModel),
                          ),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroCard(context, viewModel),
                        const SizedBox(height: 12),
                        _buildHistorySection(context, viewModel),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Hero Balance Card (Contains Only Available Balance & Apply Leave)
  // ---------------------------------------------------------------------------
  Widget _buildHeroCard(BuildContext context, LeaveDashboardViewModel viewModel) {
    final bal = viewModel.balance.value;
    final totalAvail = bal?.totalAvailable ?? 0.0;
    final totalAvailStr = totalAvail % 1 == 0
        ? totalAvail.toInt().toString()
        : totalAvail.toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Available balance',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      totalAvailStr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                        letterSpacing: -1.0,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'days',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: () => viewModel.goToApplyLeave(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF3F38B5),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              elevation: 0,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.add, size: 15, color: Color(0xFF3F38B5)),
            label: const Text(
              'Apply leave',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF3F38B5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Leave History Section
  // ---------------------------------------------------------------------------
  Widget _buildHistorySection(BuildContext context, LeaveDashboardViewModel viewModel) {
    return Obx(() {
      final filteredItems = viewModel.filteredHistory;
      final bool isHistoryLoading = viewModel.isHistoryLoading.value;
      final String currentFilter = viewModel.selectedFilter.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                'Leave history',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF14162E),
                  letterSpacing: -0.1,
                ),
              ),
              Text(
                '${viewModel.allCount} requests',
                style: const TextStyle(
                  color: Color(0xFF6B6F8D),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Filter Tabs Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterTab(
                  label: 'All (${viewModel.allCount})',
                  key: 'all',
                  currentFilter: currentFilter,
                  onSelect: (k) => viewModel.setFilter(k),
                ),
                const SizedBox(width: 6),
                _buildFilterTab(
                  label: 'Pending (${viewModel.pendingCount})',
                  key: 'pending',
                  currentFilter: currentFilter,
                  onSelect: (k) => viewModel.setFilter(k),
                ),
                const SizedBox(width: 6),
                _buildFilterTab(
                  label: 'Approved (${viewModel.approvedCount})',
                  key: 'approved',
                  currentFilter: currentFilter,
                  onSelect: (k) => viewModel.setFilter(k),
                ),
                const SizedBox(width: 6),
                _buildFilterTab(
                  label: 'Rejected (${viewModel.rejectedCount})',
                  key: 'rejected',
                  currentFilter: currentFilter,
                  onSelect: (k) => viewModel.setFilter(k),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Loader / History List / Empty State
          if (isHistoryLoading) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E8F2)),
              ),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF4F46C8),
                  ),
                ),
              ),
            ),
          ] else if (filteredItems.isEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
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
                ],
              ),
              child: Center(
                child: Text(
                  'No $currentFilter requests.',
                  style: const TextStyle(
                    color: Color(0xFF6B6F8D),
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ] else ...[
            _buildGroupedHistoryList(filteredItems, viewModel),
          ],
        ],
      );
    });
  }

  Widget _buildFilterTab({
    required String label,
    required String key,
    required String currentFilter,
    required ValueChanged<String> onSelect,
  }) {
    final bool isSelected = currentFilter.toLowerCase() == key.toLowerCase();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onSelect(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFECEBFF) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: isSelected
              ? Border.all(color: const Color(0xFF4F46C8), width: 1.5)
              : Border.all(color: const Color(0xFFE6E8F2)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF4F46C8) : const Color(0xFF6B6F8D),
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Grouped History List by Month
  // ---------------------------------------------------------------------------
  Widget _buildGroupedHistoryList(
    List<LeaveRequestData> items,
    LeaveDashboardViewModel viewModel,
  ) {
    final Map<String, List<LeaveRequestData>> grouped = {};
    for (var item in items) {
      final dt = _parseDate(item.fromDate);
      final monthKey = dt != null
          ? DateFormat('MMMM yyyy').format(dt)
          : 'Other';
      grouped.putIfAbsent(monthKey, () => []).add(item);
    }

    final List<Widget> children = [];

    grouped.forEach((monthHeader, monthItems) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6, left: 4),
          child: Text(
            monthHeader,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4F46C8), // Blue theme colour
            ),
          ),
        ),
      );

      children.add(
        Container(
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
          clipBehavior: Clip.antiAlias,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: monthItems.length,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              thickness: 1,
              color: Color(0xFFE6E8F2),
            ),
            itemBuilder: (context, index) {
              final item = monthItems[index];
              return _buildHistoryRow(item, viewModel);
            },
          ),
        ),
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  // ---------------------------------------------------------------------------
  // History Row Item with Custom Calendar Date Tile
  // ---------------------------------------------------------------------------
  Widget _buildHistoryRow(LeaveRequestData item, LeaveDashboardViewModel viewModel) {
    final dt = _parseDate(item.fromDate);
    final monthAbbr = dt != null ? DateFormat('MMM').format(dt).toUpperCase() : 'N/A';
    final dayNum = dt != null ? dt.day.toString() : '0';
    final weekdayStr = dt != null ? DateFormat('EEE').format(dt) : '';

    final statusUpper = item.status.trim().toUpperCase();
    Color dateBandColor = const Color(0xFF4F46C8);
    Color chipColor = const Color(0xFF0F7A4D);
    Color chipBg = const Color(0xFFDCF6E8);
    String statusLabel = 'Approved';

    if (statusUpper == 'PENDING' || statusUpper == 'SUBMITTED' || statusUpper == 'APPLIED') {
      dateBandColor = const Color(0xFFD97706);
      chipColor = const Color(0xFFB45309);
      chipBg = const Color(0xFFFFF1DC);
      statusLabel = 'Pending';
    } else if (statusUpper == 'REJECTED' || statusUpper == 'REJECT' || statusUpper == 'DECLINED') {
      dateBandColor = const Color(0xFFC9344A);
      chipColor = const Color(0xFFB42335);
      chipBg = const Color(0xFFFDE4E7);
      statusLabel = 'Rejected';
    } else if (statusUpper == 'CANCELLED') {
      dateBandColor = const Color(0xFF7C3AED);
      chipColor = const Color(0xFF6B21A8);
      chipBg = const Color(0xFFF3E8FF);
      statusLabel = 'Cancelled';
    } else if (statusUpper == 'APPROVED' || statusUpper == 'ACCEPT' || statusUpper == 'ACCEPTED') {
      dateBandColor = const Color(0xFF168A5A);
      chipColor = const Color(0xFF0F7A4D);
      chipBg = const Color(0xFFDCF6E8);
      statusLabel = 'Approved';
    } else {
      statusLabel = item.status;
    }

    final String dateRangeStr = _formatDateRange(item);
    final String refStr = item.clientReference != null && item.clientReference!.isNotEmpty
        ? ' · #${item.clientReference}'
        : (item.uuid.isNotEmpty ? ' · #${item.uuid.length > 8 ? item.uuid.substring(0, 8) : item.uuid}' : '');

    return AppHero(
      tag: HeroTags.leaveCard(item.uuid),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => viewModel.goToRequestDetails(item),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
            children: [
              // Calendar date tile (.date)
              Container(
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE6E8F2)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(20, 22, 46, 0.05),
                      blurRadius: 2,
                      offset: Offset(0, 1),
                    ),
                  ],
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
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      dayNum,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        height: 1.15,
                        color: Color(0xFF14162E),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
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
              const SizedBox(width: 10),

              // Info (.info)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.leaveTypeName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: Color(0xFF14162E),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$dateRangeStr$refStr',
                      style: const TextStyle(
                        color: Color(0xFF6B6F8D),
                        fontSize: 11.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Chip (.chip)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: chipColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(width: 2),

              // Chevron icon
              const Icon(
                Icons.chevron_right,
                size: 16,
                color: Color(0xFF6B6F8D),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  // ---------------------------------------------------------------------------
  // Date Helpers
  // ---------------------------------------------------------------------------
  DateTime? _parseDate(String dateStr) {
    if (dateStr.isEmpty) return null;
    try {
      return DateTime.tryParse(dateStr);
    } catch (_) {
      return null;
    }
  }

  String _formatDateRange(LeaveRequestData item) {
    final startDt = _parseDate(item.fromDate);
    final endDt = _parseDate(item.toDate);

    if (startDt == null) return item.fromDate;

    if (endDt == null || item.toDate == item.fromDate || item.toDate.isEmpty) {
      return DateFormat('dd MMM yyyy').format(startDt);
    }

    if (startDt.month == endDt.month && startDt.year == endDt.year) {
      return '${DateFormat('dd').format(startDt)}–${DateFormat('dd MMM yyyy').format(endDt)}';
    }

    return '${DateFormat('dd MMM').format(startDt)} – ${DateFormat('dd MMM yyyy').format(endDt)}';
  }
}

class LeaveDashboardSkeleton extends StatelessWidget {
  const LeaveDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            Row(
              children: const [
                Expanded(child: SkeletonBox(height: 100, borderRadius: 16)),
                SizedBox(width: 8),
                Expanded(child: SkeletonBox(height: 100, borderRadius: 16)),
                SizedBox(width: 8),
                Expanded(child: SkeletonBox(height: 100, borderRadius: 16)),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              children: List.generate(4, (index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE6E8F2)),
                  ),
                  child: Row(
                    children: [
                      const SkeletonBox(width: 48, height: 48, borderRadius: 12),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            SkeletonBox(width: 140, height: 14),
                            SizedBox(height: 6),
                            SkeletonBox(width: 100, height: 12),
                          ],
                        ),
                      ),
                      const SkeletonBox(width: 60, height: 20, borderRadius: 999),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
