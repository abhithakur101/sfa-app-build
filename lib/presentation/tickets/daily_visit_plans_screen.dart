import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
            _buildTopHeader(),

            // 2. Self/Team Toggle
            _buildViewToggle(viewModel),

            // 3. Date Selector
            _buildDateSelector(viewModel),

            // 4. Visit Plans List
            Expanded(
              child: Obx(() {
                if (viewModel.selectedView.value == 'Team') {
                  return _buildEmptyState(
                    'No Visit Plans',
                    'No travel plans found for the selected date.',
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(14),
                  physics: const BouncingScrollPhysics(),
                  itemCount: viewModel.visitPlans.length,
                  itemBuilder: (context, index) {
                    final plan = viewModel.visitPlans[index];
                    return _buildPlanCard(plan);
                  },
                );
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
                  'Plan and manage customer visits',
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

  // --- 2. View Toggle (Self / Team) ---
  Widget _buildViewToggle(VisitPlansViewModel viewModel) {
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
                child: _buildToggleButton(
                  'Self',
                  viewModel.selectedView.value == 'Self',
                  () => viewModel.changeView('Self'),
                ),
              ),
              Expanded(
                child: _buildToggleButton(
                  'Team',
                  viewModel.selectedView.value == 'Team',
                  () => viewModel.changeView('Team'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButton(String label, bool isSelected, VoidCallback onTap) {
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

  // --- 3. Date Selector ---
  Widget _buildDateSelector(VisitPlansViewModel viewModel) {
    final dates = [
      {'day': 'Wed', 'date': '19'},
      {'day': 'Thu', 'date': '20'},
      {'day': 'Fri', 'date': '21'},
      {'day': 'Sat', 'date': '22'},
      {'day': 'Sun', 'date': '23'},
      {'day': 'Mon', 'date': '24'},
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(bottom: 8),
      height: 56,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: dates.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildDateItem('All', '', true, () {});
          }
          final date = dates[index - 1];
          return _buildDateItem(date['day']!, date['date']!, false, () {});
        },
      ),
    );
  }

  Widget _buildDateItem(
    String day,
    String date,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        width: 48,
        decoration: BoxDecoration(
          color: isSelected ? primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? primaryBlue : cardBorderColor,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (day == 'All')
              Text(
                'All',
                style: TextStyle(
                  color: isSelected ? Colors.white : primaryDarkBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                ),
              )
            else ...[
              Text(
                day,
                style: TextStyle(
                  color: isSelected ? Colors.white70 : secondaryTextColor,
                  fontSize: 9.5,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                date,
                style: TextStyle(
                  color: isSelected ? Colors.white : primaryDarkBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // --- 4. Visit Plan Card ---
  Widget _buildPlanCard(VisitPlan plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  plan.date,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: primaryDarkBlue,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: primaryLightBlue,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    plan.status,
                    style: const TextStyle(
                      color: primaryBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFEEF0F5), height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: primaryBlue,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${plan.customers.length} Customers',
                      style: const TextStyle(
                        color: primaryBlue,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ...plan.customers.map(
                  (customer) => Padding(
                    padding: const EdgeInsets.only(left: 22, top: 4, bottom: 4),
                    child: Row(
                      children: [
                        _buildCustomerTypeBadge(
                            customer.customerTypeCode, customer.customerTypeLabel),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            customer.name.isNotEmpty && customer.name != 'Not Available'
                                ? customer.name
                                : customer.customerTypeLabel,
                            style: const TextStyle(
                              color: primaryDarkBlue,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          customer.phone,
                          style: const TextStyle(
                            color: secondaryTextColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.calendar_today_outlined,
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
          const SizedBox(height: 40),
        ],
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
      default:
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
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
}
