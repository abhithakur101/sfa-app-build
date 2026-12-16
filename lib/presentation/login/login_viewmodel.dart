import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../routes/route_names.dart';
import '../../core/utils/shared_prefs_manager.dart';
import '../../core/utils/secure_storage_manager.dart';
import '../../core/services/notification_service.dart';
import '../controllers/employee_profile_controller.dart';

class LoginViewModel extends GetxController {
  final LoginUseCase loginUseCase;

  LoginViewModel(this.loginUseCase);

  final isLoading = false.obs;
  final rememberMe = false.obs;
  final isPasswordVisible = false.obs;

  String savedMobile = '';
  String savedPassword = '';

  @override
  void onInit() {
    super.onInit();
    rememberMe.value = SharedPrefsManager.isRememberMeEnabled();
  }

  Future<void> loadSavedCredentials(
    TextEditingController mobileCtrl,
    TextEditingController passwordCtrl,
  ) async {
    rememberMe.value = SharedPrefsManager.isRememberMeEnabled();
    if (rememberMe.value) {
      final mobile = await SecureStorageManager.getSavedMobile();
      final password = await SecureStorageManager.getSavedPassword();

      if (mobile != null && mobile.isNotEmpty) {
        savedMobile = mobile;
        mobileCtrl.text = mobile;
      }
      if (password != null && password.isNotEmpty) {
        savedPassword = password;
        passwordCtrl.text = password;
      }
    }
  }

  void toggleRememberMe() {
    rememberMe.value = !rememberMe.value;
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> login(String mobileNumber, String password) async {
    final cleanMobile = mobileNumber.trim();

    if (cleanMobile.isEmpty) {
      _showError("Please enter your mobile number");
      return;
    }

    if (cleanMobile.length != 10 || !RegExp(r'^[0-9]{10}$').hasMatch(cleanMobile)) {
      _showError("Please enter a valid 10-digit mobile number");
      return;
    }

    if (password.isEmpty) {
      _showError("Please enter your password");
      return;
    }

    isLoading.value = true;
    try {
      final user = await loginUseCase.execute(cleanMobile, password);

      // Save or clear credentials securely based on Remember Me setting
      await SharedPrefsManager.setRememberMe(rememberMe.value);
      if (rememberMe.value) {
        await SecureStorageManager.saveCredentials(cleanMobile, password);
      } else {
        await SecureStorageManager.clearCredentials();
      }

      // Save access token and user session details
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
        mobile: cleanMobile,
      );

      // Fetch dynamic profile details immediately
      EmployeeProfileController.instance.fetchProfile(forceRefresh: true);

      // Fetch and print FCM token immediately after successful login
      try {
        debugPrint("=== FCM Token Retrieval Started After Login ===");
        if (Firebase.apps.isEmpty) {
          debugPrint("FCM: Initializing Firebase in LoginViewModel...");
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

      // Handle mandatory password change requirement
      if (user.mustChangePassword) {
        Get.offAllNamed(
          RoutesName.reset_password_view,
          arguments: {
            'flow': 'change_password',
            'oldPassword': password,
            'resetToken': user.accessToken,
            'identifier': user.username,
          },
        );
      } else {
        Get.offAllNamed(RoutesName.dashboard_view);
      }
    } catch (e) {
      isLoading.value = false;
      String errorMsg = e.toString();
      if (errorMsg.startsWith("Exception: ")) {
        errorMsg = errorMsg.substring(11);
      }
      _showError(errorMsg);
    }
  }

  void _showError(String message) {
    Get.snackbar(
      "Error",
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade50,
      colorText: Colors.red.shade900,
      icon: const Icon(Icons.error_outline, color: Colors.red),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
    );
  }
}
