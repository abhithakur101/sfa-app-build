import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/visit_history_models.dart';
import 'visit_history_viewmodel.dart';

class VisitHistoryScreen extends StatefulWidget {
  const VisitHistoryScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);
  static const Color greenColor = Color(0xFF1B873F);
  static const Color greenBg = Color(0xFFE9F5ED);
  static const Color orangeColor = Color(0xFFE8710A);
  static const Color orangeBg = Color(0xFFFFF1E3);

  @override
  State<VisitHistoryScreen> createState() => _VisitHistoryScreenState();
}

class _VisitHistoryScreenState extends State<VisitHistoryScreen> {
  static const Color primaryBlue = VisitHistoryScreen.primaryBlue;
  static const Color primaryDarkBlue = VisitHistoryScreen.primaryDarkBlue;
  static const Color primaryLightBlue = VisitHistoryScreen.primaryLightBlue;
  static const Color cardBorderColor = VisitHistoryScreen.cardBorderColor;
  static const Color secondaryTextColor = VisitHistoryScreen.secondaryTextColor;
  static const Color pageBgColor = VisitHistoryScreen.pageBgColor;
  static const Color greenColor = VisitHistoryScreen.greenColor;
  static const Color greenBg = VisitHistoryScreen.greenBg;
  static const Color orangeColor = VisitHistoryScreen.orangeColor;
  static const Color orangeBg = VisitHistoryScreen.orangeBg;

  final VisitHistoryViewModel viewModel = Get.find<VisitHistoryViewModel>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.hasClients &&
          _scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200) {
        viewModel.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            _buildDateBar(context),
            _buildSummaryChips(),
            _buildFilterTabs(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------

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
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Visit History',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Past outlet visit logs and history',
                  style: TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Date control ----------------

  Widget _buildDateBar(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Obx(() {
        // Touch the observable so the bar rebuilds when the date changes.
        final selected = viewModel.selectedDate;
        return Row(
          children: [
            _buildSmallButton(
              icon: Icons.chevron_left_rounded,
              enabled: viewModel.canGoPrevious,
              onTap: viewModel.previousDate,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: GestureDetector(
                onTap: () => _pickDate(context, selected),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.calendar_month_outlined,
                          color: primaryBlue, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        viewModel.dateText,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryDarkBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            _buildSmallButton(
              icon: Icons.close_rounded,
              enabled: viewModel.canClearDate,
              onTap: viewModel.clearDate,
            ),
            const SizedBox(width: 6),
            _buildSmallButton(
              icon: Icons.chevron_right_rounded,
              enabled: viewModel.canGoNext,
              onTap: viewModel.nextDate,
            ),
          ],
        );
      }),
    );
  }

  Future<void> _pickDate(BuildContext context, DateTime? current) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var initial = current ?? today;
    if (initial.isAfter(today)) initial = today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: today,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryBlue,
              onPrimary: Colors.white,
              onSurface: primaryDarkBlue,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) viewModel.selectDate(picked);
  }

  Widget _buildSmallButton({
    required IconData icon,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: primaryLightBlue,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryBlue, size: 18),
        ),
      ),
    );
  }

  // ---------------- Summary + tabs ----------------

  Widget _buildSummaryChips() {
    return Obx(() {
      final s = viewModel.summary.value;
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
        child: Row(
          children: [
            _summaryChip('Visits', '${s.totalVisits}', primaryBlue),
            const SizedBox(width: 8),
            _summaryChip('With order', '${s.visitsWithOrder}', greenColor),
            const SizedBox(width: 8),
            _summaryChip('Order value',
                VisitHistoryViewModel.formatRupees(s.totalOrderAmount), greenColor,
                flex: 2),
          ],
        ),
      );
    });
  }

  Widget _summaryChip(String label, String value, Color color, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cardBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: secondaryTextColor)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Obx(() {
      final current = viewModel.result.value;
      Widget tab(String label, String value) {
        final selected = current == value;
        return Expanded(
          child: GestureDetector(
            onTap: () => viewModel.setResult(value),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: selected ? primaryBlue : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: selected ? primaryBlue : cardBorderColor),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : primaryDarkBlue,
                ),
              ),
            ),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
        child: Row(
          children: [
            tab('All', 'ALL'),
            const SizedBox(width: 8),
            tab('With Order', 'WITH_ORDER'),
            const SizedBox(width: 8),
            tab('Without Order', 'WITHOUT_ORDER'),
          ],
        ),
      );
    });
  }

  // ---------------- Body states ----------------

  Widget _buildBody() {
    return Obx(() {
      if (viewModel.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(color: primaryBlue),
        );
      }
      final error = viewModel.errorMessage.value;
      if (error != null) {
        return _scrollableCenter(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 52, color: secondaryTextColor),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  error,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13.5, color: primaryDarkBlue),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: viewModel.load,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
      final groups = viewModel.groups;
      if (groups.isEmpty) {
        return _scrollableCenter(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.linear_scale_rounded,
                  size: 64, color: secondaryTextColor),
              const SizedBox(height: 14),
              const Text(
                'No visits found',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: primaryDarkBlue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                viewModel.emptyHint,
                style: const TextStyle(
                    fontSize: 12.5, color: secondaryTextColor),
              ),
            ],
          ),
        );
      }

      // Flatten groups into header + card rows.
      final rows = <Widget>[];
      for (final g in groups) {
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 6),
          child: Text(
            VisitHistoryViewModel.formatGroupDate(g.dateKey),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: secondaryTextColor,
            ),
          ),
        ));
        for (final it in g.items) {
          rows.add(_buildVisitCard(it));
        }
      }
      if (viewModel.isLoadingMore.value) {
        rows.add(const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                  strokeWidth: 2.5, color: primaryBlue),
            ),
          ),
        ));
      }

      return RefreshIndicator(
        color: primaryBlue,
        onRefresh: viewModel.refreshList,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
          children: rows,
        ),
      );
    });
  }

  /// Centers [child] inside a scroll view so pull-to-refresh still works.
  Widget _scrollableCenter(Widget child) {
    return RefreshIndicator(
      color: primaryBlue,
      onRefresh: viewModel.refreshList,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }

  // ---------------- Card ----------------

  Widget _buildVisitCard(VisitHistoryItem v) {
    final withOrder = v.hasOrder;
    final accent = withOrder ? greenColor : orangeColor;
    final accentBg = withOrder ? greenBg : orangeBg;
    final location = v.outlet.locationText;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: accent),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                v.outlet.shopName,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDarkBlue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: accentBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                withOrder
                                    ? 'Visited with Order'
                                    : 'Visited Without Order',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (v.outlet.customerCode != null)
                              Text(
                                v.outlet.customerCode!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDarkBlue,
                                ),
                              ),
                            if (v.outlet.customerTypeName != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: primaryLightBlue,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  v.outlet.customerTypeName!,
                                  style: const TextStyle(
                                      fontSize: 10.5, color: primaryBlue),
                                ),
                              ),
                            if (v.visitType != null)
                              Text(
                                v.isPlanned ? 'Planned' : 'Unplanned',
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    color: secondaryTextColor),
                              ),
                          ],
                        ),
                        if (location != null) ...[
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 14, color: secondaryTextColor),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  location,
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      color: secondaryTextColor),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _infoCell('Date',
                                VisitHistoryViewModel.formatCardDate(v.visitDate)),
                            _infoCell('In',
                                VisitHistoryViewModel.formatTime(v.checkInTime)),
                            _infoCell('Out',
                                VisitHistoryViewModel.formatTime(v.checkOutTime)),
                            _infoCell('Time',
                                VisitHistoryViewModel.formatDuration(v.durationSeconds)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (withOrder) _buildOrderFooter(v),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCell(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 10.5, color: secondaryTextColor)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: primaryDarkBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderFooter(VisitHistoryItem v) {
    final first = v.orders.isNotEmpty ? v.orders.first : null;
    final number = first?.orderNumber ?? 'Order';
    final extra = v.orderCount > 1 ? ' +${v.orderCount - 1} more' : '';
    final status = VisitHistoryViewModel.titleCase(first?.status);
    final count = first?.itemCount ?? 0;
    final itemsText = '$count ${count == 1 ? 'item' : 'items'}';
    final sub = status.isEmpty ? itemsText : '$status · $itemsText';
    final amount = v.orderAmount ??
        v.orders.fold<double>(0, (sum, o) => sum + o.amount);

    return Container(
      width: double.infinity,
      color: greenBg,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.shopping_bag_outlined,
              size: 20, color: greenColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$number$extra',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: primaryDarkBlue,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  sub,
                  style: const TextStyle(
                      fontSize: 11, color: secondaryTextColor),
                ),
              ],
            ),
          ),
          Text(
            VisitHistoryViewModel.formatRupees(amount),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: greenColor,
            ),
          ),
        ],
      ),
    );
  }
}
