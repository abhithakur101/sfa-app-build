import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'leave_dashboard_viewmodel.dart';
import '../../data/models/leave_models.dart';

class LeaveDashboardScreen extends StatelessWidget {
  const LeaveDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<LeaveDashboardViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 48,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 14),
            ),
            onPressed: () => Get.back(),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Leave',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              DateFormat('dd MMMM yyyy').format(DateTime.now()),
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (viewModel.isLoading.value && viewModel.balance.value == null) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF555ABC)));
        }

        final bal = viewModel.balance.value;

        return RefreshIndicator(
          onRefresh: () => viewModel.fetchData(),
          color: const Color(0xFF555ABC),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Total Balance Card
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF17193F), Color(0xFF555ABC)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total available balance',
                              style: TextStyle(color: Colors.white70, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  bal != null
                                      ? bal.totalAvailable.toStringAsFixed(bal.totalAvailable % 1 == 0 ? 0 : 1)
                                      : '0',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 32),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'days',
                                  style: TextStyle(color: Colors.white, fontSize: 14),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => viewModel.goToApplyLeave(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF555ABC),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          elevation: 0,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.add, size: 15),
                        label: const Text('Apply Leave', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Dynamic Leave Balance Breakdown Cards
                if (bal != null && bal.items.isNotEmpty) ...[
                  const Text('Leave balance', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 110,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: bal.items.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = bal.items[index];
                        final String abbr = _getAbbr(item);
                        final String title = item.leaveTypeName;
                        final String availStr = item.available != null
                            ? item.available!.toStringAsFixed(item.available! % 1 == 0 ? 0 : 1)
                            : 'Unpaid';
                        final String quotaStr = item.quota > 0
                            ? 'of ${item.quota.toStringAsFixed(item.quota % 1 == 0 ? 0 : 1)} days'
                            : 'Unlimited';

                        return SizedBox(
                          width: 120,
                          child: _buildBalanceCard(
                            abbr: abbr,
                            color: _getCardBgColor(index),
                            textColor: _getCardTextColor(index),
                            title: title,
                            availableText: availStr,
                            totalText: quotaStr,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // 3. Leave History
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Leave history', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    if (viewModel.history.isNotEmpty)
                      Text(
                        '${viewModel.history.length} requests',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                if (viewModel.history.isEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: const [
                        Icon(Icons.calendar_today_outlined, color: Colors.grey, size: 32),
                        SizedBox(height: 8),
                        Text(
                          'No leave history found',
                          style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500, fontSize: 13.5),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: viewModel.history.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = viewModel.history[index];
                      final statusUpper = item.status.toUpperCase();

                      Color statusColor = Colors.green;
                      Color statusBg = const Color(0xFFECFDF5);
                      if (statusUpper == 'PENDING') {
                        statusColor = Colors.orange;
                        statusBg = const Color(0xFFFFF7ED);
                      } else if (statusUpper == 'REJECTED') {
                        statusColor = Colors.red;
                        statusBg = const Color(0xFFFEF2F2);
                      } else if (statusUpper == 'CANCELLED') {
                        statusColor = Colors.purple;
                        statusBg = const Color(0xFFF3E8FF);
                      }

                      String dateRangeStr = item.fromDate;
                      if (item.toDate.isNotEmpty && item.toDate != item.fromDate) {
                        dateRangeStr = '${item.fromDate} – ${item.toDate}';
                      }

                      return GestureDetector(
                        onTap: () => viewModel.goToRequestDetails(item),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.calendar_today_outlined, color: Colors.grey, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.leaveTypeName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text(dateRangeStr, style: const TextStyle(color: Colors.grey, fontSize: 11.5)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item.status,
                                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      }),
    );
  }

  String _getAbbr(LeaveBalanceItem item) {
    if (item.leaveTypeCode != null && item.leaveTypeCode!.isNotEmpty) {
      return item.leaveTypeCode!.toUpperCase();
    }
    final words = item.leaveTypeName.trim().split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    if (item.leaveTypeName.isNotEmpty) {
      return item.leaveTypeName.substring(0, item.leaveTypeName.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'LV';
  }

  Color _getCardBgColor(int index) {
    const bgColors = [
      Color(0xFFEEF2FF),
      Color(0xFFECFDF5),
      Color(0xFFF0F9FF),
      Color(0xFFFFF7ED),
    ];
    return bgColors[index % bgColors.length];
  }

  Color _getCardTextColor(int index) {
    const textColors = [
      Color(0xFF6366F1),
      Color(0xFF10B981),
      Color(0xFF0EA5E9),
      Color(0xFFF97316),
    ];
    return textColors[index % textColors.length];
  }

  Widget _buildBalanceCard({
    required String abbr,
    required Color color,
    required Color textColor,
    required String title,
    required String availableText,
    required String totalText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              abbr,
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 11),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            availableText,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            title,
            style: const TextStyle(color: Colors.grey, fontSize: 10.5, fontWeight: FontWeight.w500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            totalText,
            style: const TextStyle(color: Colors.grey, fontSize: 9.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
