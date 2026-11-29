import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CollectPaymentScreen extends StatefulWidget {
  const CollectPaymentScreen({super.key});

  @override
  State<CollectPaymentScreen> createState() => _CollectPaymentScreenState();
}

class _CollectPaymentScreenState extends State<CollectPaymentScreen> {
  String _selectedPaymentMode = 'UPI';

  // Checkbox states for invoices
  bool _inv1Selected = true;
  bool _inv2Selected = false;
  bool _inv3Selected = false;

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  int get _selectedInvoiceCount {
    int count = 0;
    if (_inv1Selected) count++;
    if (_inv2Selected) count++;
    if (_inv3Selected) count++;
    return count;
  }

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInvoicesSection(),
                    const SizedBox(height: 12),
                    _buildFormSection(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Bottom Save Receipt Button Bar
            _buildBottomSaveBar(),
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
                  'Collect payment',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Select invoices and record receipt',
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

  // --- 2. Invoices Selection Card ---
  Widget _buildInvoicesSection() {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Select invoices',
                style: TextStyle(
                  color: primaryDarkBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.5,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: primaryLightBlue,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$_selectedInvoiceCount selected',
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
          _buildInvoiceRow('INV-5521', 'Overdue 12 days', '₹11,00,000', _inv1Selected, (val) => setState(() => _inv1Selected = val!)),
          const Divider(color: Color(0xFFEEF0F5), height: 1),
          _buildInvoiceRow('INV-5526', 'Overdue 1 days', '₹14,00,000', _inv2Selected, (val) => setState(() => _inv2Selected = val!)),
          const Divider(color: Color(0xFFEEF0F5), height: 1),
          _buildInvoiceRow('INV-5521', 'Overdue 2 days', '₹23,00,000', _inv3Selected, (val) => setState(() => _inv3Selected = val!), isLast: true),
        ],
      ),
    );
  }

  Widget _buildInvoiceRow(String id, String overdue, String amount, bool isSelected, Function(bool?) onChanged, {bool isLast = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Checkbox(
              value: isSelected,
              onChanged: onChanged,
              activeColor: primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 65,
            child: Text(
              id,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
                color: primaryDarkBlue,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFFBE3E3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              overdue,
              style: const TextStyle(
                color: Color(0xFFB42F2F),
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Spacer(),
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: primaryDarkBlue,
            ),
          ),
        ],
      ),
    );
  }

  // --- 3. Payment Form Section Card ---
  Widget _buildFormSection() {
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
            'Amount received (₹)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: primaryDarkBlue),
          ),
          const SizedBox(height: 6),
          TextField(
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryDarkBlue),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.currency_rupee_rounded, color: primaryBlue, size: 18),
              hintText: '27,000',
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

          const Text(
            'Payment mode',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: primaryDarkBlue),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildPaymentModeChip('UPI'),
                const SizedBox(width: 6),
                _buildPaymentModeChip('NEFT'),
                const SizedBox(width: 6),
                _buildPaymentModeChip('CHEQUE'),
                const SizedBox(width: 6),
                _buildPaymentModeChip('CASH'),
              ],
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'Reference / cheque number',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: primaryDarkBlue),
          ),
          const SizedBox(height: 6),
          TextField(
            style: const TextStyle(fontSize: 13.5, color: primaryDarkBlue),
            decoration: InputDecoration(
              hintText: 'UTR or cheque no.',
              hintStyle: const TextStyle(color: secondaryTextColor, fontSize: 13),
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

  Widget _buildPaymentModeChip(String mode) {
    final isSelected = _selectedPaymentMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMode = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? primaryDarkBlue : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? primaryDarkBlue : cardBorderColor,
          ),
        ),
        child: Text(
          mode,
          style: TextStyle(
            color: isSelected ? Colors.white : secondaryTextColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            fontSize: 12,
          ),
        ),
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
            'Photo of receipt or cheque',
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

  // --- 4. Bottom Save Receipt Bar ---
  Widget _buildBottomSaveBar() {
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
            Get.snackbar('Success', 'Payment receipt saved successfully!');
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
                'Save receipt',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
