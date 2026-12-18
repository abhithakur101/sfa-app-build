import 'package:get/get.dart';
import '../../core/utils/shared_prefs_manager.dart';
import '../controllers/employee_profile_controller.dart';
import '../../data/models/employee_profile_model.dart';

class ProfileViewModel extends GetxController {
  final userName = 'User'.obs;
  final role = 'Field User'.obs;
  final mobile = '-'.obs;
  final email = '-'.obs;
  final designation = '-'.obs;
  final department = '-'.obs;
  final companyName = '-'.obs;
  final companyCode = '-'.obs;
  final employeeCode = '-'.obs;
  final userUuid = '-'.obs;
  final reportingManager = '-'.obs;
  final dateOfJoining = '-'.obs;
  final employeeType = '-'.obs;
  final employeeStatus = '-'.obs;
  final gender = '-'.obs;
  final dateOfBirth = '-'.obs;
  final maritalStatus = '-'.obs;
  final anniversaryDate = '-'.obs;
  final region = '-'.obs;
  final state = '-'.obs;
  final zone = '-'.obs;
  final territory = '-'.obs;
  final profilePhoto = '-'.obs;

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
      designation.value = p.formattedDesignation;
      role.value = p.formattedDesignation;
    } else if (p.roleDetails != null && p.roleDetails!['name'] != null) {
      role.value = p.roleDetails!['name'].toString();
    }

    mobile.value = p.formattedMobile;
    email.value = p.formattedEmail;
    department.value = p.formattedDepartment;
    companyName.value = p.formattedCompanyName != '-' ? p.formattedCompanyName : (p.formattedCompanyCode != '-' ? p.formattedCompanyCode : '-');
    companyCode.value = p.formattedCompanyCode;
    employeeCode.value = p.formattedEmployeeCode;
    userUuid.value = p.formattedEmployeeUuid;
    reportingManager.value = p.formattedReportingManager;
    dateOfJoining.value = p.formattedDateOfJoining;
    employeeType.value = p.formattedEmployeeType;
    employeeStatus.value = p.formattedEmployeeStatus;
    gender.value = p.formattedGender;
    dateOfBirth.value = p.formattedDateOfBirth;
    maritalStatus.value = p.formattedMaritalStatus;
    anniversaryDate.value = p.formattedAnniversaryDate;
    region.value = p.formattedRegion;
    state.value = p.formattedState;
    zone.value = p.formattedZone;
    territory.value = p.formattedTerritory;
    profilePhoto.value = p.profilePhoto ?? '-';
  }

  void loadUserData() {
    final savedName = SharedPrefsManager.getName() ?? SharedPrefsManager.getSavedUsername();
    if (savedName != null && savedName.isNotEmpty) {
      userName.value = savedName;
    }

    final savedRoles = SharedPrefsManager.getRoles();
    if (savedRoles.isNotEmpty) {
      final rolesString = savedRoles.join(', ');
      role.value = rolesString;
      designation.value = rolesString;
    }

    final savedMobile = SharedPrefsManager.getMobile() ?? SharedPrefsManager.getSavedUsername();
    if (savedMobile != null && savedMobile.isNotEmpty && !savedMobile.contains('@')) {
      mobile.value = savedMobile;
    } else {
      mobile.value = '-';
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

    final savedCompanyCode = SharedPrefsManager.getCompanyCode();
    if (savedCompanyCode != null && savedCompanyCode.isNotEmpty) {
      companyCode.value = savedCompanyCode;
      companyName.value = savedCompanyCode;
    }

    final savedUserUuid = SharedPrefsManager.getUserUuid();
    if (savedUserUuid != null && savedUserUuid.isNotEmpty) {
      userUuid.value = savedUserUuid;
      employeeCode.value = savedUserUuid.length > 8 ? savedUserUuid.substring(0, 8).toUpperCase() : savedUserUuid;
    }

    if (_profileController.profile.value != null) {
      _applyProfileData(_profileController.profile.value!);
    }
  }

  Future<void> refreshProfile() async {
    await _profileController.fetchProfile(forceRefresh: true);
  }
}
