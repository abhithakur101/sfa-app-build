import 'package:get/get.dart';
import '../../core/utils/shared_prefs_manager.dart';
import '../../routes/route_names.dart';
import '../controllers/employee_profile_controller.dart';
import '../../data/models/employee_profile_model.dart';

class FavoritesViewModel extends GetxController {
  final userName = 'User'.obs;
  final role = 'Field User'.obs;
  final phone = '-'.obs;
  final email = '-'.obs;
  final employeeId = 'EMP-0001'.obs;
  final region = '-'.obs;
  final profilePhoto = '-'.obs;

  // Stats
  final visitsToday = '0'.obs;
  final ordersMTD = '₹14.7K'.obs;
  final achievement = '0%'.obs;
  final outlets = '1'.obs;

  final appVersion = '24(1.7.18)'.obs;

  final EmployeeProfileController _profileController = EmployeeProfileController.instance;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
    _bindProfile();
    _profileController.fetchProfile();
  }

  void _bindProfile() {
    ever(_profileController.profile, (EmployeeProfile? p) {
      if (p != null) {
        _applyProfileData(p);
      }
    });
    if (_profileController.profile.value != null) {
      _applyProfileData(_profileController.profile.value!);
    }
  }

  void _applyProfileData(EmployeeProfile p) {
    if (p.effectiveName.isNotEmpty && p.effectiveName != '-') {
      userName.value = p.effectiveName;
    }
    if (p.formattedDesignation != '-') {
      role.value = p.formattedDesignation;
    } else if (p.roleDetails != null && p.roleDetails!['name'] != null) {
      role.value = p.roleDetails!['name'].toString();
    }
    phone.value = p.formattedMobile;
    email.value = p.formattedEmail;
    employeeId.value = p.formattedEmployeeCode;
    region.value = p.formattedRegion != '-' ? p.formattedRegion : (p.formattedTerritory != '-' ? p.formattedTerritory : '-');
    profilePhoto.value = p.profilePhoto ?? '-';
  }

  void loadUserData() {
    final savedName = SharedPrefsManager.getName() ?? SharedPrefsManager.getSavedUsername();
    if (savedName != null && savedName.isNotEmpty) {
      userName.value = savedName;
    }

    final savedRoles = SharedPrefsManager.getRoles();
    if (savedRoles.isNotEmpty) {
      role.value = savedRoles.join(', ');
    }

    final savedMobile = SharedPrefsManager.getMobile() ?? SharedPrefsManager.getSavedUsername();
    if (savedMobile != null && savedMobile.isNotEmpty && !savedMobile.contains('@')) {
      phone.value = savedMobile;
    } else {
      phone.value = '-';
    }

    final savedEmail = SharedPrefsManager.getEmail();
    if (savedEmail != null && savedEmail.isNotEmpty) {
      email.value = savedEmail;
    } else {
      final savedUser = SharedPrefsManager.getSavedUsername();
      if (savedUser != null && savedUser.contains('@')) {
        email.value = savedUser;
      } else {
        email.value = '-';
      }
    }

    final savedUuid = SharedPrefsManager.getUserUuid();
    if (savedUuid != null && savedUuid.isNotEmpty) {
      employeeId.value = savedUuid.length > 8 ? savedUuid.substring(0, 8).toUpperCase() : savedUuid;
    }

    if (_profileController.profile.value != null) {
      _applyProfileData(_profileController.profile.value!);
    }
  }

  Future<void> logout() async {
    _profileController.clearProfile();
    await SharedPrefsManager.clearSession();
    Get.offAllNamed(RoutesName.login_view);
  }
}
