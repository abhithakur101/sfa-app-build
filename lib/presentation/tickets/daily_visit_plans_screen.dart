import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../data/models/daily_visit_report_models.dart';
import 'visit_plans_viewmodel.dart';

class DailyVisitPlansScreen extends StatelessWidget {
  const DailyVisitPlansScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<VisitPlansViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Screen Header Bar
            _buildTopHeader(viewModel),

            // 2. Tab Bar Selector (Summary, Customer Details, Comparison)
            _buildTabBar(viewModel),

            // 3. Date Filter Bar & Range Validation Banner
            _buildDateFilterBar(context, viewModel),

            // 4. Main Tab Body Content
            Expanded(
              child: Obx(() {
                if (viewModel.dateValidationError.value.isNotEmpty) {
                  return _buildValidationErrorWidget(viewModel.dateValidationError.value);
                }

                switch (viewModel.activeTabIndex.value) {
                  case 0:
                    return _buildSummaryTab(viewModel);
                  case 1:
                    return _buildCustomerListTab(viewModel);
                  case 2:
                    return _buildComparisonTab(context, viewModel);
                  default:
                    return _buildSummaryTab(viewModel);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Screen Header Bar ---
  Widget _buildTopHeader(VisitPlansViewModel viewModel) {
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
                  'Daily Visit Reports',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Plan and manage customer visits & view analytics',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => viewModel.fetchAllData(),
            icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
            tooltip: 'Refresh Data',
          ),
        ],
      ),
    );
  }

  // --- 2. Tab Bar Selector ---
  Widget _buildTabBar(VisitPlansViewModel viewModel) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Obx(
          () => Row(
            children: [
              Expanded(
                child: _buildTabButton(
                  'Summary',
                  viewModel.activeTabIndex.value == 0,
                  () => viewModel.activeTabIndex.value = 0,
                ),
              ),
              Expanded(
                child: _buildTabButton(
                  'Customers',
                  viewModel.activeTabIndex.value == 1,
                  () => viewModel.activeTabIndex.value = 1,
                ),
              ),
              Expanded(
                child: _buildTabButton(
                  'Comparison',
                  viewModel.activeTabIndex.value == 2,
                  () => viewModel.activeTabIndex.value = 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? primaryDarkBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : secondaryTextColor,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              fontSize: 12.5,
            ),
          ),
        ),
      ),
    );
  }

  // --- 3. Date Filter Bar ---
  Widget _buildDateFilterBar(BuildContext context, VisitPlansViewModel viewModel) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Center(
                  child: Obx(() => _buildFilterChip(
                        'Week',
                        viewModel.selectedFilterType.value == DateFilterType.week,
                        () => viewModel.setFilterType(DateFilterType.week),
                      )),
                ),
              ),
              Expanded(
                child: Center(
                  child: Obx(() => _buildFilterChip(
                        'Month',
                        viewModel.selectedFilterType.value == DateFilterType.month,
                        () => viewModel.setFilterType(DateFilterType.month),
                      )),
                ),
              ),
              Expanded(
                child: Center(
                  child: Obx(() => _buildFilterChip(
                        'Custom Range',
                        viewModel.selectedFilterType.value == DateFilterType.custom,
                        () async {
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                            initialDateRange: DateTimeRange(
                              start: viewModel.customFromDate.value ?? DateTime.now().subtract(const Duration(days: 7)),
                              end: viewModel.customToDate.value ?? DateTime.now(),
                            ),
                          );
                          if (picked != null) {
                            viewModel.setFilterType(
                              DateFilterType.custom,
                              customFrom: picked.start,
                              customTo: picked.end,
                            );
                          }
                        },
                      )),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Obx(() {
            if (viewModel.activeFromDateStr.value.isNotEmpty) {
              final formattedFrom = DateTimeUtils.formatDisplayDate(viewModel.activeFromDateStr.value);
              final formattedTo = DateTimeUtils.formatDisplayDate(viewModel.activeToDateStr.value);
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 13, color: primaryBlue),
                  const SizedBox(width: 5),
                  Text(
                    '$formattedFrom  to  $formattedTo',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: primaryDarkBlue,
                    ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? primaryBlue : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primaryBlue : cardBorderColor,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isSelected ? Colors.white : secondaryTextColor,
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildValidationErrorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFCA5A5)),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.red, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  error,
                  style: const TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TAB 0: SUMMARY DASHBOARD
  // ==========================================
  Widget _buildSummaryTab(VisitPlansViewModel viewModel) {
    return Obx(() {
      if (viewModel.isLoadingSummary.value) {
        return _buildSummaryTabSkeleton();
      }

      if (viewModel.summaryError.value.isNotEmpty) {
        return _buildErrorState(
          viewModel.summaryError.value,
          () => viewModel.fetchSummaryData(),
        );
      }

      final data = viewModel.summaryData.value;
      if (data == null) {
        return _buildEmptyState('No Data Available', 'No visit summary records found for this period.');
      }

      return ListView(
        padding: const EdgeInsets.all(14),
        physics: const BouncingScrollPhysics(),
        children: [
          // 1. KPI Grid Section
          _buildSectionHeader('Key Performance Indicators'),
          const SizedBox(height: 8),
          _buildKpiGrid(data.totals, viewModel),

          const SizedBox(height: 20),

          // 2. Customer Type Summary Section
          _buildSectionHeader('Summary By Customer Type'),
          const SizedBox(height: 8),
          _buildCustomerTypeSummary(data.byCustomerType, viewModel),

          const SizedBox(height: 20),

          // 3. Day-wise Visit Summary Section
          _buildSectionHeader('Day-wise Visit Summary'),
          const SizedBox(height: 8),
          _buildDayWiseSummary(data.days),

          const SizedBox(height: 20),
        ],
      );
    });
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: primaryDarkBlue,
      ),
    );
  }

  Widget _buildKpiGrid(DailyVisitTotals totals, VisitPlansViewModel viewModel) {
    final perfStr = totals.performancePercent != null
        ? '${totals.performancePercent!.toStringAsFixed(1)}%'
        : 'N/A';

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildKpiCard(
          title: 'Planned',
          value: '${totals.planned}',
          subtitle: 'Scheduled visits',
          icon: Icons.calendar_month_rounded,
          color: primaryBlue,
          onTap: () => viewModel.navigateToCustomerDetails(classification: 'PLANNED', status: 'ALL'),
        ),
        _buildKpiCard(
          title: 'Visited',
          value: '${totals.completed}',
          subtitle: 'Completed visits',
          icon: Icons.check_circle_rounded,
          color: const Color(0xFF059669),
          onTap: () => viewModel.navigateToCustomerDetails(status: 'COMPLETED'),
        ),
        _buildKpiCard(
          title: 'Missed',
          value: '${totals.missed}',
          subtitle: 'Unvisited / Overdue',
          icon: Icons.cancel_rounded,
          color: const Color(0xFFDC2626),
          onTap: () => viewModel.navigateToCustomerDetails(status: 'MISSED'),
        ),
        _buildKpiCard(
          title: 'Unplanned',
          value: '${totals.unplanned}',
          subtitle: 'Ad-hoc visits',
          icon: Icons.alt_route_rounded,
          color: const Color(0xFFD97706),
          onTap: () => viewModel.navigateToCustomerDetails(classification: 'UNPLANNED'),
        ),
        _buildKpiCard(
          title: 'Performance',
          value: perfStr,
          subtitle: 'Target achievement',
          icon: Icons.speed_rounded,
          color: const Color(0xFF7C3AED),
          onTap: null,
        ),
        _buildKpiCard(
          title: 'Total Actual Visited',
          value: '${totals.totalActualVisited}',
          subtitle: 'Planned + Unplanned',
          icon: Icons.location_on_rounded,
          color: const Color(0xFF0284C7),
          onTap: null,
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cardBorderColor),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.03),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: secondaryTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: color),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 10,
                          color: secondaryTextColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onTap != null)
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10,
                        color: color,
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Responsive Customer Type Summary Section (prevents horizontal overflow)
  Widget _buildCustomerTypeSummary(
      List<CustomerTypeSummary> list, VisitPlansViewModel viewModel) {
    if (list.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorderColor),
        ),
        child: const Text(
          'No customer type breakdown data available.',
          style: TextStyle(fontSize: 12, color: secondaryTextColor),
        ),
      );
    }

    return Column(
      children: list.map((item) {
        return GestureDetector(
          onTap: () => viewModel.navigateToCustomerDetails(
            customerType: item.customerTypeCode,
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _buildCustomerTypeBadge(item.customerTypeCode, item.customerTypeLabel),
                        const SizedBox(width: 8),
                        Text(
                          item.customerTypeLabel,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                            color: primaryDarkBlue,
                          ),
                        ),
                      ],
                    ),
                    const Icon(Icons.chevron_right_rounded, color: secondaryTextColor, size: 20),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildCountBadge('Plan', '${item.planned}', primaryBlue),
                    _buildCountBadge('Visited', '${item.completed}', const Color(0xFF059669)),
                    _buildCountBadge('Missed', '${item.missed}', const Color(0xFFDC2626)),
                    _buildCountBadge('Unplanned', '${item.unplanned}', const Color(0xFFD97706)),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCountBadge(String label, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildDayWiseSummary(List<DayVisitSummary> days) {
    if (days.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorderColor),
        ),
        child: const Text(
          'No daily breakdown records found for this date range.',
          style: TextStyle(fontSize: 12, color: secondaryTextColor),
        ),
      );
    }

    return Column(
      children: days.map((day) {
        final perfStr = day.performancePercent != null
            ? '${day.performancePercent!.toStringAsFixed(0)}%'
            : 'N/A';

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_outlined, size: 16, color: primaryBlue),
                      const SizedBox(width: 6),
                      Text(
                        DateTimeUtils.formatDisplayDate(day.date),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: primaryDarkBlue,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: day.isClosed ? const Color(0xFFF3F4F6) : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: day.isClosed ? Colors.grey.shade300 : const Color(0xFFA7F3D0),
                      ),
                    ),
                    child: Text(
                      day.isClosed ? 'Closed' : 'Open',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: day.isClosed ? secondaryTextColor : const Color(0xFF047857),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _buildDayMetricCol('Planned', '${day.planned}', primaryBlue)),
                  Expanded(child: _buildDayMetricCol('Visited', '${day.completed}', const Color(0xFF059669))),
                  Expanded(child: _buildDayMetricCol('Missed', '${day.missed}', const Color(0xFFDC2626))),
                  Expanded(child: _buildDayMetricCol('Unplanned', '${day.unplanned}', const Color(0xFFD97706))),
                  Expanded(child: _buildDayMetricCol('Actual', '${day.totalActualVisited}', const Color(0xFF0284C7))),
                  Expanded(child: _buildDayMetricCol('Perf %', perfStr, const Color(0xFF7C3AED))),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDayMetricCol(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 1: CUSTOMER DRILL-DOWN LIST
  // ==========================================
  Widget _buildCustomerListTab(VisitPlansViewModel viewModel) {
    return Column(
      children: [
        // Filter Chips Row
        _buildCustomerFilterChips(viewModel),

        // Customer Cards List
        Expanded(
          child: Obx(() {
            if (viewModel.isLoadingCustomers.value && viewModel.customerList.isEmpty) {
              return _buildCustomerListSkeleton();
            }

            if (viewModel.customersError.value.isNotEmpty) {
              return _buildErrorState(
                viewModel.customersError.value,
                () => viewModel.fetchCustomersData(isRefresh: true),
              );
            }

            if (viewModel.customerList.isEmpty) {
              return _buildEmptyState(
                'No Customers Found',
                'No customer records match the selected date range and filter criteria.',
              );
            }

            return NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification scrollInfo) {
                if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200) {
                  viewModel.fetchCustomersData(isRefresh: false);
                }
                return false;
              },
              child: RefreshIndicator(
                onRefresh: () => viewModel.fetchCustomersData(isRefresh: true),
                color: primaryBlue,
                child: ListView.builder(
                  padding: const EdgeInsets.all(14),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: viewModel.customerList.length +
                      (viewModel.isLoadingMoreCustomers.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == viewModel.customerList.length) {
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

                    final customer = viewModel.customerList[index];
                    return _buildCustomerItemCard(customer, viewModel);
                  },
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCustomerFilterChips(VisitPlansViewModel viewModel) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Classification Dropdown Filter
            Obx(() => _buildDropdownFilter(
                  label: 'Classification',
                  value: viewModel.selectedClassification.value,
                  items: const {
                    'ALL': 'All Classification',
                    'PLANNED': 'Planned',
                    'UNPLANNED': 'Unplanned',
                  },
                  onChanged: (val) => viewModel.updateClassificationFilter(val!),
                )),
            const SizedBox(width: 8),

            // Status Dropdown Filter
            Obx(() => _buildDropdownFilter(
                  label: 'Status',
                  value: viewModel.selectedStatus.value,
                  items: const {
                    'ALL': 'All Status',
                    'COMPLETED': 'Completed',
                    'MISSED': 'Missed',
                    'IN_PROGRESS': 'In Progress',
                    'PLANNED': 'Planned',
                  },
                  onChanged: (val) => viewModel.updateStatusFilter(val!),
                )),
            const SizedBox(width: 8),

            // Customer Type Dropdown Filter
            Obx(() => _buildDropdownFilter(
                  label: 'Type',
                  value: viewModel.selectedCustomerType.value,
                  items: const {
                    'ALL': 'All Types',
                    'DISTRIBUTOR': 'Distributor',
                    'RETAILER': 'Retailer',
                    'MECHANIC': 'Mechanic',
                    'OTHER': 'Other',
                  },
                  onChanged: (val) => viewModel.updateCustomerTypeFilter(val!),
                )),
            const SizedBox(width: 8),

            // Reset Filters Button
            Obx(() {
              final isFiltered = viewModel.selectedClassification.value != 'ALL' ||
                  viewModel.selectedStatus.value != 'ALL' ||
                  viewModel.selectedCustomerType.value != 'ALL';
              if (!isFiltered) return const SizedBox.shrink();
              return GestureDetector(
                onTap: () => viewModel.resetCustomerFilters(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.close_rounded, size: 14, color: Colors.red),
                      SizedBox(width: 4),
                      Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required String value,
    required Map<String, String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final isSelected = value != 'ALL';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? primaryLightBlue : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected ? primaryBlue : cardBorderColor,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? primaryBlue : secondaryTextColor,
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: isSelected ? primaryBlue : secondaryTextColor,
          ),
          onChanged: onChanged,
          items: items.entries.map((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCustomerItemCard(DailyVisitCustomerItem customer, VisitPlansViewModel viewModel) {
    final checkInStr = viewModel.formatUtcToIst(customer.checkInTime);
    final checkOutStr = viewModel.formatUtcToIst(customer.checkOutTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Customer Name & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    customer.customerName,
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
                _buildStatusBadge(customer.visitStatus),
              ],
            ),
            const SizedBox(height: 6),

            // Code, Classification & Customer Type Badges
            Row(
              children: [
                _buildCustomerTypeBadge(customer.customerTypeCode, customer.customerTypeLabel),
                const SizedBox(width: 6),
                _buildClassificationBadge(customer.classification),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Code: ${customer.customerCode}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: secondaryTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Divider(color: Color(0xFFF3F4F6), height: 16),

            // Date & Check-in / Check-out Times
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.login_rounded, size: 14, color: Color(0xFF059669)),
                      const SizedBox(width: 4),
                      Text(
                        'In: $checkInStr',
                        style: const TextStyle(fontSize: 11.5, color: primaryDarkBlue),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.logout_rounded, size: 14, color: Color(0xFFDC2626)),
                      const SizedBox(width: 4),
                      Text(
                        'Out: $checkOutStr',
                        style: const TextStyle(fontSize: 11.5, color: primaryDarkBlue),
                      ),
                    ],
                  ),
                ),
                Text(
                  DateTimeUtils.formatDisplayDate(customer.date),
                  style: const TextStyle(fontSize: 11, color: secondaryTextColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;
    switch (status.toUpperCase()) {
      case 'COMPLETED':
      case 'VISITED':
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF047857);
        break;
      case 'MISSED':
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFFDC2626);
        break;
      case 'IN_PROGRESS':
        bg = const Color(0xFFEFF6FF);
        fg = const Color(0xFF1D4ED8);
        break;
      case 'PLANNED':
      default:
        bg = const Color(0xFFF3F4F6);
        fg = const Color(0xFF4B5563);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildClassificationBadge(String classification) {
    final isUnplanned = classification.toUpperCase() == 'UNPLANNED';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isUnplanned ? const Color(0xFFFFFBEB) : const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        classification,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isUnplanned ? const Color(0xFFB45309) : const Color(0xFF4338CA),
        ),
      ),
    );
  }

  // ==========================================
  // TAB 2: PERFORMANCE COMPARISON
  // ==========================================
  Widget _buildComparisonTab(BuildContext context, VisitPlansViewModel viewModel) {
    return Column(
      children: [
        // Mode Toggle & Anchor Date Selector (ALWAYS VISIBLE ABOVE CONDITIONAL RENDERING)
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Obx(() => _buildFilterChip(
                        'Week vs Week',
                        viewModel.compareMode.value == 'WEEK',
                        () => viewModel.setCompareMode('WEEK'),
                      )),
                  const SizedBox(width: 8),
                  Obx(() => _buildFilterChip(
                        'Month vs Month',
                        viewModel.compareMode.value == 'MONTH',
                        () => viewModel.setCompareMode('MONTH'),
                      )),
                ],
              ),
              IconButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: viewModel.comparisonAnchorDate.value,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    viewModel.setComparisonAnchorDate(picked);
                  }
                },
                icon: const Icon(Icons.event_rounded, color: primaryBlue),
                tooltip: 'Select Anchor Date',
              ),
            ],
          ),
        ),

        // Conditional Body
        Expanded(
          child: Obx(() {
            if (viewModel.isLoadingComparison.value) {
              return _buildComparisonTabSkeleton();
            }

            if (viewModel.comparisonError.value.isNotEmpty) {
              return _buildErrorState(
                viewModel.comparisonError.value,
                () => viewModel.fetchComparisonData(),
              );
            }

            final data = viewModel.comparisonData.value;
            if (data == null) {
              return _buildEmptyState('No Comparison Data', 'No comparison data found for the selected period.');
            }

            return ListView(
              padding: const EdgeInsets.all(14),
              physics: const BouncingScrollPhysics(),
              children: [
                // Changes / Difference Cards Section
                _buildSectionHeader('Period Performance Changes'),
                const SizedBox(height: 8),
                _buildChangesCard(data.changes),

                const SizedBox(height: 20),

                // Side by side Comparison Section
                _buildSectionHeader('Current vs Previous Period'),
                const SizedBox(height: 8),
                _buildComparisonSideBySide(data),

                const SizedBox(height: 20),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildChangesCard(DailyVisitComparisonChanges changes) {
    final perfDiff = changes.performancePoints;
    final perfDiffStr = perfDiff != null
        ? '${perfDiff >= 0 ? '+' : ''}${perfDiff.toStringAsFixed(1)}%'
        : 'N/A';

    return Container(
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
        children: [
          Row(
            children: [
              Expanded(child: _buildMetricChangeItem('Planned', changes.planned, primaryBlue)),
              Expanded(child: _buildMetricChangeItem('Completed', changes.completed, const Color(0xFF059669))),
              Expanded(child: _buildMetricChangeItem('Missed', changes.missed, const Color(0xFFDC2626))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildMetricChangeItem('Unplanned', changes.unplanned, const Color(0xFFD97706))),
              Expanded(child: _buildMetricChangeItem('Actual Visited', changes.totalActualVisited, const Color(0xFF0284C7))),
              Expanded(child: _buildMetricStatItem('Perf Diff (% pts)', perfDiffStr, const Color(0xFF7C3AED))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChangeItem(String label, ComparisonMetricChange change, Color color) {
    final absStr = change.absolute != null ? '${change.absolute! >= 0 ? '+' : ''}${change.absolute}' : '-';
    final pctStr = change.percent != null ? '(${change.percent! >= 0 ? '+' : ''}${change.percent!.toStringAsFixed(1)}%)' : '';

    return Column(
      children: [
        Text(
          '$absStr $pctStr'.trim(),
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10.5,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10.5,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonSideBySide(DailyVisitComparisonData data) {
    final curPeriodStr = (data.currentPeriod.from.isNotEmpty && data.currentPeriod.to.isNotEmpty)
        ? '${DateTimeUtils.formatDisplayDate(data.currentPeriod.from)} to ${DateTimeUtils.formatDisplayDate(data.currentPeriod.to)}'
        : 'Current Period';
    final prevPeriodStr = (data.previousPeriod.from.isNotEmpty && data.previousPeriod.to.isNotEmpty)
        ? '${DateTimeUtils.formatDisplayDate(data.previousPeriod.from)} to ${DateTimeUtils.formatDisplayDate(data.previousPeriod.to)}'
        : 'Previous Period';

    final current = data.current;
    final previous = data.previous;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        children: [
          // Table Header displaying exact date ranges directly from API payload
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Metric',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: primaryDarkBlue),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Current',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: primaryBlue),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Previous',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: secondaryTextColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Expanded(flex: 3, child: SizedBox()),
                    Expanded(
                      flex: 3,
                      child: Text(
                        curPeriodStr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10, color: primaryBlue, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        prevPeriodStr,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10, color: secondaryTextColor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: cardBorderColor),
          _buildComparisonRow('Planned Visits', '${current.planned}', '${previous.planned}'),
          _buildComparisonRow('Visited (Completed)', '${current.completed}', '${previous.completed}'),
          _buildComparisonRow('Missed Visits', '${current.missed}', '${previous.missed}'),
          _buildComparisonRow('Unplanned Visits', '${current.unplanned}', '${previous.unplanned}'),
          _buildComparisonRow('Total Actual Visited', '${current.totalActualVisited}', '${previous.totalActualVisited}'),
          _buildComparisonRow(
            'Performance %',
            current.performancePercent != null ? '${current.performancePercent!.toStringAsFixed(1)}%' : 'N/A',
            previous.performancePercent != null ? '${previous.performancePercent!.toStringAsFixed(1)}%' : 'N/A',
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String metric, String currentVal, String previousVal, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              metric,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                color: primaryDarkBlue,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              currentVal,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: primaryBlue,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              previousVal,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w400,
                color: secondaryTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Common UI Components ---
  Widget _buildEmptyState(String title, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.assessment_outlined,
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
                'Unable to Load Data',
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

  Widget _buildCustomerTypeBadge(String code, String label) {
    Color bg;
    Color fg;
    switch (code.toUpperCase()) {
      case 'DISTRIBUTOR':
        bg = const Color(0xFFF3E8FF);
        fg = const Color(0xFF7E22CE);
        break;
      case 'MECHANIC':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        break;
      case 'RETAILER':
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
        break;
      default:
        bg = const Color(0xFFF3F4F6);
        fg = const Color(0xFF4B5563);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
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

  // ==========================================
  // SHIMMER SKELETON LAYOUTS
  // ==========================================
  Widget _buildSummaryTabSkeleton() {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const SkeletonBox(width: 160, height: 16),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: List.generate(
              6,
              (_) => const SkeletonBox(height: 90, borderRadius: 14),
            ),
          ),
          const SizedBox(height: 20),
          const SkeletonBox(width: 180, height: 16),
          const SizedBox(height: 10),
          Column(
            children: List.generate(
              3,
              (_) => const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: SkeletonBox(height: 76, borderRadius: 14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SkeletonBox(width: 170, height: 16),
          const SizedBox(height: 10),
          Column(
            children: List.generate(
              3,
              (_) => const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: SkeletonBox(height: 82, borderRadius: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerListSkeleton() {
    return AppShimmer(
      child: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: 5,
        itemBuilder: (context, index) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: SkeletonBox(height: 106, borderRadius: 14),
          );
        },
      ),
    );
  }

  Widget _buildComparisonTabSkeleton() {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const SkeletonBox(width: 200, height: 32, borderRadius: 12),
          const SizedBox(height: 16),
          const SkeletonBox(width: 180, height: 16),
          const SizedBox(height: 10),
          const SkeletonBox(height: 84, borderRadius: 14),
          const SizedBox(height: 20),
          const SkeletonBox(width: 190, height: 16),
          const SizedBox(height: 10),
          const SkeletonBox(height: 220, borderRadius: 14),
        ],
      ),
    );
  }
}
