import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/app_haptics.dart';
import '../../core/widgets/app_scale_button.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../routes/route_names.dart';
import '../dashboard/dashboard_viewmodel.dart';
import 'tickets_viewmodel.dart';
import 'widgets/ticket_card.dart';
import 'widgets/empty_state_widget.dart';
import 'widgets/app_header_bar.dart';

class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  // Color constants matching Add Outlet screen & prototype redesign
  static const Color blueColor = Color(0xFF555ABC);
  static const Color blue50Color = Color(0xFFEFF6FF);
  static const Color blue100Color = Color(0xFF8B8ED3);
  static const Color inkColor = Color(0xFF17193F);
  static const Color slateColor = Color(0xFF6B6F93);
  static const Color lineColor = Color(0xFFDCDBEA);
  static const Color bgColor = Color(0xFFF4F3F9);

  void _handleBackNavigation(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (Get.isRegistered<DashboardViewModel>()) {
      Get.find<DashboardViewModel>().changeTabIndex(0);
    } else {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<TicketsViewModel>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackNavigation(context);
      },
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header (Reusable AppHeaderBar component)
              AppHeaderBar(
                title: 'Visit',
                onBackPressed: () => _handleBackNavigation(context),
                trailing: SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () => Get.toNamed(RoutesName.create_plan_view),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: blueColor,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      '＋ Create Plan',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Container(padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: blue50Color,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: blue100Color, width: 1),
                  ),
                  child: Obx(() => Row(
                      children: [
                        Expanded(
                          child: _buildSegTab(
                            title: 'Planned',
                            badge: '${viewModel.plannedTickets.length}/0 visited',
                            isSelected: viewModel.selectedTabIndex.value == 0,
                            onTap: () => viewModel.changeTab(0),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Expanded(child: _buildSegTab(
                            title: 'Unplanned',
                            badge: '${viewModel.unplannedTickets.length} customers',
                            isSelected: viewModel.selectedTabIndex.value == 1,
                            onTap: () => viewModel.changeTab(1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Search Bar & Filter Button (.sr)
              Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: lineColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: slateColor, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child:TextField(
                                controller: viewModel.searchController,
                                onChanged: viewModel.onSearchQueryChanged,
                                style: const TextStyle(fontSize: 14.5, color: inkColor),
                                decoration: const InputDecoration(
                                  hintText: 'Search by name, city or owner',
                                  hintStyle: TextStyle(color: slateColor, fontSize: 14.5),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            Obx(() => viewModel.searchQuery.value.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 20, color: slateColor),
                                    onPressed: viewModel.clearSearch,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  )
                                : const SizedBox.shrink()),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Obx(() {
                      final hasActiveType = viewModel.selectedCustomerType.value != 'All';
                      final hasActiveSearchBy = viewModel.selectedSearchBy.value != 'All';
                      final isFilterActive = hasActiveType || hasActiveSearchBy;

                      return InkWell(
                        onTap: () => _showFilterBottomSheet(context, viewModel),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isFilterActive ? blueColor : blue50Color,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                Icons.tune,
                                color: isFilterActive ? Colors.white : blueColor,
                                size: 20,
                              ),
                              if (isFilterActive)
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Colors.amber,
                                      shape: BoxShape.circle,
                                    ),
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

              // 4. Filter Chips Row (.chips)
              Obx(() => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    if (viewModel.selectedCustomerType.value != 'All') ...[
                      GestureDetector(
                        onTap: () => viewModel.resetCustomerTypeFilter(),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: blueColor,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Type: ${viewModel.activeCustomerTypeLabel}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    ],
                    ...viewModel.filterChips.map((chipLabel) {
                      final isSelected = viewModel.selectedChip.value == chipLabel;
                      return _buildNewFilterChip(
                        viewModel: viewModel,
                        label: chipLabel,
                        isSelected: isSelected,
                      );
                    }),
                  ],
                ),
              )),

              // 5. Section Header (.sec)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Business Partner',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: inkColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 3),

                  ],
                ),
              ),

              // 6. Content Cards List Area
              Expanded(
                child: Obx(() {
                  if (viewModel.isCheckingActiveVisit.value ||
                      viewModel.state.value == TicketsState.loading) {
                    return const TicketCardSkeletonList();
                  }

                  if (viewModel.state.value == TicketsState.error) {
                    final errText = viewModel.activeVisitErrorMessage.value ??
                        'Failed to load visit data';
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: Colors.redAccent,
                              size: 44,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              errText,
                              style: const TextStyle(
                                color: inkColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: viewModel.fetchTickets,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Retry'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: blueColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (viewModel.hasActiveVisit.value &&
                      viewModel.activeVisit.value != null) {
                    final active = viewModel.activeVisit.value!;
                    return Center(
                      child: Container(
                        margin: const EdgeInsets.all(20),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: lineColor),
                          boxShadow: [
                            BoxShadow(
                              color: blueColor.withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: blue50Color,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.storefront_rounded,
                                color: blueColor,
                                size: 36,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Active Visit In Progress',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: inkColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              active.customerName ?? 'Customer Visit',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: blueColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: () {
                                  viewModel.fetchTickets();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: blueColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Resume Visit',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final isPlannedTab = viewModel.selectedTabIndex.value == 0;
                  final tickets = isPlannedTab
                      ? viewModel.plannedTickets
                      : viewModel.unplannedTickets;

                  if (tickets.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: viewModel.fetchTickets,
                      color: blueColor,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 80),
                          EmptyStateWidget(
                            message: isPlannedTab
                                ? 'No planned visits for today'
                                : 'No unplanned customers found',
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: viewModel.fetchTickets,
                    color: blueColor,
                    child: ListView.builder(
                      controller: viewModel.scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: tickets.length + (viewModel.isLoadingMore.value ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == tickets.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.0),
                            child: AppShimmer(
                              child: SkeletonBox(height: 90, borderRadius: 16),
                            ),
                          );
                        }

                        final outlet = tickets[index];
                        final bool isPlanned = viewModel.selectedTabIndex.value == 0;
                        void onCheckIn() async {
                          if (isPlanned) {
                            final planId = outlet.planId?.trim();
                            if (planId == null || planId.isEmpty) {
                              Get.snackbar(
                                'Validation Error',
                                'Visit plan ID is missing for planned visit. Cannot proceed with check-in.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                              return;
                            }
                          }

                          final res = await Get.toNamed(
                            RoutesName.visit_check_in_view,
                            arguments: {
                              'outlet': outlet,
                              'visitType': isPlanned ? 'PLANNED' : 'UNPLANNED',
                              'visitPlanId': (isPlanned && outlet.planId != null && outlet.planId!.trim().isNotEmpty)
                                  ? outlet.planId!.trim()
                                  : null,
                            },
                          );
                          if (res == true) {
                            viewModel.fetchTickets();
                          }
                        }

                        return TicketCard(
                          outlet: tickets[index],
                          onCheckIn: onCheckIn,
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Segmented Control Tab Item Helper (Responsive & Overflow Free)
  Widget _buildSegTab({
    required String title,
    required String badge,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return AppScaleButton(
      hapticType: HapticType.selection,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? blueColor : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: blueColor.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : slateColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontSize: 13.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.22)
                    : blue100Color,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  color: isSelected ? Colors.white : blueColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Filter Chip Helper
  Widget _buildNewFilterChip({
    required TicketsViewModel viewModel,
    required String label,
    required bool isSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: AppScaleButton(
        hapticType: HapticType.selection,
        onTap: () => viewModel.selectChip(label),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? blueColor : blue50Color,
            borderRadius: BorderRadius.circular(18),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: blueColor.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : blueColor,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
        ),
      ),
    );
  }

  // --- Filter Bottom Sheet Modal ---
  void _showFilterBottomSheet(
      BuildContext context, TicketsViewModel viewModel) {
    final tempSearchBy = viewModel.selectedSearchBy.value.obs;
    final tempCustomerType = viewModel.selectedCustomerType.value.obs;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter Customers',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: inkColor,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    viewModel.resetAllFilters();
                    Get.back();
                  },
                  child: const Text(
                    'Reset All',
                    style: TextStyle(
                      color: blueColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(color: lineColor),
            const SizedBox(height: 12),

            // Section 1: Search By Field
            const Text(
              'SEARCH BY FIELD',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: slateColor,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildFilterChoiceChip('All', tempSearchBy.value == 'All',
                      () => tempSearchBy.value = 'All'),
                  _buildFilterChoiceChip('Name', tempSearchBy.value == 'Name',
                      () => tempSearchBy.value = 'Name'),
                  _buildFilterChoiceChip('City', tempSearchBy.value == 'City',
                      () => tempSearchBy.value = 'City'),
                  _buildFilterChoiceChip('Owner / Code', tempSearchBy.value == 'Owner',
                      () => tempSearchBy.value = 'Owner'),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Section 2: Customer Type
            const Text(
              'CUSTOMER TYPE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: slateColor,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildFilterChoiceChip('All', tempCustomerType.value == 'All',
                      () => tempCustomerType.value = 'All'),
                  _buildFilterChoiceChip(
                      'Retailer',
                      tempCustomerType.value == 'RETAILER',
                      () => tempCustomerType.value = 'RETAILER'),
                  _buildFilterChoiceChip(
                      'Distributor',
                      tempCustomerType.value == 'DISTRIBUTOR',
                      () => tempCustomerType.value = 'DISTRIBUTOR'),
                  _buildFilterChoiceChip(
                      'Mechanic',
                      tempCustomerType.value == 'MECHANIC',
                      () => tempCustomerType.value = 'MECHANIC'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Apply Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  viewModel.setSearchByFilter(tempSearchBy.value);
                  viewModel.setCustomerTypeFilter(tempCustomerType.value);
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: inkColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildFilterChoiceChip(
      String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? blueColor : blue50Color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? blueColor : lineColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : inkColor,
          ),
        ),
      ),
    );
  }
}

class TicketCardSkeletonList extends StatelessWidget {
  const TicketCardSkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E3F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonBox(width: 36, height: 36, borderRadius: 10),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          SkeletonBox(width: 150, height: 14),
                          SizedBox(height: 6),
                          SkeletonBox(width: 90, height: 12),
                          SizedBox(height: 6),
                          SkeletonBox(width: 120, height: 10),
                        ],
                      ),
                    ),
                    const SkeletonBox(width: 60, height: 20, borderRadius: 6),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    SkeletonBox(width: 84, height: 32, borderRadius: 10),
                    SkeletonBox(width: 104, height: 32, borderRadius: 10),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
