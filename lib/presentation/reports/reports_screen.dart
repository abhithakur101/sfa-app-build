import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/widgets/app_shimmer.dart';
import 'reports_viewmodel.dart';
import '../../data/models/reports_models.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color primaryGreen = Color(0xFF00A86B);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<ReportsViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Header Bar
            _buildTopHeader(),

            // 2. Time Range Selector
            _buildTimeRangeSelector(viewModel),

            // 3. Tab Bar Selector
            _buildTabBarSelector(viewModel),

            // 4. Tab Content View
            Expanded(
              child: Obx(() {
                if (viewModel.isLoading.value) {
                  return const ReportsSummarySkeleton();
                }

                if (viewModel.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          viewModel.errorMessage.value,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: viewModel.fetchReportsData,
                          style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
                          child: const Text('Retry', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                }

                final data = viewModel.reportsData.value;
                if (data == null) {
                  return const Center(child: Text('No reports data available'));
                }

                switch (viewModel.selectedTabIndex.value) {
                  case 0:
                    return _buildSalesTabContent(data.salesData);
                  case 1:
                    return _buildVisitsTabContent(data.visitsData);
                  case 2:
                    return _buildCollectionsTabContent(data.collectionsData);
                  default:
                    return _buildSalesTabContent(data.salesData);
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Screen Header Bar ---
  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                  'Reports',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Record payment against outstanding',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryLightBlue,
              foregroundColor: primaryBlue,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Done',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Time Range Selector ---
  Widget _buildTimeRangeSelector(ReportsViewModel viewModel) {
    final ranges = ['Today', 'This Week', 'This Month'];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Obx(
          () => Row(
            children: ranges.map((range) {
              final isSelected = viewModel.selectedTimeRange.value == range;
              return Expanded(
                child: GestureDetector(
                  onTap: () => viewModel.selectTimeRange(range),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? primaryDarkBlue : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      range,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : secondaryTextColor,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // --- 3. Tab Bar Selector ---
  Widget _buildTabBarSelector(ReportsViewModel viewModel) {
    final tabs = [
      {'label': 'Sales', 'icon': Icons.trending_up_rounded},
      {'label': 'Visits', 'icon': Icons.location_on_outlined},
      {'label': 'Collections', 'icon': Icons.account_balance_wallet_outlined},
    ];

    return Container(
      color: const Color(0xFFF3F5FA),
      child: Obx(
        () => Row(
          children: List.generate(tabs.length, (index) {
            final isSelected = viewModel.selectedTabIndex.value == index;
            final item = tabs[index];
            return Expanded(
              child: GestureDetector(
                onTap: () => viewModel.selectTab(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isSelected ? primaryBlue : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        size: 16,
                        color: isSelected ? primaryBlue : secondaryTextColor,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? primaryBlue : secondaryTextColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // --- SALES TAB CONTENT ---
  Widget _buildSalesTabContent(SalesData salesData) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          // 1. Stat Cards Row
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Sales',
                  value: '₹${_formatAmount(salesData.salesAmount)}',
                  subtitle: 'vs ₹${_formatAmount(salesData.targetAmount)} target',
                  icon: Icons.trending_up_rounded,
                  iconColor: primaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  title: 'Orders',
                  value: '${salesData.ordersCount}',
                  subtitle: 'vs ${salesData.lastMonthOrders} last month',
                  icon: Icons.bar_chart_rounded,
                  iconColor: primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 2. Target Achievement Card
          _buildCardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Target Achievement',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4D6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${salesData.targetAchievementPct}%',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF8A5D00),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (salesData.targetAchievementPct / 100).clamp(0.0, 1.0),
                    backgroundColor: const Color(0xFFF3F4F6),
                    valueColor: const AlwaysStoppedAnimation<Color>(primaryBlue),
                    minHeight: 7,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${_formatAmount(salesData.achievedAmount)} achieved',
                      style: const TextStyle(fontSize: 12, color: secondaryTextColor),
                    ),
                    Text(
                      '₹${_formatAmount(salesData.remainingAmount)} remaining',
                      style: const TextStyle(fontSize: 12, color: secondaryTextColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Daily Sales Chart (This Week)
          _buildDailySalesChartCard(
            title: 'Daily Sales (This Week)',
            metrics: salesData.dailySales,
            activeColor: primaryBlue,
          ),
          const SizedBox(height: 10),

          // 4. Top Products Card
          _buildCardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Top Products',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: primaryDarkBlue,
                  ),
                ),
                const SizedBox(height: 12),
                ...salesData.topProducts.map(
                  (product) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 13,
                                color: primaryDarkBlue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '₹${_formatAmount(product.amount)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: primaryDarkBlue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: product.percentage.clamp(0.0, 1.0),
                            backgroundColor: const Color(0xFFF3F4F6),
                            valueColor: const AlwaysStoppedAnimation<Color>(primaryBlue),
                            minHeight: 5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // --- VISITS TAB CONTENT ---
  Widget _buildVisitsTabContent(VisitsData visitsData) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          // 1. Stat Cards Row
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Sales',
                  value: '₹${_formatAmount(visitsData.salesAmount)}',
                  subtitle: 'vs ₹${_formatAmount(visitsData.targetAmount)} target',
                  icon: Icons.trending_up_rounded,
                  iconColor: primaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  title: 'Orders',
                  value: '${visitsData.ordersCount}',
                  subtitle: 'vs ${visitsData.lastMonthOrders} last month',
                  icon: Icons.bar_chart_rounded,
                  iconColor: primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 2. Visit Completion Card
          _buildCardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Visit Completion',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4D6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${visitsData.visitCompletionPct}%',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF8A5D00),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (visitsData.visitCompletionPct / 100).clamp(0.0, 1.0),
                    backgroundColor: const Color(0xFFF3F4F6),
                    valueColor: const AlwaysStoppedAnimation<Color>(primaryGreen),
                    minHeight: 7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Daily Sales Chart (Green style for Visits tab)
          _buildDailySalesChartCard(
            title: 'Daily Sales (This Week)',
            metrics: visitsData.dailyVisits,
            activeColor: primaryGreen,
          ),
          const SizedBox(height: 10),

          // 4. Breakdown Card
          _buildCardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Breakdown',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: primaryDarkBlue,
                  ),
                ),
                const SizedBox(height: 12),
                ...visitsData.breakdowns.map((item) {
                  Color pctColor;
                  if (item.percentage >= 80) {
                    pctColor = primaryGreen;
                  } else if (item.percentage >= 60) {
                    pctColor = primaryBlue;
                  } else if (item.percentage >= 30) {
                    pctColor = const Color(0xFF8A5D00);
                  } else {
                    pctColor = const Color(0xFFDC2626);
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 13,
                            color: secondaryTextColor,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '${item.percentage.toInt()}%',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: pctColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${item.count}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: primaryDarkBlue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // --- COLLECTIONS TAB CONTENT ---
  Widget _buildCollectionsTabContent(CollectionsData collectionsData) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          // 1. Stat Cards Row
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Outstanding',
                  value: '₹${_formatAmount(collectionsData.outstandingAmount)}',
                  subtitle: '',
                  icon: Icons.trending_up_rounded,
                  iconColor: primaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  title: 'Collections pending',
                  value: '₹${_formatAmount(collectionsData.collectionsPending)}',
                  subtitle: '',
                  icon: Icons.bar_chart_rounded,
                  iconColor: primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 2. Collection Rate Card
          _buildCardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Collection Rate',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                    ),
                    Text(
                      '${collectionsData.collectionRatePct.toInt()}%',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '₹${_formatAmount(collectionsData.collectedAmount)} of ₹${_formatAmount(collectionsData.totalToCollect)}',
                  style: const TextStyle(fontSize: 12, color: secondaryTextColor),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (collectionsData.collectionRatePct / 100).clamp(0.0, 1.0),
                    backgroundColor: const Color(0xFFF3F4F6),
                    valueColor: const AlwaysStoppedAnimation<Color>(primaryGreen),
                    minHeight: 7,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Avg. Collections Days Card
          _buildCardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Avg.Collections Days',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: primaryDarkBlue,
                  ),
                ),
                const SizedBox(height: 12),
                ...collectionsData.collectionBuckets.map((bucket) {
                  Color bucketColor;
                  if (bucket.durationLabel.contains('0–7')) {
                    bucketColor = primaryGreen;
                  } else if (bucket.durationLabel.contains('8–15')) {
                    bucketColor = const Color(0xFF8A5D00);
                  } else if (bucket.durationLabel.contains('16–30')) {
                    bucketColor = const Color(0xFFEA580C);
                  } else {
                    bucketColor = const Color(0xFFDC2626);
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              bucket.durationLabel,
                              style: const TextStyle(
                                fontSize: 13,
                                color: secondaryTextColor,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Text(
                              '₹${_formatAmount(bucket.amount)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: bucketColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: bucket.percentage.clamp(0.0, 1.0),
                            backgroundColor: const Color(0xFFF3F4F6),
                            valueColor: AlwaysStoppedAnimation<Color>(bucketColor),
                            minHeight: 5,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // --- REUSABLE UI WIDGETS ---
  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: secondaryTextColor,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, color: iconColor, size: 18),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: primaryDarkBlue,
              ),
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10.5,
                color: secondaryTextColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDailySalesChartCard({
    required String title,
    required List<DailyMetric> metrics,
    required Color activeColor,
  }) {
    final maxVal = metrics.fold<double>(1.0, (max, e) => e.value > max ? e.value : max);

    return _buildCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: primaryDarkBlue,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 115,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: metrics.map((item) {
                final heightRatio = (item.value / maxVal).clamp(0.2, 1.0);
                final barHeight = 70 * heightRatio;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: item.isHighlight ? activeColor : secondaryTextColor,
                        fontWeight: item.isHighlight ? FontWeight.bold : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 32,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: item.isHighlight ? activeColor : const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.dayName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: item.isHighlight ? FontWeight.bold : FontWeight.w500,
                        color: item.isHighlight ? activeColor : secondaryTextColor,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardContainer({required Widget child}) {
    return Container(
      width: double.infinity,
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
      child: child,
    );
  }

  String _formatAmount(double amount) {
    final intVal = amount.toInt();
    final str = intVal.toString();
    if (str.length <= 3) return str;

    final lastThree = str.substring(str.length - 3);
    final otherNumbers = str.substring(0, str.length - 3);
    final formattedOther = otherNumbers.replaceAllRegExp(RegExp(r'\B(?=(\d{2})+(?!\d))'), ',');
    return '$formattedOther,$lastThree';
  }
}

class ReportsSummarySkeleton extends StatelessWidget {
  const ReportsSummarySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: const [
                Expanded(child: SkeletonBox(height: 90, borderRadius: 16)),
                SizedBox(width: 10),
                Expanded(child: SkeletonBox(height: 90, borderRadius: 16)),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonBox(width: 140, height: 16),
                  SizedBox(height: 12),
                  SkeletonBox(height: 120, borderRadius: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension RegExpReplace on String {
  String replaceAllRegExp(RegExp regExp, String replacement) {
    return replaceAllMapped(regExp, (match) => replacement);
  }
}
