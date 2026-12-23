import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../data/models/expense_models.dart';
import 'expense_claim_viewmodel.dart';

class ExpenseClaimScreen extends StatelessWidget {
  const ExpenseClaimScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  // Status Colors
  static const Color pendingColor = Color(0xFFB45309);
  static const Color pendingBg = Color(0xFFFEF3C7);

  static const Color approvedColor = Color(0xFF15803D);
  static const Color approvedBg = Color(0xFFDCFCE7);

  static const Color rejectedColor = Color(0xFFB91C1C);
  static const Color rejectedBg = Color(0xFFFEE2E2);

  static const Color cancelledColor = Color(0xFF4B5563);
  static const Color cancelledBg = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<ExpenseClaimViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Screen Header Bar
            _buildTopHeader(context, viewModel),

            // 2. Tab Switcher (Local vs Outstation)
            _buildTabSwitcher(viewModel),

            // 3. Main Content Card Container
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    // Search & Date Filter Bar
                    _buildSearchBar(context, viewModel),
                    const SizedBox(height: 8),

                    // Status Filter Pills
                    _buildStatusPills(viewModel),
                    const SizedBox(height: 6),

                    // Claims List
                    Expanded(
                      child: Obx(() {
                        if (viewModel.isLoading.value) {
                          return const ExpenseClaimSkeletonList();
                        }

                        if (viewModel.isError.value && viewModel.claims.isEmpty) {
                          return _buildErrorState(viewModel);
                        }

                        final claims = viewModel.filteredClaims;
                        if (claims.isEmpty) {
                          return _buildEmptyState(viewModel);
                        }

                        return RefreshIndicator(
                          onRefresh: () => viewModel.fetchClaims(refresh: true),
                          color: primaryBlue,
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (ScrollNotification scrollInfo) {
                              if (scrollInfo.metrics.pixels >=
                                  scrollInfo.metrics.maxScrollExtent - 200) {
                                viewModel.fetchClaims(refresh: false);
                              }
                              return false;
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics()),
                              itemCount: claims.length +
                                  (viewModel.isLoadingMore.value ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == claims.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          color: primaryBlue, strokeWidth: 2),
                                    ),
                                  );
                                }
                                final claim = claims[index];
                                return _buildClaimCard(context, claim, viewModel);
                              },
                            ),
                          ),
                        );
                      }),
                    ),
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
  Widget _buildTopHeader(BuildContext context, ExpenseClaimViewModel viewModel) {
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
                  'Expense / Claim',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.5,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Track and submit travel expense',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => _showCreateClaimBottomSheet(context, viewModel),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text(
              'Create',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withAlpha(40),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Tab Switcher ---
  Widget _buildTabSwitcher(ExpenseClaimViewModel viewModel) {
    return Container(
      color: primaryDarkBlue,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      alignment: Alignment.center,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        padding: const EdgeInsets.all(3.5),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(25),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => viewModel.changeTab(0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: viewModel.selectedTab.value == 0
                          ? Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Local',
                      style: TextStyle(
                        color: viewModel.selectedTab.value == 0
                            ? primaryDarkBlue
                            : Colors.white70,
                        fontWeight: viewModel.selectedTab.value == 0
                            ? FontWeight.bold
                            : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => viewModel.changeTab(1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: viewModel.selectedTab.value == 1
                          ? Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Outstation',
                      style: TextStyle(
                        color: viewModel.selectedTab.value == 1
                            ? primaryDarkBlue
                            : Colors.white70,
                        fontWeight: viewModel.selectedTab.value == 1
                            ? FontWeight.bold
                            : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 3. Search Bar & Date Filter ---
  Widget _buildSearchBar(BuildContext context, ExpenseClaimViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardBorderColor),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, size: 20, color: primaryBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: (val) => viewModel.setSearchQuery(val),
                      style: const TextStyle(fontSize: 13, color: primaryDarkBlue),
                      decoration: const InputDecoration(
                        hintText: 'Search purpose, place or claim number',
                        hintStyle: TextStyle(fontSize: 12.5, color: secondaryTextColor),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  Obx(() {
                    if (viewModel.searchQuery.value.isNotEmpty) {
                      return GestureDetector(
                        onTap: () => viewModel.setSearchQuery(''),
                        child: const Icon(Icons.close_rounded,
                            size: 18, color: secondaryTextColor),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Obx(() {
            final hasDates = viewModel.fromDate.value != null;
            return InkWell(
              onTap: () => _showDateRangePicker(context, viewModel),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: hasDates ? primaryBlue.withAlpha(20) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: hasDates ? primaryBlue : cardBorderColor),
                ),
                child: Icon(
                  Icons.date_range_rounded,
                  color: hasDates ? primaryBlue : secondaryTextColor,
                  size: 20,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- 4. Status Filter Pills ---
  Widget _buildStatusPills(ExpenseClaimViewModel viewModel) {
    final statusList = ['All', 'Pending', 'Approved', 'Rejected', 'Cancelled'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      physics: const BouncingScrollPhysics(),
      child: Obx(
        () => Row(
          children: statusList.map((status) {
            final isSelected = viewModel.selectedStatusFilter.value == status;
            final count = viewModel.getStatusCount(status);
            final statusColor = _getStatusColor(status);

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => viewModel.setStatusFilter(status),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryDarkBlue : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? primaryDarkBlue : cardBorderColor,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (status != 'All') ...[
                        Icon(
                          _getStatusIconData(status),
                          size: 14,
                          color: isSelected ? Colors.white : statusColor,
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        '$status ($count)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF14163A),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // --- 5. Claim Card Layout ---
  Widget _buildClaimCard(
    BuildContext context,
    ExpenseClaimSummaryModel claim,
    ExpenseClaimViewModel viewModel,
  ) {
    final statusColor = _getStatusGroupColor(claim.statusGroup);
    final statusBg = _getStatusGroupBg(claim.statusGroup);
    final categorySummary = claim.title ?? (claim.expenseTypes.isNotEmpty ? claim.expenseTypes.join(', ') : 'Travel Claim');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(20, 22, 58, 0.05),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left Accent Status Bar
              Container(width: 5, color: statusColor),
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Category Summary & Status Badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  categorySummary,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF14163A),
                                    height: 1.25,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (claim.claimNumber.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    claim.claimNumber,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getStatusIconData(claim.statusGroup),
                                  size: 13,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  claim.statusLabel,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Row 1: Date Range Badge & Total Amount
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEF0FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 15,
                                  color: primaryBlue,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  claim.dateRange,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "₹${claim.totalAmount.toStringAsFixed(claim.totalAmount.truncateToDouble() == claim.totalAmount ? 0 : 2)}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryDarkBlue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Row 2: Location
                      if (claim.location != null && claim.location!.isNotEmpty) ...[
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: primaryBlue,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                claim.location!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF14163A),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],

                      // Row 3: Travel Purpose
                      Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            size: 16,
                            color: primaryBlue,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Purpose: ',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: secondaryTextColor,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              claim.travelPurpose,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF14163A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Divider(height: 1, color: cardBorderColor),
                      const SizedBox(height: 6),

                      // Footer Row: Documents Count & View Details
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.attach_file_rounded,
                                size: 16,
                                color: primaryBlue,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${claim.documentCount} ${claim.documentCount == 1 ? 'document' : 'documents'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: secondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () => _openClaimDetailBottomSheet(
                                context, claim.claimUuid, viewModel),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 2),
                              child: Row(
                                children: const [
                                  Text(
                                    'View Details',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: primaryBlue,
                                    ),
                                  ),
                                  SizedBox(width: 2),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 16,
                                    color: primaryBlue,
                                  ),
                                ],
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
          ),
        ),
      ),
    );
  }

  // --- 6. Claim Details Bottom Sheet ---
  void _openClaimDetailBottomSheet(
    BuildContext context,
    String claimUuid,
    ExpenseClaimViewModel viewModel,
  ) {
    viewModel.loadClaimDetail(claimUuid);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Obx(() {
          if (viewModel.isLoadingDetail.value) {
            return const SizedBox(
              height: 250,
              child: Center(
                child: CircularProgressIndicator(color: primaryBlue),
              ),
            );
          }

          final detail = viewModel.selectedClaimDetail.value;
          if (detail == null) {
            return const SizedBox(
              height: 200,
              child: Center(
                child: Text('Claim details could not be loaded.'),
              ),
            );
          }

          final statusColor = _getStatusGroupColor(detail.statusGroup);
          final statusBg = _getStatusGroupBg(detail.statusGroup);

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle Bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: cardBorderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Claim Number & Status Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            detail.claimNumber.isNotEmpty
                                ? detail.claimNumber
                                : 'Expense Claim',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14163A),
                            ),
                          ),
                          Text(
                            'Type: ${detail.claimType}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: secondaryTextColor,
                            ),
                          ),
                          if (detail.plan != null && detail.plan!.planReference != null && detail.plan!.planReference!.isNotEmpty)
                            Text(
                              'Plan Ref: ${detail.plan!.planReference}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: primaryBlue,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIconData(detail.statusGroup),
                            size: 14,
                            color: statusColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            detail.statusLabel,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Date Range & Total Amount Header Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF0FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: primaryBlue,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            detail.dateRange,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: primaryBlue,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        "₹${detail.totalAmount.toStringAsFixed(detail.totalAmount.truncateToDouble() == detail.totalAmount ? 0 : 2)}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryDarkBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Location & Purpose
                if (detail.location != null && detail.location!.isNotEmpty) ...[
                  _buildDetailLabel('Location'),
                  Text(
                    detail.location!,
                    style: const TextStyle(
                        fontSize: 13.5, color: Color(0xFF14163A)),
                  ),
                  const SizedBox(height: 12),
                ],

                _buildDetailLabel('Travel Purpose'),
                Text(
                  detail.travelPurpose,
                  style: const TextStyle(
                      fontSize: 13.5, color: Color(0xFF14163A)),
                ),
                const SizedBox(height: 14),

                // Expense Items List
                _buildDetailLabel('Expense Breakdown (${detail.items.length})'),
                const SizedBox(height: 4),
                ...detail.items.map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cardBorderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.categoryCode.replaceAll('_', ' '),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: primaryDarkBlue,
                              ),
                            ),
                            Text(
                              "₹${item.amount.toStringAsFixed(item.amount.truncateToDouble() == item.amount ? 0 : 2)}",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryBlue,
                              ),
                            ),
                          ],
                        ),
                        if (item.expenseDate != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Date: ${item.expenseDate}',
                            style: const TextStyle(
                                fontSize: 11.5, color: secondaryTextColor),
                          ),
                        ],
                        if (item.details.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: item.details.entries.map((e) {
                              return Text(
                                "${e.key}: ${e.value}",
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF4B5563),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 14),

                // Attached Documents
                _buildDetailLabel('Documents (${detail.documents.length})'),
                const SizedBox(height: 4),
                ...detail.documents.map((doc) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: cardBorderColor),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.insert_drive_file_outlined,
                            size: 18, color: primaryBlue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            doc.fileName,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF14163A),
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        InkWell(
                          onTap: () => _viewOrDownloadDocument(
                              context, detail.claimUuid, doc, viewModel),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            child: Text(
                              'View',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: primaryBlue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 14),

                // Approval Information
                if (detail.reportingManagerName != null ||
                    detail.pendingWith != null) ...[
                  _buildDetailLabel('Approval Information'),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: cardBorderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (detail.reportingManagerName != null)
                          Text('Reporting Manager: ${detail.reportingManagerName}',
                              style: const TextStyle(
                                  fontSize: 12, color: primaryDarkBlue)),
                        if (detail.managerApprovalStatus != null)
                          Text(
                              'Manager Status: ${detail.managerApprovalStatus}',
                              style: const TextStyle(
                                  fontSize: 12, color: primaryDarkBlue)),
                        if (detail.adminApprovalStatus != null)
                          Text('Admin Status: ${detail.adminApprovalStatus}',
                              style: const TextStyle(
                                  fontSize: 12, color: primaryDarkBlue)),
                        if (detail.pendingWith != null)
                          Text('Pending With: ${detail.pendingWith}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: pendingColor)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // Claim History Timeline
                if (detail.history.isNotEmpty) ...[
                  _buildDetailLabel('Claim History'),
                  const SizedBox(height: 4),
                  ...detail.history.map((h) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: cardBorderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(h.action,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDarkBlue)),
                              if (h.timestamp != null)
                                Text(h.timestamp!,
                                    style: const TextStyle(
                                        fontSize: 10,
                                        color: secondaryTextColor)),
                            ],
                          ),
                          if (h.actorName != null)
                            Text('By: ${h.actorName}',
                                style: const TextStyle(
                                    fontSize: 11, color: secondaryTextColor)),
                          if (h.remarks != null && h.remarks!.isNotEmpty)
                            Text('Remarks: ${h.remarks}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontStyle: FontStyle.italic,
                                    color: primaryDarkBlue)),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                ],

                // Buttons and Actions
                if (detail.isResubmittable) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        viewModel.startResubmitClaim(detail);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Resubmit Claim',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                if (detail.isCancelable) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () {
                        Get.back();
                        _showCancelConfirmationDialog(
                            context, detail.claimUuid, viewModel);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                        side: const BorderSide(color: Color(0xFFDC2626)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel Claim',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                // Close Button
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryDarkBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        }),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showCancelConfirmationDialog(
    BuildContext context,
    String claimUuid,
    ExpenseClaimViewModel viewModel,
  ) {
    final remarksCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Claim'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Are you sure you want to cancel this claim? This action cannot be undone.',
              style: TextStyle(fontSize: 13.5, color: secondaryTextColor),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: remarksCtrl,
              decoration: const InputDecoration(
                hintText: 'Cancellation remarks (optional)',
                hintStyle: TextStyle(fontSize: 12),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child:
                const Text('Keep', style: TextStyle(color: secondaryTextColor)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              viewModel.cancelClaimByUuid(claimUuid,
                  remarks: remarksCtrl.text.trim());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _showDateRangePicker(
      BuildContext context, ExpenseClaimViewModel viewModel) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: viewModel.fromDate.value != null &&
              viewModel.toDate.value != null
          ? DateTimeRange(
              start: viewModel.fromDate.value!, end: viewModel.toDate.value!)
          : null,
    );
    if (picked != null) {
      viewModel.setDateRange(picked.start, picked.end);
    }
  }

  void _viewOrDownloadDocument(
    BuildContext context,
    String claimUuid,
    DocumentItemModel doc,
    ExpenseClaimViewModel viewModel,
  ) async {
    Get.dialog(
      const Center(
        child: CircularProgressIndicator(color: primaryBlue),
      ),
      barrierDismissible: false,
    );

    final bytes = await viewModel.fetchDocumentBytes(claimUuid, doc.documentUuid);
    Get.back(); // close loader

    if (bytes != null) {
      final ext = doc.fileName.split('.').last.toLowerCase();
      final isImage = ['jpg', 'jpeg', 'png'].contains(ext);

      Get.dialog(
        Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        doc.fileName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: primaryDarkBlue,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (isImage)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: Image.memory(
                        bytes,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: primaryLightBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.picture_as_pdf_rounded,
                            size: 48, color: primaryBlue),
                        const SizedBox(height: 8),
                        Text(
                          'Document Ready (${(bytes.length / 1024).round()} KB)',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: primaryDarkBlue),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Close',
                        style: TextStyle(
                            color: primaryBlue, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget _buildDetailLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: secondaryTextColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // Empty & Error States
  Widget _buildEmptyState(ExpenseClaimViewModel viewModel) {
    final isFiltered = viewModel.searchQuery.value.isNotEmpty ||
        viewModel.selectedStatusFilter.value != 'All' ||
        viewModel.fromDate.value != null;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: primaryLightBlue,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: primaryBlue,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isFiltered ? 'No matching claims' : 'No expense claims',
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.bold,
              color: primaryDarkBlue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isFiltered
                ? 'Try a different search, date range or status filter.'
                : 'Your expense claims will appear here',
            style: const TextStyle(fontSize: 12.5, color: secondaryTextColor),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildErrorState(ExpenseClaimViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 40, color: Colors.red),
            const SizedBox(height: 10),
            Text(
              viewModel.errorMessage.value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: primaryDarkBlue),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => viewModel.fetchClaims(refresh: true),
              style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateClaimBottomSheet(
    BuildContext context,
    ExpenseClaimViewModel viewModel,
  ) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: cardBorderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            _buildBottomSheetOption(
              icon: Icons.location_on_outlined,
              title: 'Local Tour',
              onTap: () {
                Get.back();
                viewModel.selectLocalTour();
              },
            ),
            const SizedBox(height: 8),
            _buildBottomSheetOption(
              icon: Icons.flight_takeoff_outlined,
              title: 'Outstation Tour',
              onTap: () {
                Get.back();
                viewModel.selectOutstationTour();
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildBottomSheetOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cardBorderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryLightBlue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: primaryBlue, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: primaryDarkBlue,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded,
                color: secondaryTextColor, size: 20),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return pendingColor;
      case 'approved':
        return approvedColor;
      case 'rejected':
        return rejectedColor;
      case 'cancelled':
        return cancelledColor;
      default:
        return primaryBlue;
    }
  }

  Color _getStatusGroupColor(String group) {
    switch (group.toUpperCase()) {
      case 'PENDING':
        return pendingColor;
      case 'APPROVED':
        return approvedColor;
      case 'REJECTED':
        return rejectedColor;
      case 'CANCELLED':
        return cancelledColor;
      default:
        return primaryBlue;
    }
  }

  Color _getStatusGroupBg(String group) {
    switch (group.toUpperCase()) {
      case 'PENDING':
        return pendingBg;
      case 'APPROVED':
        return approvedBg;
      case 'REJECTED':
        return rejectedBg;
      case 'CANCELLED':
        return cancelledBg;
      default:
        return primaryLightBlue;
    }
  }

  IconData _getStatusIconData(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'pending_manager':
      case 'pending_admin':
      case 'sent_back':
        return Icons.access_time_rounded;
      case 'approved':
      case 'paid':
        return Icons.check_circle_outline_rounded;
      case 'rejected':
        return Icons.highlight_off_rounded;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline_rounded;
    }
  }
}

class ExpenseClaimSkeletonList extends StatelessWidget {
  const ExpenseClaimSkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        padding: const EdgeInsets.all(14),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE6E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    SkeletonBox(width: 120, height: 16),
                    SkeletonBox(width: 70, height: 20, borderRadius: 50),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    SkeletonBox(width: 100, height: 12),
                    SkeletonBox(width: 80, height: 16),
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
