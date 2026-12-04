import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../core/utils/shared_prefs_manager.dart';
import '../../data/datasource/remote/auth_api_service.dart';
import '../../data/models/employee_profile_model.dart';

class EmployeeProfileController extends GetxController {
  final AuthApiService _apiService = AuthApiService();

  final profile = Rxn<EmployeeProfile>();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  static EmployeeProfileController get instance {
    if (Get.isRegistered<EmployeeProfileController>()) {
      return Get.find<EmployeeProfileController>();
    }
    return Get.put(EmployeeProfileController(), permanent: true);
  }

  @override
  void onInit() {
    super.onInit();
    // Auto fetch if user is logged in
    final token = SharedPrefsManager.getToken();
    if (token != null && token.isNotEmpty) {
      fetchProfile();
    }
  }

  Future<EmployeeProfile?> fetchProfile({bool forceRefresh = false}) async {
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      debugPrint('[EmployeeProfileController] User token missing. Skipping /auth/me call.');
      return null;
    }

    // Avoid unnecessary repeated API calls when navigating between screens
    if (profile.value != null && !forceRefresh) {
      return profile.value;
    }

    try {
      isLoading.value = true;
      errorMessage.value = null;

      final response = await _apiService.getAuthMe();
      if (response.success && response.data != null) {
        final data = response.data!;
        profile.value = data;

        // Persist key fields for offline fallback
        if (data.effectiveName.isNotEmpty && data.effectiveName != '-') {
          await SharedPrefsManager.saveName(data.effectiveName);
        }
        if (data.mobile != null && data.mobile!.isNotEmpty) {
          await SharedPrefsManager.saveMobile(data.mobile!);
        }
        if (data.email != null && data.email!.isNotEmpty) {
          await SharedPrefsManager.saveEmail(data.email!);
        }

        debugPrint('[EmployeeProfileController] Successfully loaded employee profile for: ${data.effectiveName}');
        return data;
      } else {
        errorMessage.value = response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch employee profile';
      }
    } catch (e) {
      debugPrint('[EmployeeProfileController] Error fetching /auth/me: $e');
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
    return profile.value;
  }

  void clearProfile() {
    profile.value = null;
    errorMessage.value = null;
  }
}
