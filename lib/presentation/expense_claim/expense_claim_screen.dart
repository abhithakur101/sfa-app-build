import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'expense_claim_viewmodel.dart';

class ExpenseClaimScreen extends StatelessWidget {
  const ExpenseClaimScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  // Status Colors matching HTML reference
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
                    // Search Bar
                    _buildSearchBar(viewModel),
                    const SizedBox(height: 8),

                    // Status Filter Pills
                    _buildStatusPills(viewModel),
                    const SizedBox(height: 6),

                    // Claims List
                    Expanded(
                      child: Obx(() {
                        final claims = viewModel.filteredClaims;
                        if (claims.isEmpty) {
                          return _buildEmptyState(viewModel);
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          physics: const BouncingScrollPhysics(),
                          itemCount: claims.length,
                          itemBuilder: (context, index) {
                            final claim = claims[index];
                            return _buildClaimCard(context, claim, viewModel);
                          },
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

  // --- 3. Search Bar ---
  Widget _buildSearchBar(ExpenseClaimViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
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
                  hintText: 'Search purpose, place or expense type',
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

  // --- 5. Claim Card Layout (HTML Design Reference) ---
  Widget _buildClaimCard(
    BuildContext context,
    ClaimModel claim,
    ExpenseClaimViewModel viewModel,
  ) {
    final statusColor = _getStatusColor(claim.status);
    final statusBg = _getStatusBg(claim.status);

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
                      // Top Row: Expense Types & Status Badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              claim.expenseTypes.join(', '),
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF14163A),
                                height: 1.25,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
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
                                  _getStatusIconData(claim.status),
                                  size: 13,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  claim.status,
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

                      // Row 1: Date Range Badge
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
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Row 2: Places to Visit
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
                              claim.placesToVisit.join(', '),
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

                      // Footer Row: Attachments & View Details Action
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
                                '${claim.documents.length} ${claim.documents.length == 1 ? 'document' : 'documents'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: secondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () => _showClaimDetailsBottomSheet(
                                context, claim, viewModel),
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
  void _showClaimDetailsBottomSheet(
    BuildContext context,
    ClaimModel claim,
    ExpenseClaimViewModel viewModel,
  ) {
    final statusColor = _getStatusColor(claim.status);
    final statusBg = _getStatusBg(claim.status);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SingleChildScrollView(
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

              // Title & Status Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      claim.expenseTypes.join(', '),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF14163A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIconData(claim.status),
                          size: 14,
                          color: statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          claim.status,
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

              // Date Range
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF0FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: primaryBlue,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      claim.dateRange,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Place to Visit
              _buildDetailLabel('Place to Visit'),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 16, color: primaryBlue),
                  const SizedBox(width: 6),
                  Text(
                    claim.placesToVisit.join(', '),
                    style: const TextStyle(
                        fontSize: 13.5, color: Color(0xFF14163A)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Travel Purpose
              _buildDetailLabel('Travel Purpose'),
              Text(
                claim.travelPurpose,
                style: const TextStyle(fontSize: 13.5, color: Color(0xFF14163A)),
              ),
              const SizedBox(height: 12),

              // Expense Types Chips
              _buildDetailLabel('Expense Types'),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: claim.expenseTypes.map((type) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: primaryLightBlue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      type,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: primaryBlue,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // Attached Documents
              _buildDetailLabel('Documents (${claim.documents.length})'),
              ...claim.documents.map((doc) {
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
                          doc,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF14163A),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),

              // Cancel Button (if Pending)
              if (claim.status == 'Pending') ...[
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () {
                      Get.back();
                      _showCancelConfirmationDialog(
                          context, claim, viewModel);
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
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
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
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void _showCancelConfirmationDialog(
    BuildContext context,
    ClaimModel claim,
    ExpenseClaimViewModel viewModel,
  ) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Claim'),
        content: const Text(
          'Are you sure you want to cancel this claim? This action cannot be undone.',
          style: TextStyle(fontSize: 13.5, color: secondaryTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Keep', style: TextStyle(color: secondaryTextColor)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              viewModel.cancelClaimById(claim.id);
              Get.snackbar(
                'Cancelled',
                'Claim cancelled successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red.shade50,
                colorText: Colors.red.shade900,
                margin: const EdgeInsets.all(12),
              );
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

  // --- Empty State ---
  Widget _buildEmptyState(ExpenseClaimViewModel viewModel) {
    final isFiltered = viewModel.searchQuery.value.isNotEmpty ||
        viewModel.selectedStatusFilter.value != 'All';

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
                ? 'Try a different search or status filter.'
                : 'Your expense claims will appear here',
            style: const TextStyle(fontSize: 12.5, color: secondaryTextColor),
          ),
          const SizedBox(height: 40),
        ],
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

  Color _getStatusBg(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return pendingBg;
      case 'approved':
        return approvedBg;
      case 'rejected':
        return rejectedBg;
      case 'cancelled':
        return cancelledBg;
      default:
        return primaryLightBlue;
    }
  }

  IconData _getStatusIconData(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.access_time_rounded;
      case 'approved':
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
