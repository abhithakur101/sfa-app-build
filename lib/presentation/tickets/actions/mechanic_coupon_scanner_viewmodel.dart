import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../domain/entities/outlet.dart';

enum ScannerStep {
  scan,
  verify,
  details,
  customer,
  confirm,
  success,
  error,
}

class CouponErrorData {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  CouponErrorData({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class MechanicCouponScannerViewModel extends GetxController {
  final currentStep = ScannerStep.scan.obs;
  final selectedCode = 'LSFA-FEST-500'.obs;
  final sessionRedeemedCount = 0.obs;
  final isScanningCamera = false.obs;
  final cameraStatusText = 'Ready to scan'.obs;
  final scannedCouponsSession = <String>{}.obs;

  // Manual Input & OTP
  final manualCodeController = TextEditingController();
  final otpController = TextEditingController();
  final isOtpVerified = false.obs;
  final isRedeeming = false.obs;

  // Verification Checklist State (0: none, 1: reading, 2: authenticity, 3: validity)
  final verificationCheckIndex = 0.obs;

  // Customer Data (Pre-populated from active outlet or demo defaults)
  final customerName = 'Sharma Hardware Store'.obs;
  final ownerName = 'Rakesh Sharma'.obs;
  final customerId = 'RTL-10482'.obs;
  final mobileNumber = '+91 98XXX XX210'.obs;
  final tier = 'Gold Mechanic'.obs;
  final pointsBalance = 2350.obs;

  // Generated Transaction Reference
  final transactionRef = ''.obs;

  Timer? _verificationTimer;

  // Demo Error Map matching HTML
  static final Map<String, CouponErrorData> badCoupons = {
    'LSFA-XXXX-000': CouponErrorData(
      title: 'Invalid coupon',
      description:
          'This code doesn’t match any coupon. Check the characters and try again.',
      icon: Icons.close_rounded,
      color: const Color(0xFFC62828),
    ),
    'LSFA-SUMR-100': CouponErrorData(
      title: 'Coupon expired',
      description:
          'This coupon was valid until 30 Jun 2026. Ask your sales officer about current offers.',
      icon: Icons.hourglass_empty_rounded,
      color: const Color(0xFFB76A00),
    ),
    'LSFA-USED-250': CouponErrorData(
      title: 'Already redeemed',
      description:
          'Redeemed on 2 Dec 2026, 11:42 AM by Gupta Traders. Ref TXN-20261202-0318.',
      icon: Icons.priority_high_rounded,
      color: const Color(0xFFB76A00),
    ),
  };

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      if (args is Outlet) {
        _populateFromOutlet(args);
      } else if (args is Map && args['outlet'] is Outlet) {
        _populateFromOutlet(args['outlet'] as Outlet);
      }
    }
  }

  void _populateFromOutlet(Outlet outlet) {
    if (outlet.firmName.isNotEmpty) {
      customerName.value = outlet.firmName;
    } else if (outlet.firstName.isNotEmpty) {
      customerName.value = '${outlet.firstName} ${outlet.lastName}'.trim();
    }
    if (outlet.firstName.isNotEmpty) {
      ownerName.value = '${outlet.firstName} ${outlet.lastName}'.trim();
    }
    if (outlet.id != null && outlet.id!.isNotEmpty) {
      customerId.value = outlet.id!;
    }
    if (outlet.mobileNumber.isNotEmpty) {
      mobileNumber.value = outlet.mobileNumber;
    }
    tier.value = outlet.customerTypeLabel;
  }

  void selectChipCode(String code) {
    _verificationTimer?.cancel();
    selectedCode.value = code;
  }

  void onCodeScanned(String scannedCode) {
    final clean = scannedCode.trim().toUpperCase();
    if (clean.isEmpty) return;

    if (scannedCouponsSession.contains(clean)) {
      Get.snackbar(
        'Duplicate Scan',
        'Coupon $clean was already scanned in this session.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.shade50,
        colorText: Colors.amber.shade900,
      );
      return;
    }

    selectedCode.value = clean;
    startVerificationFlow();
  }

  void startCameraScan() {
    isScanningCamera.value = true;
    cameraStatusText.value = 'Looking for a code…';
    _verificationTimer?.cancel();
    _verificationTimer = Timer(const Duration(milliseconds: 1800), () {
      isScanningCamera.value = false;
      cameraStatusText.value = 'Ready to scan';
      startVerificationFlow();
    });
  }

  void submitManualCode() {
    final val = manualCodeController.text.trim().toUpperCase();
    if (val.isEmpty) {
      Get.snackbar(
        'Code Required',
        'Enter a valid coupon code',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.shade50,
        colorText: Colors.amber.shade900,
      );
      return;
    }
    selectedCode.value = val;
    startVerificationFlow();
  }

  void startVerificationFlow() {
    _verificationTimer?.cancel();
    currentStep.value = ScannerStep.verify;
    verificationCheckIndex.value = 0;

    int check = 0;
    _verificationTimer = Timer.periodic(const Duration(milliseconds: 550), (t) {
      check++;
      verificationCheckIndex.value = check;
      if (check >= 3) {
        t.cancel();
        Timer(const Duration(milliseconds: 400), () {
          if (selectedCode.value == 'LSFA-FEST-500') {
            currentStep.value = ScannerStep.details;
          } else {
            currentStep.value = ScannerStep.error;
          }
        });
      }
    });
  }

  void verifyOtp() {
    final enteredOtp = otpController.text.trim();
    if (enteredOtp != '1234') {
      Get.snackbar(
        'Incorrect OTP',
        'Wrong OTP. Use demo OTP 1234',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return;
    }
    isOtpVerified.value = true;
  }

  void goToCustomerStep() {
    currentStep.value = ScannerStep.customer;
  }

  void goToConfirmStep() {
    if (!isOtpVerified.value) {
      Get.snackbar(
        'OTP Required',
        'Please verify mobile OTP first',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.shade50,
        colorText: Colors.amber.shade900,
      );
      return;
    }
    currentStep.value = ScannerStep.confirm;
  }

  void redeemCoupon() {
    if (isRedeeming.value) return;
    isRedeeming.value = true;

    final random = Random();
    final txnNum = 1000 + random.nextInt(9000);
    final now = DateTime.now();
    final dateStr =
        "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
    transactionRef.value = 'TXN-$dateStr-$txnNum';

    Timer(const Duration(milliseconds: 1200), () {
      isRedeeming.value = false;
      sessionRedeemedCount.value++;
      scannedCouponsSession.add(selectedCode.value);
      pointsBalance.value += 500;
      currentStep.value = ScannerStep.success;
    });
  }

  void copyTransactionRef() {
    if (transactionRef.value.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: transactionRef.value));
      Get.snackbar(
        'Copied',
        'Transaction reference ${transactionRef.value} copied to clipboard',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade50,
        colorText: Colors.green.shade900,
      );
    }
  }

  void resetToScan() {
    _verificationTimer?.cancel();
    selectedCode.value = 'LSFA-FEST-500';
    manualCodeController.clear();
    otpController.clear();
    isOtpVerified.value = false;
    isScanningCamera.value = false;
    cameraStatusText.value = 'Ready to scan';
    currentStep.value = ScannerStep.scan;
  }

  void handleBack() {
    switch (currentStep.value) {
      case ScannerStep.verify:
      case ScannerStep.details:
      case ScannerStep.error:
      case ScannerStep.success:
        resetToScan();
        break;
      case ScannerStep.customer:
        currentStep.value = ScannerStep.details;
        break;
      case ScannerStep.confirm:
        currentStep.value = ScannerStep.customer;
        break;
      case ScannerStep.scan:
        Get.back();
        break;
    }
  }

  @override
  void onClose() {
    _verificationTimer?.cancel();
    manualCodeController.dispose();
    otpController.dispose();
    super.onClose();
  }
}
