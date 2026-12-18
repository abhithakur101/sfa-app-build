import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SchemeClaimsScreen extends StatefulWidget {
  const SchemeClaimsScreen({super.key});

  @override
  State<SchemeClaimsScreen> createState() => _SchemeClaimsScreenState();
}

class _SchemeClaimsScreenState extends State<SchemeClaimsScreen> {
  String _selectedScheme = 'Q4 Volume scheme';

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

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
                    _buildRecentClaimsCard(),
                    const SizedBox(height: 12),
                    _buildFormCard(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Bottom Submit Claim Bar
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
                  'Scheme claims',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Raise and track distributor claims',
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

  // --- 2. Recent Claims Card ---
  Widget _buildRecentClaimsCard() {
    return Container(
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
          const Text(
            'Recent claims',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.5,
              color: primaryDarkBlue,
            ),
          ),
          const SizedBox(height: 10),
          _buildClaimItem(
            'Q4 volume scheme',
            'CL-101',
            '₹1,20,000',
            'Awaiting approval',
            const Color(0xFF8A5D00),
            const Color(0xFFFFF4D6),
            false,
          ),
          const Divider(color: Color(0xFFEEF0F5), height: 16, thickness: 1),
          _buildClaimItem(
            'Display support',
            'CL-95',
            '₹45,000',
            'Approved',
            const Color(0xFF15774A),
            const Color(0xFFDFF4E9),
            true,
          ),
        ],
      ),
    );
  }

  Widget _buildClaimItem(
    String title,
    String subtitle,
    String amount,
    String status,
    Color statusColor,
    Color statusBgColor,
    bool hasIcon,
  ) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: primaryLightBlue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.receipt_long_outlined, color: primaryBlue, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: primaryDarkBlue),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: secondaryTextColor, fontSize: 12),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: primaryDarkBlue),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: statusBgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasIcon) ...[
                    Icon(Icons.check_rounded, color: statusColor, size: 11),
                    const SizedBox(width: 3),
                  ],
                  Text(
                    status,
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --- 3. Scheme Form Card ---
  Widget _buildFormCard() {
    return Container(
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
          const Text(
            'Scheme',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: primaryDarkBlue),
          ),
          const SizedBox(height: 6),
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
                value: _selectedScheme,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryBlue, size: 22),
                items: ['Q4 Volume scheme', 'Display support'].map((String value) {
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
                      _selectedScheme = newVal;
                    });
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'Claim amount (₹)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: primaryDarkBlue),
          ),
          const SizedBox(height: 6),
          TextField(
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryDarkBlue),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.currency_rupee_rounded, color: primaryBlue, size: 18),
              hintText: '270',
              hintStyle: const TextStyle(color: secondaryTextColor, fontSize: 13, fontWeight: FontWeight.normal),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: cardBorderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: cardBorderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: primaryBlue, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),

          _buildPhotoUploader(),
        ],
      ),
    );
  }

  Widget _buildPhotoUploader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: primaryLightBlue,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryBlue.withValues(alpha: 0.6), width: 1.2),
      ),
      child: Column(
        children: const [
          Icon(Icons.camera_alt_outlined, color: primaryBlue, size: 22),
          SizedBox(height: 4),
          Text(
            'Photo of bill or proof',
            style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold, fontSize: 12.5),
          ),
          SizedBox(height: 2),
          Text(
            'Tap to open camera',
            style: TextStyle(color: secondaryTextColor, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // --- 4. Bottom Submit Claim Bar ---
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
            Get.snackbar('Success', 'Scheme claim submitted successfully!');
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
                'Submit Claim',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
