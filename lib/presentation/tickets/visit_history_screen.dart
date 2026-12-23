import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/widgets/app_shimmer.dart';
import 'visit_history_viewmodel.dart';

class VisitHistoryScreen extends StatelessWidget {
  const VisitHistoryScreen({super.key});

  // HTML Reference Exact Colors & Custom Accents
  static const Color pageBgColor = Color(0xFFF2F2F8);
  static const Color surfaceColor = Colors.white;
  static const Color inkColor = Color(0xFF14163D);
  static const Color mutedColor = Color(0xFF5D6482);
  static const Color lineColor = Color(0xFFE3E5F0);
  static const Color brandColor = Color(0xFF4F56B8);
  static const Color brandDarkColor = Color(0xFF14143D);
  static const Color tintColor = Color(0xFFEEF2FF);

  static const Color okColor = Color(0xFF14804A);
  static const Color okBgColor = Color(0xFFE3F6EC);
  static const Color warnColor = Color(0xFFB25E09);
  static const Color warnBorderColor = Color(0xFFE39A45);
  static const Color warnBgColor = Color(0xFFFFF0DC);

  // Attractive Icon Colors & Background Tiles
  static const Color locationIconColor = Color(0xFFE11D48); // Rose Red
  static const Color locationIconBg = Color(0xFFFFF1F2); // Light Rose

  static const Color dateIconColor = Color(0xFF2563EB); // Vibrant Blue
  static const Color dateIconBg = Color(0xFFEFF6FF); // Light Blue

  static const Color checkInIconColor = Color(0xFF16A34A); // Emerald Green
  static const Color checkInIconBg = Color(0xFFF0FDF4); // Light Green

  static const Color checkOutIconColor = Color(0xFFD97706); // Amber Orange
  static const Color checkOutIconBg = Color(0xFFFFFBEB); // Light Amber

  static const Color durationIconColor = Color(0xFF7C3AED); // Purple
  static const Color durationIconBg = Color(0xFFF5F3FF); // Light Purple

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<VisitHistoryViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Obx(() {
          if (viewModel.isDetailOpen.value && viewModel.selectedVisit.value != null) {
            return _buildDetailScreen(context, viewModel, viewModel.selectedVisit.value!);
          }

          return Column(
            children: [
              // 1. Top Screen Header Bar
              _buildTopHeader(),

              // 2. Date Filter Bar
              _buildFilterBar(context, viewModel),

              // 3. Date / Month Filter Expandable Panel
              _buildFilterPanel(context, viewModel),

              // 4. Stats Row (Visits, With Order, Order Value)
              _buildStatsRow(viewModel),

              // 5. Filter Chips Row (All, With Order, Without Order)
              _buildFilterChipsRow(viewModel),

              // 6. Main Body Content (Loading / Error / Empty / Data)
              Expanded(
                child: _buildMainBody(viewModel),
              ),
            ],
          );
        }),
      ),
    );
  }

  // --- 1. Top Screen Header Bar ---
  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [brandDarkColor, Color(0xFF5159BB)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: Colors.white,
              size: 28,
            ),
            onPressed: () => Get.back(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Visit History',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Past outlet visit logs and history',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Date Filter Bar ---
  Widget _buildFilterBar(BuildContext context, VisitHistoryViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: const BoxDecoration(
        color: surfaceColor,
        border: Border(bottom: BorderSide(color: lineColor, width: 1)),
      ),
      child: Row(
        children: [
          // Previous Step Button
          _buildSquareButton(
            icon: Icons.chevron_left_rounded,
            onTap: viewModel.previousStep,
          ),
          const SizedBox(width: 6),

          // Date / Month Selector Field
          Expanded(
            child: GestureDetector(
              onTap: viewModel.togglePanel,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: lineColor, width: 1.2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: brandColor,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Obx(
                        () => Text(
                          viewModel.dateText,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: inkColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Clear Filter Button
          Obx(
            () => _buildSquareButton(
              icon: Icons.close_rounded,
              onTap: viewModel.filterMode.value != 'none' ? viewModel.clearFilter : null,
              isDisabled: viewModel.filterMode.value == 'none',
            ),
          ),
          const SizedBox(width: 6),

          // Next Step Button
          _buildSquareButton(
            icon: Icons.chevron_right_rounded,
            onTap: viewModel.nextStep,
          ),
        ],
      ),
    );
  }

  // Square Icon Button
  Widget _buildSquareButton({
    required IconData icon,
    VoidCallback? onTap,
    bool isDisabled = false,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDisabled ? tintColor.withValues(alpha: 0.5) : tintColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Icon(
            icon,
            color: isDisabled ? brandColor.withValues(alpha: 0.35) : brandColor,
            size: 18,
          ),
        ),
      ),
    );
  }

  // --- 3. Date / Month Filter Panel ---
  Widget _buildFilterPanel(BuildContext context, VisitHistoryViewModel viewModel) {
    return Obx(() {
      if (!viewModel.isPanelOpen.value) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: const BoxDecoration(
          color: surfaceColor,
          border: Border(bottom: BorderSide(color: lineColor, width: 1)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Mode Toggle: Date vs Month
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: tintColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      _buildSegmentButton(
                        label: 'Date',
                        isSelected: viewModel.filterMode.value != 'month',
                        onTap: () => viewModel.setFilterMode('date'),
                      ),
                      _buildSegmentButton(
                        label: 'Month',
                        isSelected: viewModel.filterMode.value == 'month',
                        onTap: () => viewModel.setFilterMode('month'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Picker Action Button
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: inkColor,
                      side: const BorderSide(color: lineColor, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    icon: const Icon(Icons.edit_calendar_outlined, size: 16, color: brandColor),
                    label: Text(
                      viewModel.filterMode.value == 'month' ? 'Pick Month' : 'Pick Date',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    onPressed: () async {
                      if (viewModel.filterMode.value == 'month') {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2101),
                          initialDatePickerMode: DatePickerMode.year,
                        );
                        if (picked != null) {
                          viewModel.selectMonth(picked);
                        }
                      } else {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: viewModel.selectedDate.value ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2101),
                        );
                        if (picked != null) {
                          viewModel.selectDate(picked);
                        }
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),

                // Show All Text Button
                TextButton(
                  onPressed: viewModel.clearFilter,
                  style: TextButton.styleFrom(
                    foregroundColor: brandColor,
                    textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  child: const Text('Show all'),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSegmentButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? brandColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : mutedColor,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // --- 4. Main Body Content ---
  Widget _buildMainBody(VisitHistoryViewModel viewModel) {
    if (viewModel.isLoading.value) {
      return const VisitHistorySkeletonList();
    }

    if (viewModel.hasError.value) {
      return _buildErrorState(viewModel);
    }

    final filteredList = viewModel.filteredVisits;

    if (filteredList.isEmpty) {
      return _buildEmptyState(viewModel);
    }

    final visibleList = viewModel.visibleVisits;

    // Group visits by Date
    final Map<String, List<VisitItemModel>> groupedVisits = {};
    for (var visit in visibleList) {
      groupedVisits.putIfAbsent(visit.date, () => []).add(visit);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Visit Cards Grouped by Date
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: groupedVisits.entries.map((entry) {
                final dateKey = entry.key;
                final items = entry.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Day Label
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 6, left: 2),
                      child: Text(
                        _formatDayLabel(dateKey),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: mutedColor,
                        ),
                      ),
                    ),

                    // Visit Cards
                    ...items.map((visit) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildVisitCard(visit, viewModel),
                        )),
                  ],
                );
              }).toList(),
            ),
          ),

          // Load More Button
          if (viewModel.hasMoreVisits)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: brandColor,
                    side: const BorderSide(color: brandColor, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                  ),
                  onPressed: viewModel.loadMore,
                  child: Text(
                    'Load more (${viewModel.remainingVisitsCount})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- Summary Stats Row (Center-Aligned & Prominent Order Value) ---
  Widget _buildStatsRow(VisitHistoryViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
      child: Row(
        children: [
          Expanded(
            child: _buildStatBox(
              value: '${viewModel.totalVisitsCount}',
              label: 'Visits',
              valueColor: brandColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatBox(
              value: '${viewModel.withOrderCount}',
              label: 'With order',
              valueColor: okColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatBox(
              value: viewModel.formattedTotalOrderValue,
              label: 'Order value',
              valueColor: okColor,
              isProminent: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox({
    required String value,
    required String label,
    Color valueColor = inkColor,
    bool isProminent = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isProminent ? okColor.withValues(alpha: 0.3) : lineColor),
        boxShadow: [
          BoxShadow(
            color: inkColor.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isProminent ? 16 : 15,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: mutedColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // --- Filter Chips Row ---
  Widget _buildFilterChipsRow(VisitHistoryViewModel viewModel) {
    final chips = [
      {'key': 'all', 'label': 'All'},
      {'key': 'o', 'label': 'With Order'},
      {'key': 'n', 'label': 'Without Order'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Row(
        children: chips.map((c) {
          final isSelected = viewModel.selectedChip.value == c['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Text(c['label']!),
              selected: isSelected,
              onSelected: (_) => viewModel.selectChip(c['key']!),
              selectedColor: brandColor,
              backgroundColor: surfaceColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : mutedColor,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected ? brandColor : lineColor,
                  width: 1.5,
                ),
              ),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            ),
          );
        }).toList(),
      ),
    );
  }

  // --- Visit Card Widget (Enhanced Design & Attractive Colored Icons) ---
  Widget _buildVisitCard(VisitItemModel visit, VisitHistoryViewModel viewModel) {
    final hasOrder = visit.hasOrder;
    final leftColor = hasOrder ? okColor : warnBorderColor;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lineColor),
        boxShadow: [
          BoxShadow(
            color: inkColor.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: leftColor, width: 4)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => viewModel.openDetail(visit),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Section
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: Outlet Name + Badge
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                visit.outlet,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: inkColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: hasOrder ? okBgColor : warnBgColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                hasOrder ? 'Visited with Order' : 'Visited Without Order',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: hasOrder ? okColor : warnColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        // Meta Row: Code, Tag, Planned/Unplanned
                        Wrap(
                          spacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              visit.code,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                                color: inkColor,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: tintColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                visit.type,
                                style: const TextStyle(
                                  color: brandColor,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                visit.planned ? 'Planned' : 'Unplanned',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: mutedColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        // Address Row with Attractive Colored Location Icon Tile
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: locationIconBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                size: 13,
                                color: locationIconColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                visit.addr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: mutedColor,
                                  fontWeight: FontWeight.w400,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Times Row (4 Grid Items with Colored Tile Icons)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: lineColor, width: 1)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildTimeCol(
                            icon: Icons.calendar_today_rounded,
                            iconColor: dateIconColor,
                            iconBgColor: dateIconBg,
                            label: 'Date',
                            value: visit.shortFormattedDate,
                          ),
                        ),
                        Expanded(
                          child: _buildTimeCol(
                            icon: Icons.login_rounded,
                            iconColor: checkInIconColor,
                            iconBgColor: checkInIconBg,
                            label: 'In',
                            value: visit.formattedInTime,
                          ),
                        ),
                        Expanded(
                          child: _buildTimeCol(
                            icon: Icons.logout_rounded,
                            iconColor: checkOutIconColor,
                            iconBgColor: checkOutIconBg,
                            label: 'Out',
                            value: visit.formattedOutTime,
                          ),
                        ),
                        Expanded(
                          child: _buildTimeCol(
                            icon: Icons.timer_outlined,
                            iconColor: durationIconColor,
                            iconBgColor: durationIconBg,
                            label: 'Time',
                            value: visit.formattedDuration,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Order Summary Banner (IF Visited with Order)
                  if (hasOrder && visit.order != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: const BoxDecoration(
                        color: okBgColor,
                        border: Border(top: BorderSide(color: Color(0xFFC7F0D8), width: 1)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              size: 16,
                              color: okColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  visit.order!.no,
                                  style: const TextStyle(
                                    color: okColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.5,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${visit.order!.status} · ${visit.order!.items} items',
                                  style: const TextStyle(
                                    color: mutedColor,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _formatMoney(visit.order!.amount),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: okColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeCol({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: iconBgColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 13, color: iconColor),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: mutedColor,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: inkColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Visit Details Screen / View ---
  Widget _buildDetailScreen(
    BuildContext context,
    VisitHistoryViewModel viewModel,
    VisitItemModel visit,
  ) {
    final hasOrder = visit.hasOrder;

    return Column(
      children: [
        // Detail Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [brandDarkColor, Color(0xFF5159BB)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                icon: const Icon(
                  Icons.chevron_left_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: viewModel.closeDetail,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Visit Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      visit.code,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Detail Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Outlet Banner Card
                Container(
                  margin: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: lineColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              visit.outlet,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: inkColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: hasOrder ? okBgColor : warnBgColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              hasOrder ? 'Visited with Order' : 'Visited Without Order',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: hasOrder ? okColor : warnColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            visit.code,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                              color: inkColor,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                            decoration: BoxDecoration(
                              color: tintColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              visit.type,
                              style: const TextStyle(
                                color: brandColor,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            visit.planned ? 'Planned visit' : 'Unplanned visit',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: locationIconBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              size: 13,
                              color: locationIconColor,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              visit.addr,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: mutedColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Visit Card
                _buildDetailSectionCard(
                  title: 'Visit',
                  children: [
                    _buildDetailRow('Visit date', visit.formattedDate),
                    _buildDetailRow('Check-in', visit.formattedInTime),
                    _buildDetailRow('Check-out', visit.formattedOutTime),
                    _buildDetailRow('Duration', visit.formattedDuration),
                    _buildDetailRow('Visit type', visit.planned ? 'Planned' : 'Unplanned'),
                  ],
                ),

                // Outlet Card
                _buildDetailSectionCard(
                  title: 'Outlet',
                  children: [
                    _buildDetailRow('Outlet name', visit.outlet),
                    _buildDetailRow('Customer code', visit.code),
                    _buildDetailRow('Customer type', visit.type),
                    _buildDetailRow('Address', visit.addr),
                  ],
                ),

                // Order Card
                _buildDetailSectionCard(
                  title: 'Order',
                  children: [
                    if (hasOrder && visit.order != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(top: 4, bottom: 8),
                        decoration: BoxDecoration(
                          color: okBgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Order amount',
                                  style: TextStyle(
                                    color: mutedColor,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatMoney(visit.order!.amount),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: okColor,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.shopping_bag_outlined,
                              size: 28,
                              color: okColor,
                            ),
                          ],
                        ),
                      ),
                      _buildDetailRow('Order number', visit.order!.no),
                      _buildDetailRow('Order status', visit.order!.status),
                      _buildDetailRow('Items', '${visit.order!.items}'),
                    ] else
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: warnBgColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'No order was placed during this visit. The visit was completed and recorded normally.',
                          style: TextStyle(
                            fontSize: 13,
                            color: warnColor,
                            height: 1.35,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: mutedColor,
            ),
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: lineColor, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: mutedColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: inkColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- States: Loading, Error, Empty ---
  Widget _buildErrorState(VisitHistoryViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              size: 56,
              color: mutedColor,
            ),
            const SizedBox(height: 12),
            const Text(
              'Could not load visits',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: inkColor,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Check your connection and try again.',
              style: TextStyle(fontSize: 14, color: mutedColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: brandColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              ),
              onPressed: viewModel.fetchVisits,
              child: const Text(
                'Retry',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(VisitHistoryViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.history_rounded,
              size: 56,
              color: mutedColor,
            ),
            const SizedBox(height: 12),
            const Text(
              'No Visits',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: inkColor,
              ),
            ),
            const SizedBox(height: 4),
            Obx(
              () => Text(
                viewModel.subText,
                style: const TextStyle(fontSize: 14, color: mutedColor),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Formatting Helpers ---
  static String _formatDayLabel(String dateString) {
    try {
      final dt = DateTime.parse('${dateString}T00:00:00');
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return dateString;
    }
  }

  static String _formatMoney(double n) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: n % 1 == 0 ? 0 : 2,
    );
    return formatter.format(n);
  }
}

class VisitHistorySkeletonList extends StatelessWidget {
  const VisitHistorySkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Date Header Skeleton
            const Padding(
              padding: EdgeInsets.only(top: 4, bottom: 8, left: 2),
              child: SkeletonBox(width: 100, height: 12),
            ),

            // Card Items
            ...List.generate(4, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE3E5F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Info Section
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              SkeletonBox(width: 140, height: 16),
                              SkeletonBox(width: 100, height: 22, borderRadius: 10),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: const [
                              SkeletonBox(width: 50, height: 14),
                              SizedBox(width: 6),
                              SkeletonBox(width: 55, height: 18, borderRadius: 6),
                              SizedBox(width: 6),
                              SkeletonBox(width: 60, height: 18, borderRadius: 6),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: const [
                              SkeletonBox(width: 22, height: 22, borderRadius: 6),
                              SizedBox(width: 6),
                              SkeletonBox(width: 180, height: 12),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Times Divider & Row
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: Color(0xFFE3E5F0))),
                      ),
                      child: Row(
                        children: List.generate(4, (i) {
                          return Expanded(
                            child: Row(
                              children: const [
                                SkeletonBox(width: 20, height: 20, borderRadius: 6),
                                SizedBox(width: 4),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SkeletonBox(width: 24, height: 10),
                                      SizedBox(height: 2),
                                      SkeletonBox(width: 36, height: 12),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),

                    // Order Banner Section Skeleton (for alternating cards)
                    if (index % 2 == 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF0FDF4),
                          border: Border(top: BorderSide(color: Color(0xFFC7F0D8))),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        child: Row(
                          children: const [
                            SkeletonBox(width: 28, height: 28, borderRadius: 8),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SkeletonBox(width: 100, height: 12),
                                  SizedBox(height: 4),
                                  SkeletonBox(width: 70, height: 10),
                                ],
                              ),
                            ),
                            SkeletonBox(width: 70, height: 18),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
