import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'my_performance_viewmodel.dart';

class MyPerformanceScreen extends StatelessWidget {
  const MyPerformanceScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<MyPerformanceViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Screen Header Bar
            _buildTopHeader(),

            // 2. Metrics List
            Expanded(
              child: Obx(
                () => ListView.builder(
                  padding: const EdgeInsets.all(14),
                  physics: const BouncingScrollPhysics(),
                  itemCount: viewModel.performanceMetrics.length,
                  itemBuilder: (context, index) {
                    final metric = viewModel.performanceMetrics[index];
                    return _buildPerformanceCard(metric);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Screen Header Bar ---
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
              children: const [
                Text(
                  'My Performance',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Your performance summary and key metrics',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Performance Metric Card ---
  Widget _buildPerformanceCard(PerformanceMetric metric) {
    Color iconBgColor;
    Color iconColor;
    IconData iconData;

    switch (metric.type) {
      case MetricType.visits:
      case MetricType.adherence:
      case MetricType.visitsWeek:
        iconBgColor = primaryLightBlue;
        iconColor = primaryBlue;
        iconData = metric.type == MetricType.visits
            ? Icons.storefront_outlined
            : (metric.type == MetricType.adherence
                  ? Icons.calendar_today_outlined
                  : Icons.speed_rounded);
        break;
      case MetricType.conversion:
      case MetricType.orderValue:
      case MetricType.topCustomer:
        iconBgColor = const Color(0xFFDFF4E9);
        iconColor = const Color(0xFF15774A);
        iconData = metric.type == MetricType.conversion
            ? Icons.trending_up_rounded
            : (metric.type == MetricType.orderValue
                  ? Icons.currency_rupee_rounded
                  : Icons.star_border_rounded);
        break;
    }

    final isPositive = metric.isPositiveTrend;
    final trendBg = isPositive ? const Color(0xFFDFF4E9) : const Color(0xFFFBE3E3);
    final trendTextColor = isPositive ? const Color(0xFF15774A) : const Color(0xFFB42F2F);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(iconData, color: iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metric.title,
                      style: const TextStyle(
                        color: secondaryTextColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      metric.value,
                      style: const TextStyle(
                        color: primaryDarkBlue,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (metric.trend.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: trendBg,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositive
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        color: trendTextColor,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        metric.trend.replaceAll('-', '').replaceAll('+', ''),
                        style: TextStyle(
                          color: trendTextColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            metric.comparisonText,
            style: const TextStyle(color: secondaryTextColor, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
