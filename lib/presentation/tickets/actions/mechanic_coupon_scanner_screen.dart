import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'mechanic_coupon_scanner_viewmodel.dart';

class MechanicCouponScannerScreen extends StatelessWidget {
  const MechanicCouponScannerScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryNavy = Color(0xFF17193F);
  static const Color softBlue = Color(0xFFEFF6FF);
  static const Color pageBg = Color(0xFFF4F3F9);
  static const Color cardBg = Colors.white;
  static const Color inkColor = Color(0xFF17193F);
  static const Color muteColor = Color(0xFF5B6478);
  static const Color lineColor = Color(0xFFE6E8F0);
  static const Color okColor = Color(0xFF15803D);
  static const Color warnColor = Color(0xFFB45309);
  static const Color badColor = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.put(MechanicCouponScannerViewModel());

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header Bar
            _buildHeader(viewModel),

            // 2. Stepper Progress Bar
            _buildStepper(viewModel),

            // 3. Step Body Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Obx(() {
                  switch (viewModel.currentStep.value) {
                    case ScannerStep.scan:
                      return _buildScanStep(viewModel);
                    case ScannerStep.verify:
                      return _buildVerifyStep(viewModel);
                    case ScannerStep.details:
                      return _buildDetailsStep(viewModel);
                    case ScannerStep.customer:
                      return _buildCustomerStep(viewModel);
                    case ScannerStep.confirm:
                      return _buildConfirmStep(viewModel);
                    case ScannerStep.success:
                      return _buildSuccessStep(viewModel);
                    case ScannerStep.error:
                      return _buildErrorStep(viewModel);
                  }
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 1. Header Bar ---
  Widget _buildHeader(MechanicCouponScannerViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryNavy, primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => viewModel.handleBack(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(40),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Obx(() {
              String title = 'Scan coupon';
              switch (viewModel.currentStep.value) {
                case ScannerStep.scan:
                  title = 'Scan coupon';
                  break;
                case ScannerStep.verify:
                  title = 'Verification';
                  break;
                case ScannerStep.details:
                  title = 'Coupon details';
                  break;
                case ScannerStep.customer:
                  title = 'Customer check';
                  break;
                case ScannerStep.confirm:
                  title = 'Confirm';
                  break;
                case ScannerStep.success:
                  title = 'Success';
                  break;
                case ScannerStep.error:
                  title = 'Scan result';
                  break;
              }
              return Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // --- 2. Stepper Bar ---
  Widget _buildStepper(MechanicCouponScannerViewModel viewModel) {
    final steps = ['Scan', 'Verify', 'Details', 'Customer', 'Confirm'];

    return Obx(() {
      final current = viewModel.currentStep.value;
      if (current == ScannerStep.success || current == ScannerStep.error) {
        return const SizedBox.shrink();
      }

      int currentIndex = 0;
      switch (current) {
        case ScannerStep.scan:
          currentIndex = 0;
          break;
        case ScannerStep.verify:
          currentIndex = 1;
          break;
        case ScannerStep.details:
          currentIndex = 2;
          break;
        case ScannerStep.customer:
          currentIndex = 3;
          break;
        case ScannerStep.confirm:
          currentIndex = 4;
          break;
        default:
          currentIndex = 0;
      }

      return Container(
        color: pageBg,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
        child: Row(
          children: List.generate(steps.length, (index) {
            final isOn = index <= currentIndex;
            return Expanded(
              child: Column(
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: isOn ? primaryBlue : lineColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    steps[index],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isOn ? FontWeight.bold : FontWeight.normal,
                      color: isOn ? inkColor : muteColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }),
        ),
      );
    });
  }

  // --- STEP 1: SCAN ---
  Widget _buildScanStep(MechanicCouponScannerViewModel viewModel) {
    return Column(
      children: [
        // Real Live Camera Scanner Widget
        _RealCameraScannerWidget(viewModel: viewModel),
        const SizedBox(height: 10),
        const Text(
          'Hold the coupon QR code or barcode inside the frame. Keep it flat and well lit.',
          textAlign: TextAlign.center,
          style: TextStyle(color: muteColor, fontSize: 12),
        ),
        const SizedBox(height: 12),

        // Scan Coupon Button
        Obx(
          () => _buildPrimaryButton(
            label: viewModel.isScanningCamera.value ? 'Scanning…' : 'Scan coupon',
            onPressed: viewModel.isScanningCamera.value
                ? null
                : () => viewModel.startCameraScan(),
          ),
        ),
        const SizedBox(height: 14),

        // Enter Code Manually Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lineColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter code manually',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: viewModel.manualCodeController,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: inkColor,
                ),
                decoration: InputDecoration(
                  hintText: 'LSFA-XXXX-000',
                  hintStyle: const TextStyle(
                    color: muteColor,
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    letterSpacing: 1,
                  ),
                  fillColor: pageBg,
                  filled: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: lineColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: lineColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primaryBlue),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _buildOutlineButton(
                label: 'Verify code',
                onPressed: () => viewModel.submitManualCode(),
              ),
              const SizedBox(height: 14),

              // Demo Chips Section
              const Text(
                'Demo result to show',
                style: TextStyle(fontSize: 11.5, color: muteColor),
              ),
              const SizedBox(height: 6),
              Obx(
                () => Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildDemoChip('Valid', 'LSFA-FEST-500', viewModel),
                    _buildDemoChip('Invalid', 'LSFA-XXXX-000', viewModel),
                    _buildDemoChip('Expired', 'LSFA-SUMR-100', viewModel),
                    _buildDemoChip('Redeemed', 'LSFA-USED-250', viewModel),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Scan Insights Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lineColor),
          ),
          child: Row(
            children: [
              Obx(
                () => Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: okColor, width: 3.5),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${viewModel.sessionRedeemedCount.value}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: okColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Scan insights',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: inkColor,
                    ),
                  ),
                  Text(
                    'Coupons redeemed this session',
                    style: TextStyle(fontSize: 12, color: muteColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDemoChip(
      String label, String codeVal, MechanicCouponScannerViewModel viewModel) {
    final isSelected = viewModel.selectedCode.value == codeVal;
    return InkWell(
      onTap: () => viewModel.selectChipCode(codeVal),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? primaryBlue : cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? primaryBlue : lineColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : inkColor,
          ),
        ),
      ),
    );
  }

  // --- STEP 2: VERIFICATION ---
  Widget _buildVerifyStep(MechanicCouponScannerViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: lineColor),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          const SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              color: primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Verifying coupon',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: inkColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            viewModel.selectedCode.value,
            style: const TextStyle(fontSize: 13, color: muteColor),
          ),
          const SizedBox(height: 20),

          // Checklist items
          Obx(() {
            final check = viewModel.verificationCheckIndex.value;
            return Column(
              children: [
                _buildCheckRow('Reading code', check >= 1),
                _buildCheckRow('Checking authenticity', check >= 2),
                _buildCheckRow('Checking validity and usage', check >= 3),
              ],
            );
          }),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildCheckRow(String label, bool isDone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: muteColor)),
          Text(
            isDone ? '✓' : '…',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDone ? okColor : muteColor,
            ),
          ),
        ],
      ),
    );
  }

  // --- STEP 3: DETAILS ---
  Widget _buildDetailsStep(MechanicCouponScannerViewModel viewModel) {
    return Column(
      children: [
        // Ticket Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [primaryNavy, primaryBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Festive Bonus Offer',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 4),
              const Text(
                '500 points',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Worth ₹500 on your next order',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.only(top: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                        color: Colors.white38,
                        width: 1.5,
                        style: BorderStyle.solid),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      viewModel.selectedCode.value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const Icon(Icons.verified_outlined,
                        color: Colors.white, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Active Badge Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lineColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: okColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '✓ Genuine and active',
                  style: TextStyle(
                    color: okColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _buildKvRow('Valid from', '1 Oct 2026'),
              _buildKvRow('Valid until', '31 Jan 2027'),
              _buildKvRow('Minimum purchase', '₹5,000', isLast: true),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Conditions Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lineColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Conditions',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: inkColor,
                ),
              ),
              SizedBox(height: 6),
              Text(
                '• One redemption per coupon\n• For registered mechanics and retailers\n• Cannot be exchanged for cash\n• Points are credited after confirmation',
                style: TextStyle(color: muteColor, fontSize: 12, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        _buildPrimaryButton(
          label: 'Continue to customer',
          onPressed: () => viewModel.goToCustomerStep(),
        ),
      ],
    );
  }

  // --- STEP 4: CUSTOMER CHECK ---
  Widget _buildCustomerStep(MechanicCouponScannerViewModel viewModel) {
    return Column(
      children: [
        // Outlet Info Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lineColor),
          ),
          child: Column(
            children: [
              _buildKvRow('Outlet', viewModel.customerName.value),
              _buildKvRow('Owner', viewModel.ownerName.value),
              _buildKvRow('Customer ID', viewModel.customerId.value),
              _buildKvRow('Mobile', viewModel.mobileNumber.value),
              _buildKvRow('Tier', viewModel.tier.value),
              _buildKvRow(
                'Points balance',
                '${viewModel.pointsBalance.value.toString()} points',
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Mobile Verification Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lineColor),
          ),
          child: Obx(() {
            if (viewModel.isOtpVerified.value) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: okColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '✓ Mobile verified, KYC complete',
                  style: TextStyle(
                    color: okColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Verify mobile number',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: inkColor,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Enter the OTP sent to the customer. Demo OTP is 1234.',
                  style: TextStyle(color: muteColor, fontSize: 12),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: viewModel.otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                    color: inkColor,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '4-digit OTP',
                    hintStyle: const TextStyle(
                      color: muteColor,
                      fontSize: 13,
                      letterSpacing: 1,
                    ),
                    fillColor: pageBg,
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: lineColor),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _buildOutlineButton(
                  label: 'Verify OTP',
                  onPressed: () => viewModel.verifyOtp(),
                ),
              ],
            );
          }),
        ),
        const SizedBox(height: 14),

        Obx(
          () => _buildPrimaryButton(
            label: 'Review redemption',
            onPressed: viewModel.isOtpVerified.value
                ? () => viewModel.goToConfirmStep()
                : null,
          ),
        ),
      ],
    );
  }

  // --- STEP 5: CONFIRM ---
  Widget _buildConfirmStep(MechanicCouponScannerViewModel viewModel) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lineColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Redeem this coupon?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'A coupon can be redeemed only once.',
                style: TextStyle(color: muteColor, fontSize: 12),
              ),
              const SizedBox(height: 12),
              _buildKvRow('Coupon', 'Festive Bonus Offer'),
              _buildKvRow('Code', viewModel.selectedCode.value),
              _buildKvRow('Customer', viewModel.customerName.value),
              _buildKvRow(
                  'Current balance', '${viewModel.pointsBalance.value} points'),
              _buildKvRow('Reward', '+500 points', valColor: okColor),
              _buildKvRow(
                'New balance',
                '${viewModel.pointsBalance.value + 500} points',
                isBold: true,
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Obx(
          () => _buildPrimaryButton(
            label: viewModel.isRedeeming.value ? 'Redeeming…' : 'Redeem coupon',
            onPressed: viewModel.isRedeeming.value
                ? null
                : () => viewModel.redeemCoupon(),
          ),
        ),
        const SizedBox(height: 8),
        _buildOutlineButton(
          label: 'Cancel',
          onPressed: () => viewModel.resetToScan(),
        ),
      ],
    );
  }

  // --- STEP 6: SUCCESS ---
  Widget _buildSuccessStep(MechanicCouponScannerViewModel viewModel) {
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(
            color: okColor,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 48,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Coupon redeemed',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '500 points added to ${viewModel.customerName.value}',
          style: const TextStyle(fontSize: 12.5, color: muteColor),
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lineColor),
          ),
          child: Column(
            children: [
              _buildKvRow('Transaction ref', viewModel.transactionRef.value),
              _buildKvRow('Date and time', 'Today, Just now'),
              _buildKvRow('Coupon code', viewModel.selectedCode.value),
              _buildKvRow('New balance', '${viewModel.pointsBalance.value} points',
                  isBold: true, isLast: true),
            ],
          ),
        ),
        const SizedBox(height: 16),

        _buildPrimaryButton(
          label: 'Scan next coupon',
          onPressed: () => viewModel.resetToScan(),
        ),
        const SizedBox(height: 8),
        _buildOutlineButton(
          label: 'Copy transaction ref',
          onPressed: () => viewModel.copyTransactionRef(),
        ),
      ],
    );
  }

  // --- STEP 7: ERROR ---
  Widget _buildErrorStep(MechanicCouponScannerViewModel viewModel) {
    final err = MechanicCouponScannerViewModel.badCoupons[viewModel.selectedCode.value] ??
        MechanicCouponScannerViewModel.badCoupons['LSFA-XXXX-000']!;

    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: err.color,
            shape: BoxShape.circle,
          ),
          child: Icon(
            err.icon,
            color: Colors.white,
            size: 44,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          err.title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lineColor),
          ),
          child: Column(
            children: [
              Text(
                err.description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: inkColor, height: 1.4),
              ),
              const SizedBox(height: 8),
              Text(
                'Code: ${viewModel.selectedCode.value}',
                style: const TextStyle(fontSize: 12, color: muteColor),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        _buildPrimaryButton(
          label: 'Scan another coupon',
          onPressed: () => viewModel.resetToScan(),
        ),
      ],
    );
  }

  // Sub-Widget Building Helpers
  Widget _buildPrimaryButton(
      {required String label, VoidCallback? onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          disabledBackgroundColor: primaryNavy.withAlpha(100),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildOutlineButton({required String label, VoidCallback? onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryNavy,
          side: const BorderSide(color: lineColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildKvRow(String key, String val,
      {Color? valColor, bool isBold = false, bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: !isLast
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: lineColor, width: 1)),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            key,
            style: const TextStyle(fontSize: 12.5, color: muteColor),
          ),
          Flexible(
            child: Text(
              val,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: valColor ?? inkColor,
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
}

// Real Camera Scanner Widget with Live Preview, Flashlight, Camera Switching & Animated Laser Line
class _RealCameraScannerWidget extends StatefulWidget {
  final MechanicCouponScannerViewModel viewModel;

  const _RealCameraScannerWidget({
    required this.viewModel,
  });

  @override
  State<_RealCameraScannerWidget> createState() => _RealCameraScannerWidgetState();
}

class _RealCameraScannerWidgetState extends State<_RealCameraScannerWidget>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _isInitialized = false;
  bool _isTorchOn = false;
  String? _errorMessage;

  late AnimationController _laserController;
  late Animation<double> _laserAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _laserController = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    )..repeat(reverse: true);

    _laserAnimation = Tween<double>(begin: 8, end: 156).animate(
      CurvedAnimation(parent: _laserController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCamera();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _laserController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    if (!mounted) return;

    setState(() {
      _isInitialized = false;
      _errorMessage = null;
    });

    try {
      var status = await Permission.camera.status;
      if (!status.isGranted) {
        status = await Permission.camera.request();
        if (!status.isGranted) {
          if (mounted) {
            setState(() {
              _errorMessage = 'Camera permission is required to scan QR codes.';
            });
          }
          return;
        }
      }

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _errorMessage = 'No camera found on this device.';
          });
        }
        return;
      }

      final camera = _cameras[_selectedCameraIndex % _cameras.length];
      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      _controller = controller;
      await controller.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load camera preview.';
        });
      }
    }
  }

  Future<void> _toggleTorch() async {
    if (_controller == null || !_isInitialized) return;
    try {
      _isTorchOn = !_isTorchOn;
      await _controller!.setFlashMode(_isTorchOn ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _initializeCamera();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 230,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const RadialGradient(
          colors: [Color(0xFF17193F), Color(0xFF0B1020)],
          radius: 0.85,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Live Camera Preview or Error State
          if (_isInitialized && _controller != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.previewSize?.height ?? 300,
                    height: _controller!.value.previewSize?.width ?? 400,
                    child: CameraPreview(_controller!),
                  ),
                ),
              ),
            )
          else if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.videocam_off_outlined, color: Colors.amber, size: 36),
                  const SizedBox(height: 6),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _initializeCamera,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF555ABC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text('Retry Camera',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            ),

          // Dark Mask Overlay with 175x175 Cutout Frame
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: Colors.black.withAlpha(90),
            ),
          ),

          // Corner Scanning Box Frame (175 x 175)
          Container(
            width: 175,
            height: 175,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF60A5FA), width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF555ABC).withAlpha(60),
                  blurRadius: 14,
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.qr_code_scanner_rounded,
                size: 68,
                color: Colors.white12,
              ),
            ),
          ),

          // Animated Laser Scan Line
          AnimatedBuilder(
            animation: _laserAnimation,
            builder: (context, child) {
              return Positioned(
                top: _laserAnimation.value,
                child: Container(
                  width: 165,
                  height: 3.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFF60A5FA),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFF3B82F6),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Controls Overlay: Flashlight & Camera Switch Buttons
          Positioned(
            top: 12,
            right: 12,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isInitialized)
                  InkWell(
                    onTap: _toggleTorch,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: _isTorchOn ? const Color(0xFF60A5FA) : Colors.black.withAlpha(140),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                if (_cameras.length > 1) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _switchCamera,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(140),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.flip_camera_ios_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Status Badge Pill
          Positioned(
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(180),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Obx(
                () => Text(
                  widget.viewModel.cameraStatusText.value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
