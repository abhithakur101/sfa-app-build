import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/outlet.dart';
import '../../routes/route_names.dart';

class SuggestedOrderItem {
  final int id;
  final String name;
  final int units;
  final int unitPrice;

  SuggestedOrderItem({
    required this.id,
    required this.name,
    required this.units,
    required this.unitPrice,
  });

  int get totalPrice => units * unitPrice;
}

class VisitDetailsScreen extends StatefulWidget {
  const VisitDetailsScreen({super.key});

  @override
  State<VisitDetailsScreen> createState() => _VisitDetailsScreenState();
}

class _VisitDetailsScreenState extends State<VisitDetailsScreen> {
  int _selectedTab = 0; // 0 = Overview, 1 = Needs
  final Set<int> _addedItemIds = {};

  // Timer for visit duration
  late Timer _timer;
  int _secondsElapsed = 765; // Starts at 12 min 45 sec (from design)

  final List<SuggestedOrderItem> _suggestedItems = [
    SuggestedOrderItem(id: 0, name: 'Engine oil 1L', units: 12, unitPrice: 320),
    SuggestedOrderItem(id: 1, name: 'Brake pads set', units: 4, unitPrice: 540),
    SuggestedOrderItem(id: 2, name: 'Air filter', units: 6, unitPrice: 210),
  ];

  // App Theme Blue Color Constants
  static const Color primaryBlue = Color(0xFF555ABC); // Vibrant Primary Theme Blue
  static const Color primaryDarkBlue = Color(0xFF17193F); // Header Dark Blue
  static const Color primaryLightBlue = Color(0xFFEFF6FF); // Light Blue Accent Background
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatTimer(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  int get _calculatedOrderTotal {
    int total = 0;
    for (final item in _suggestedItems) {
      if (_addedItemIds.contains(item.id)) {
        total += item.totalPrice;
      }
    }
    return total;
  }

  String _formatCurrency(int amount) {
    return '₹${NumberFormat('#,##,###', 'en_IN').format(amount)}';
  }

  @override
  Widget build(BuildContext context) {
    final Outlet? outlet = Get.arguments as Outlet?;
    final String firmName = outlet?.firmName.isNotEmpty == true
        ? outlet!.firmName
        : (outlet != null
            ? '${outlet.firstName} ${outlet.lastName}'.trim()
            : 'MANAV MEWA BANDI');

    final String subDetails = outlet != null
        ? '${outlet.area?.isNotEmpty == true ? outlet.area : (outlet.city.isNotEmpty == true ? outlet.city : '1ST CROSS A BLOCK')} · ${outlet.id?.isNotEmpty == true ? outlet.id : 'KAH00441700011'}'
        : '1ST CROSS A BLOCK · KAH00441700011';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F3F9),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Screen Header Bar
            _buildTopHeader(),

            // 2. Main Body Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Column(
                  children: [
                    // Outlet Info Card
                    _buildOutletHeaderCard(firmName, subDetails),
                    const SizedBox(height: 10),

                    // Segmented Tab Switcher (Overview vs Needs)
                    _buildTabSwitcher(),
                    const SizedBox(height: 10),

                    // Tab Content
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _selectedTab == 0
                              ? _buildOverviewTab(outlet)
                              : _buildNeedsTab(outlet),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Bottom Action Footer Bar
            _buildBottomFooterBar(outlet),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Screen Header Bar ---
  Widget _buildTopHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryDarkBlue, primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              'Visit in progress',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: primaryLightBlue,
              borderRadius: BorderRadius.circular(99),
            ),
            child: const Text(
              '● Live',
              style: TextStyle(
                color: primaryBlue,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Outlet Header Card ---
  Widget _buildOutletHeaderCard(String firmName, String subDetails) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorderColor),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(106, 63, 214, 0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primaryDarkBlue, primaryBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.storefront_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  firmName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryDarkBlue,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subDetails,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: secondaryTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatTimer(_secondsElapsed),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryBlue,
                ),
              ),
              const Text(
                'min on visit',
                style: TextStyle(
                  fontSize: 11,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 3. Segmented Tab Switcher ---
  Widget _buildTabSwitcher() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedTab = 0),
              borderRadius: BorderRadius.circular(9),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: _selectedTab == 0 ? primaryDarkBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: _selectedTab == 0
                      ? const Border(bottom: BorderSide(color: primaryBlue, width: 3))
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: _selectedTab == 0 ? FontWeight.bold : FontWeight.w600,
                    color: _selectedTab == 0 ? Colors.white : secondaryTextColor,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedTab = 1),
              borderRadius: BorderRadius.circular(9),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: _selectedTab == 1 ? primaryDarkBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: _selectedTab == 1
                      ? const Border(bottom: BorderSide(color: primaryBlue, width: 3))
                      : null,
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Needs',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: _selectedTab == 1 ? FontWeight.bold : FontWeight.w600,
                        color: _selectedTab == 1 ? Colors.white : secondaryTextColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: primaryBlue,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        '4',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 0: OVERVIEW TAB CONTENT ---
  Widget _buildOverviewTab(Outlet? outlet) {
    return Column(
      children: [
        // 3 Top Stats Cards
        Row(
          children: [
            Expanded(child: _buildMetricCard('Avg L3M', '₹2,00,560')),
            const SizedBox(width: 8),
            Expanded(child: _buildMetricCard('MTD', '₹0')),
            const SizedBox(width: 8),
            Expanded(child: _buildMetricCard('Class', 'APlus')),
          ],
        ),
        const SizedBox(height: 10),

        // Retailer Info Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 16,
                    decoration: BoxDecoration(
                      color: primaryBlue,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Retailer info',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                    ),
                  ),
                  _buildPillBadge(
                    outlet?.customerType ?? 'Retailer',
                    color: primaryBlue,
                    bg: primaryLightBlue,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _buildInfoRow('Outlet type', 'Kirana / Auto spares'),
              _buildInfoRow('Last order', '12 Oct · ₹18,400'),
              _buildInfoRow('Pending collection', '₹0.0'),
              _buildInfoRow('Open scheme', 'Buy 10 get 1', isLast: true),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Last Visit Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 16,
                    decoration: BoxDecoration(
                      color: primaryBlue,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Last visit',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                    ),
                  ),
                  _buildPillBadge(
                    'Productive',
                    color: const Color(0xFF15774A),
                    bg: const Color(0xFFDFF4E9),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _buildInfoRow('Date', '12 Oct · by Rohit'),
              _buildInfoRow('Outcome', 'Order ₹18,400'),
              _buildInfoRow('Note', 'Asked for faster delivery', isLast: true),
            ],
          ),
        ),
      ],
    );
  }

  // --- TAB 1: NEEDS TAB CONTENT (DHRUVA AI) ---
  Widget _buildNeedsTab(Outlet? outlet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dhruva AI Banner (Interactive)
        InkWell(
          onTap: () {
            Get.bottomSheet(
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.auto_awesome_rounded, color: primaryBlue, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'Dhruva AI Insights',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primaryDarkBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Dhruva AI analyzes 3 months of customer ordering history, stock movement, and scheme eligibility to predict today\'s key actions.',
                      style: TextStyle(fontSize: 14, color: secondaryTextColor, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
                        child: const Text('Got it', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: primaryLightBlue,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFB4C3E3)),
            ),
            child: Row(
              children: const [
                Icon(Icons.auto_awesome_rounded, color: primaryBlue, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Dhruva AI · what this customer needs today',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: primaryDarkBlue,
                    ),
                  ),
                ),
                Icon(Icons.info_outline_rounded, size: 16, color: primaryBlue),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 4 AI Need Cards with interactive actions
        _buildNeedCard(
          icon: Icons.sync_rounded,
          title: 'Reorder due',
          text: 'Last order 24 days ago; usual cycle is 21 days.',
          bg: primaryLightBlue,
          fg: primaryBlue,
          onTap: () {
            setState(() {
              _addedItemIds.add(0); // Engine oil 1L
              _addedItemIds.add(1); // Brake pads set
            });
            Get.snackbar('Reorder Items Selected', 'Engine oil & Brake pads added to suggested order.');
          },
        ),
        const SizedBox(height: 8),
        _buildNeedCard(
          icon: Icons.inventory_2_outlined,
          title: 'Likely low on stock',
          text: 'Engine oil and brake pads sell fast here.',
          bg: primaryLightBlue,
          fg: primaryBlue,
          onTap: () {
            Get.toNamed(RoutesName.stock_audit_view, arguments: outlet);
          },
        ),
        const SizedBox(height: 8),
        _buildNeedCard(
          icon: Icons.card_giftcard_outlined,
          title: 'Scheme close to unlocking',
          text: 'Add 3 more cartons to get Buy 10 get 1.',
          bg: const Color(0xFFDFF4E9),
          fg: const Color(0xFF15774A),
          onTap: () {
            Get.toNamed(RoutesName.scheme_claims_view, arguments: outlet);
          },
        ),
        const SizedBox(height: 8),
        _buildNeedCard(
          icon: Icons.warning_amber_rounded,
          title: 'Missed this month',
          text: 'Air filter was bought 3 of the last 3 months but not in Oct.',
          bg: const Color(0xFFFBE3E3),
          fg: const Color(0xFFB42F2F),
          onTap: () {
            setState(() {
              _addedItemIds.add(2); // Air filter
            });
            Get.snackbar('Item Selected', 'Air filter added to suggested order.');
          },
        ),

        const SizedBox(height: 14),
        const Text(
          'Suggested order',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: primaryDarkBlue,
          ),
        ),
        const SizedBox(height: 8),

        // Suggested Order List Items
        ..._suggestedItems.map((item) => _buildSuggestedOrderRow(item)),

        const SizedBox(height: 8),
        // Order Total Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cardBorderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Order total',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: primaryDarkBlue,
                ),
              ),
              Text(
                _formatCurrency(_calculatedOrderTotal),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: primaryBlue,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- 4. Bottom Action Footer Bar ---
  Widget _buildBottomFooterBar(Outlet? outlet) {
    final hasCart = _addedItemIds.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: cardBorderColor)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 6 Quick Action Buttons Grid
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Order',
                  icon: Icons.shopping_cart_outlined,
                  bg: primaryLightBlue,
                  fg: primaryBlue,
                  hasBadge: hasCart,
                  onTap: () => Get.toNamed(RoutesName.order_view, arguments: outlet),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Collect',
                  icon: Icons.credit_card_outlined,
                  bg: const Color(0xFFDFF4E9),
                  fg: const Color(0xFF15774A),
                  onTap: () => Get.toNamed(RoutesName.collect_payment_view, arguments: outlet),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Stock',
                  icon: Icons.inventory_2_outlined,
                  bg: primaryLightBlue,
                  fg: primaryBlue,
                  onTap: () => Get.toNamed(RoutesName.stock_audit_view, arguments: outlet),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Scheme',
                  icon: Icons.card_giftcard_outlined,
                  bg: primaryLightBlue,
                  fg: primaryBlue,
                  onTap: () => Get.toNamed(RoutesName.scheme_claims_view, arguments: outlet),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Notes',
                  icon: Icons.description_outlined,
                  bg: primaryLightBlue,
                  fg: primaryBlue,
                  onTap: () => Get.toNamed(RoutesName.visit_note_view, arguments: outlet),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Display',
                  icon: Icons.photo_camera_outlined,
                  bg: const Color(0xFFDFF4E9),
                  fg: const Color(0xFF15774A),
                  onTap: () => Get.toNamed(RoutesName.display_photos_view, arguments: outlet),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Check Out Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => _handleCheckOut(),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Check out',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleCheckOut() {
    Get.dialog(
      AlertDialog(
        title: const Text('Complete Visit Check-Out'),
        content: const Text('Are you sure you want to end and check out from this visit?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back(); // close dialog
              Get.offAllNamed(RoutesName.daily_visit_plans_view);
              Get.snackbar('Visit Ended', 'Visit checked out successfully!');
            },
            style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
            child: const Text('Check Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- Helper Widget Builders ---
  Widget _buildMetricCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: secondaryTextColor),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: !isLast
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: cardBorderColor, style: BorderStyle.solid, width: 1),
              ),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: secondaryTextColor),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: primaryDarkBlue,
              ),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillBadge(String label, {required Color color, required Color bg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildNeedCard({
    required IconData icon,
    required String title,
    required String text,
    required Color bg,
    required Color fg,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: fg, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: primaryDarkBlue,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        text,
                        style: const TextStyle(
                          fontSize: 12,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: secondaryTextColor.withValues(alpha: 0.6),
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestedOrderRow(SuggestedOrderItem item) {
    final isAdded = _addedItemIds.contains(item.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: primaryDarkBlue,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.units} units × ${_formatCurrency(item.unitPrice)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {
              setState(() {
                if (isAdded) {
                  _addedItemIds.remove(item.id);
                } else {
                  _addedItemIds.add(item.id);
                }
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              constraints: const BoxConstraints(minHeight: 40),
              decoration: BoxDecoration(
                color: isAdded ? Colors.white : primaryBlue,
                borderRadius: BorderRadius.circular(12),
                border: isAdded ? Border.all(color: primaryBlue, width: 1.5) : null,
              ),
              child: Text(
                isAdded ? '✓ Added' : 'Add',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isAdded ? primaryBlue : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required String label,
    required IconData icon,
    required Color bg,
    required Color fg,
    required VoidCallback onTap,
    bool hasBadge = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F5FA),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: fg, size: 21),
                ),
                if (hasBadge)
                  const Positioned(
                    top: -3,
                    right: -4,
                    child: Text(
                      '✓',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: primaryBlue,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: primaryDarkBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
