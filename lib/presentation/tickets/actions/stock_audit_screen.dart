import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StockAuditScreen extends StatefulWidget {
  const StockAuditScreen({super.key});

  @override
  State<StockAuditScreen> createState() => _StockAuditScreenState();
}

class _StockAuditScreenState extends State<StockAuditScreen> {
  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  final List<Map<String, dynamic>> _items = [
    {'name': 'Engine oil 20W40 1L', 'cases': 'System 6 cases', 'selectedVal': 'INV-5521 · ₹11,00,000'},
    {'name': 'Engine oil 10W30 4L', 'cases': 'System 14 cases', 'selectedVal': 'INV-5521 · ₹11,00,000'},
    {'name': 'Brake pad set', 'cases': 'System 34 cases', 'selectedVal': 'INV-5521 · ₹11,00,000'},
    {'name': 'Grease 500g', 'cases': 'System 3 cases', 'selectedVal': 'INV-5521 · ₹11,00,000'},
    {'name': 'Air filter', 'cases': 'System 7 cases', 'selectedVal': 'INV-5521 · ₹11,00,000'},
    {'name': 'Gear oil 90', 'cases': 'System 9 cases', 'selectedVal': 'INV-5521 · ₹11,00,000'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
            _buildTopHeader(),

            // Main Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    ..._items.map((item) => _buildStockItem(item)),
                    const SizedBox(height: 4),

                    // Issue / Feedback Input Box
                    _buildFeedbackBox(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Bottom Submit Audit Button Bar
            _buildBottomSubmitBar(),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Header Bar ---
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
                  'Stock audit',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Count physical stock and compare with system',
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

  // --- 2. Stock Item Card ---
  Widget _buildStockItem(Map<String, dynamic> item) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item['name'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: primaryDarkBlue,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: primaryLightBlue,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  item['cases'] as String,
                  style: const TextStyle(
                    color: primaryBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Count Dropdown Selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              border: Border.all(color: cardBorderColor),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: item['selectedVal'] as String,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryBlue, size: 22),
                items: ['INV-5521 · ₹11,00,000', '0 cases', '1 case', 'Other...'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(
                      value,
                      style: const TextStyle(fontSize: 13.5, color: primaryDarkBlue, fontWeight: FontWeight.w500),
                    ),
                  );
                }).toList(),
                onChanged: (newVal) {
                  if (newVal != null) {
                    setState(() {
                      item['selectedVal'] = newVal;
                    });
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 3. Issue / Feedback Input Box ---
  Widget _buildFeedbackBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Market feedback & audit notes',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: primaryDarkBlue,
            ),
          ),
          SizedBox(height: 6),
          TextField(
            maxLines: 3,
            minLines: 2,
            style: TextStyle(fontSize: 13, color: primaryDarkBlue),
            decoration: InputDecoration(
              hintText: 'Issue, request, or market feedback...',
              hintStyle: TextStyle(color: secondaryTextColor, fontSize: 13),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  // --- 4. Bottom Submit Audit Bar ---
  Widget _buildBottomSubmitBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: cardBorderColor)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () {
            Get.back();
            Get.snackbar('Success', 'Stock audit submitted successfully!');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.check_rounded, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Submit audit',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
