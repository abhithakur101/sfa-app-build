import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_practice_sr_level/domain/usecases/verify_otp_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/verify_login_otp_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/send_login_otp_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/forgot_password_usecase.dart';
import 'package:flutter_practice_sr_level/domain/usecases/login_usecase.dart';
import 'package:flutter_practice_sr_level/routes/route_names.dart';
import 'package:flutter_practice_sr_level/core/utils/shared_prefs_manager.dart';
import 'package:flutter_practice_sr_level/core/services/notification_service.dart';
import 'package:flutter_practice_sr_level/domain/entities/user.dart';
import 'package:flutter_practice_sr_level/presentation/controllers/employee_profile_controller.dart';

enum OtpFlowType { forgotPassword, login }

class OtpVerificationViewModel extends GetxController {
  final VerifyOtpUseCase verifyOtpUseCase;
  final VerifyLoginOtpUseCase verifyLoginOtpUseCase;
  final SendLoginOtpUseCase sendLoginOtpUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final LoginUseCase loginUseCase;

  OtpVerificationViewModel({
    required this.verifyOtpUseCase,
    required this.verifyLoginOtpUseCase,
    required this.sendLoginOtpUseCase,
    required this.forgotPasswordUseCase,
    required this.loginUseCase,
  });

  late OtpFlowType flowType;
  late String identifier;
  late String maskedIdentifier;
  late String tenantCode; // Optional
  User? loginUser; // Store user data passed from login screen
  String? challengeId;

  final otpControllers = List.generate(6, (index) => TextEditingController());
  final otpFocusNodes = List.generate(6, (index) => FocusNode());

  final isLoading = false.obs;
  final expiryCountdown = 60.obs;
  final resendCountdown = 60.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>;
    flowType = args['flowType'] as OtpFlowType;
    identifier = args['identifier'] ?? args['phone'] ?? '';
    maskedIdentifier = args['maskedIdentifier'] ?? identifier;
    tenantCode = args['tenantCode'] ?? '';
    loginUser = args['user'] as User?;
    challengeId = args['challengeId'];

    int expirySec = args['otpExpiresInSeconds'] ?? 60;
    int resendSec = args['resendAfterSeconds'] ?? 60;

    _startTimer(expirySec, resendSec);
  }

  void _startTimer(int expirySec, int resendSec) {
    _timer?.cancel();
    expiryCountdown.value = expirySec;
    resendCountdown.value = resendSec;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (expiryCountdown.value > 0) {
        expiryCountdown.value--;
      }
      if (resendCountdown.value > 0) {
        resendCountdown.value--;
      }
      if (expiryCountdown.value == 0 && resendCountdown.value == 0) {
        _timer?.cancel();
      }
    });
  }

  // Triggered on Verify Button tap or completing 6-digit OTP entry
  Future<void> verifyOtp() async {
    if (isLoading.value) return;

    String otp = otpControllers.map((c) => c.text).join();
    if (otp.length < 6) {
      Get.snackbar(
        "Error",
        "Please enter the full 6-digit code",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return;
    }

    isLoading.value = true;
    try {
      debugPrint(
        ">>> [OtpVerificationViewModel] Verifying OTP for flow: $flowType, identifier: $identifier",
      );
      if (flowType == OtpFlowType.forgotPassword) {
        final data = await verifyOtpUseCase.execute(identifier, otp);
        isLoading.value = false;
        Get.toNamed(
          RoutesName.reset_password_view,
          arguments: {
            'flow': 'reset_password',
            'identifier': identifier,
            'resetToken': data.resetToken,
          },
        );
      } else if (challengeId != null && challengeId!.isNotEmpty) {
        // Verify OTP via POST /api/v1/auth/sfa/login-otp/verify
        final user = await verifyLoginOtpUseCase.execute(challengeId!, otp);

        // Save Session & User Data
        await SharedPrefsManager.saveSessionData(
          token: user.accessToken,
          tokenType: user.tokenType,
          expiresIn: user.expiresIn,
          expiresAt: user.expiresAt,
          userUuid: user.userUuid,
          username: user.username,
          displayName: user.displayName,
          companyUuid: user.companyUuid,
          companyCode: user.companyCode,
          roles: user.roles,
          mustChangePassword: user.mustChangePassword,
          sessionMode: user.sessionMode,
          channel: user.channel,
          mobile: identifier.contains('@') ? null : identifier,
          email: identifier.contains('@') ? identifier : null,
        );

        // Fetch dynamic profile details immediately
        EmployeeProfileController.instance.fetchProfile(forceRefresh: true);

        // Fetch and print FCM token immediately after successful login
        try {
          debugPrint("=== FCM Token Retrieval Started After Login (OTP) ===");
          if (Firebase.apps.isEmpty) {
            debugPrint("FCM: Initializing Firebase in OtpVerificationViewModel...");
            await Firebase.initializeApp();
            debugPrint("FCM: Firebase initialized successfully.");
          } else {
            debugPrint("FCM: Firebase is already initialized (App: ${Firebase.app().name}).");
          }

          // Check notification permission status
          final settings = await FirebaseMessaging.instance.getNotificationSettings();
          debugPrint("FCM Notification Permission Status: ${settings.authorizationStatus}");

          debugPrint("FCM: Calling FirebaseMessaging.instance.getToken()...");
          String? fcmToken = await FirebaseMessaging.instance.getToken();

          if (fcmToken == null || fcmToken.isEmpty) {
            debugPrint("FCM: Direct getToken() returned null/empty. Retrying via NotificationService...");
            fcmToken = await NotificationService.instance.getFcmToken(forceRefresh: true);
          }

          if (fcmToken != null && fcmToken.isNotEmpty) {
            await SharedPrefsManager.saveFcmToken(fcmToken);
            debugPrint("==================================================");
            debugPrint("FCM Token: $fcmToken");
            debugPrint("==================================================");
          } else {
            debugPrint("FCM Token: null (Unable to retrieve FCM registration token)");
          }
        } catch (e, stack) {
          debugPrint("!!! Exception during FCM Token retrieval after login: $e");
          debugPrint("Stack trace:\n$stack");
        }

        isLoading.value = false;

        if (user.mustChangePassword) {
          Get.toNamed(
            RoutesName.reset_password_view,
            arguments: {
              'flow': 'establish_password',
              'identifier': identifier,
              'resetToken': user.accessToken,
            },
          );
        } else {
          Get.offAllNamed(RoutesName.dashboard_view);
        }
      } else {
        throw Exception(
          "Challenge session expired or missing. Please try again.",
        );
      }
    } catch (e) {
      isLoading.value = false;
      String errorMsg = e.toString();
      if (errorMsg.startsWith("Exception: ")) {
        errorMsg = errorMsg.substring(11);
      }
      debugPrint("!!! [OtpVerificationViewModel] verifyOtp error: $errorMsg");
      Get.snackbar(
        "Error",
        errorMsg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
    }
  }

  // Resend OTP
  Future<void> resendOtp() async {
    if (resendCountdown.value > 0 || isLoading.value) return;

    isLoading.value = true;
    try {
      debugPrint(
        ">>> [OtpVerificationViewModel] Resending OTP for flow: $flowType, identifier: $identifier",
      );
      if (flowType == OtpFlowType.forgotPassword) {
        final data = await forgotPasswordUseCase.execute(identifier);
        _startTimer(data.otpExpiresInSeconds, data.resendAfterSeconds);
      } else {
        final data = await sendLoginOtpUseCase.execute(identifier);
        challengeId = data.challengeId;
        _startTimer(data.otpExpiresInSeconds, data.resendAfterSeconds);
      }

      // Clear existing input fields
      for (var c in otpControllers) {
        c.clear();
      }
      if (otpFocusNodes.isNotEmpty) {
        otpFocusNodes[0].requestFocus();
      }

      isLoading.value = false;
      Get.snackbar(
        "Success",
        "OTP has been resent successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade50,
        colorText: Colors.green.shade900,
      );
    } catch (e) {
      isLoading.value = false;
      String errorMsg = e.toString();
      if (errorMsg.startsWith("Exception: ")) {
        errorMsg = errorMsg.substring(11);
      }
      debugPrint("!!! [OtpVerificationViewModel] resendOtp error: $errorMsg");
      Get.snackbar(
        "Error",
        errorMsg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    for (var c in otpControllers) {
      c.dispose();
    }
    for (var f in otpFocusNodes) {
      f.dispose();
    }
    super.onClose();
  }
}
