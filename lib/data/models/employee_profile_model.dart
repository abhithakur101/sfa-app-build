class EmployeeProfileResponse {
  final bool success;
  final String message;
  final String code;
  final EmployeeProfile? data;

  EmployeeProfileResponse({
    required this.success,
    required this.message,
    required this.code,
    this.data,
  });

  factory EmployeeProfileResponse.fromJson(Map<String, dynamic> json) {
    dynamic rawData = json['data'] ?? json['employee'] ?? json['user'] ?? json;
    
    // If the top-level json itself contains displayName/email/employeeCode, use top-level
    if (rawData is! Map<String, dynamic> || 
        (!rawData.containsKey('displayName') && 
         !rawData.containsKey('employeeCode') && 
         !rawData.containsKey('email') && 
         json.containsKey('displayName'))) {
      rawData = json;
    }

    return EmployeeProfileResponse(
      success: json['success'] as bool? ?? true,
      message: json['message']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      data: rawData is Map<String, dynamic>
          ? EmployeeProfile.fromJson(rawData)
          : null,
    );
  }
}

class EmployeeProfile {
  final String? displayName;
  final String? firstName;
  final String? lastName;
  final String? fullName;
  final String? username;
  final String? email;
  final String? mobile;
  final String? profilePhoto;
  final String? companyName;
  final String? companyCode;
  final String? employeeCode;
  final String? employeeUuid;
  final ProfileNameIdItem? designation;
  final ProfileNameIdItem? department;
  final ProfileNameIdItem? reportingManager;
  final String? dateOfJoining;
  final String? employeeType;
  final String? employeeStatus;
  final String? gender;
  final String? dateOfBirth;
  final String? maritalStatus;
  final String? anniversaryDate;
  final List<EmployeeGeographyItem> geography;
  final Map<String, dynamic>? roleDetails;

  EmployeeProfile({
    this.displayName,
    this.firstName,
    this.lastName,
    this.fullName,
    this.username,
    this.email,
    this.mobile,
    this.profilePhoto,
    this.companyName,
    this.companyCode,
    this.employeeCode,
    this.employeeUuid,
    this.designation,
    this.department,
    this.reportingManager,
    this.dateOfJoining,
    this.employeeType,
    this.employeeStatus,
    this.gender,
    this.dateOfBirth,
    this.maritalStatus,
    this.anniversaryDate,
    this.geography = const [],
    this.roleDetails,
  });

  factory EmployeeProfile.fromJson(Map<String, dynamic> json) {
    List<EmployeeGeographyItem> geoList = [];
    if (json['geography'] is List) {
      geoList = (json['geography'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => EmployeeGeographyItem.fromJson(e))
          .toList();
    } else if (json['geographies'] is List) {
      geoList = (json['geographies'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => EmployeeGeographyItem.fromJson(e))
          .toList();
    }

    return EmployeeProfile(
      displayName: json['displayName']?.toString(),
      firstName: json['firstName']?.toString(),
      lastName: json['lastName']?.toString(),
      fullName: json['fullName']?.toString(),
      username: json['username']?.toString(),
      email: json['email']?.toString(),
      mobile: json['mobile']?.toString() ?? json['mobileNumber']?.toString() ?? json['phone']?.toString(),
      profilePhoto: json['profilePhoto']?.toString() ?? json['avatar']?.toString() ?? json['profileImage']?.toString(),
      companyName: json['companyName']?.toString() ?? json['company']?.toString(),
      companyCode: json['companyCode']?.toString(),
      employeeCode: json['employeeCode']?.toString() ?? json['empCode']?.toString() ?? json['code']?.toString(),
      employeeUuid: json['employeeUuid']?.toString() ?? json['userUuid']?.toString() ?? json['uuid']?.toString(),
      designation: ProfileNameIdItem.fromJson(json['designation']),
      department: ProfileNameIdItem.fromJson(json['department']),
      reportingManager: ProfileNameIdItem.fromJson(json['reportingManager'] ?? json['manager']),
      dateOfJoining: json['dateOfJoining']?.toString() ?? json['joiningDate']?.toString() ?? json['doj']?.toString(),
      employeeType: json['employeeType']?.toString() ?? json['empType']?.toString() ?? json['type']?.toString(),
      employeeStatus: json['employeeStatus']?.toString() ?? json['empStatus']?.toString() ?? json['status']?.toString(),
      gender: json['gender']?.toString(),
      dateOfBirth: json['dateOfBirth']?.toString() ?? json['dob']?.toString(),
      maritalStatus: json['maritalStatus']?.toString(),
      anniversaryDate: json['anniversaryDate']?.toString() ?? json['anniversary']?.toString(),
      geography: geoList,
      roleDetails: json['roleDetails'] is Map<String, dynamic>
          ? json['roleDetails'] as Map<String, dynamic>
          : null,
    );
  }

  // Helper getters with dynamic fallbacks & null-safe formatting

  String get effectiveName {
    if (fullName != null && fullName!.trim().isNotEmpty && fullName != 'null') {
      return fullName!.trim();
    }
    if (displayName != null && displayName!.trim().isNotEmpty && displayName != 'null') {
      return displayName!.trim();
    }
    final combinedName = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    if (combinedName.isNotEmpty && combinedName != 'null') {
      return combinedName;
    }
    if (username != null && username!.trim().isNotEmpty && username != 'null') {
      return username!.trim();
    }
    return '-';
  }

  EmployeeGeographyItem? get primaryGeography {
    if (geography.isEmpty) return null;
    final primary = geography.firstWhere(
      (g) => g.isPrimary,
      orElse: () => geography.first,
    );
    return primary;
  }

  static String _cleanString(String? val, {String defaultVal = '-'}) {
    if (val == null) return defaultVal;
    final trimmed = val.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null' || trimmed.toLowerCase() == 'undefined') {
      return defaultVal;
    }
    return trimmed;
  }

  String get formattedDisplayName => _cleanString(displayName, defaultVal: effectiveName);
  String get formattedFirstName => _cleanString(firstName);
  String get formattedLastName => _cleanString(lastName);
  String get formattedFullName => effectiveName;
  String get formattedUsername => _cleanString(username);
  String get formattedEmail => _cleanString(email);
  String get formattedMobile => _cleanString(mobile);
  String get formattedCompanyName => _cleanString(companyName);
  String get formattedCompanyCode => _cleanString(companyCode);
  String get formattedEmployeeCode => _cleanString(employeeCode);
  String get formattedEmployeeUuid => _cleanString(employeeUuid);
  String get formattedDesignation => designation?.name != null ? _cleanString(designation!.name) : '-';
  String get formattedDepartment => department?.name != null ? _cleanString(department!.name) : '-';
  String get formattedReportingManager => reportingManager?.name != null ? _cleanString(reportingManager!.name) : '-';
  String get formattedDateOfJoining => _cleanString(dateOfJoining);
  String get formattedEmployeeType => _cleanString(employeeType);
  String get formattedEmployeeStatus => _cleanString(employeeStatus);
  String get formattedGender => _cleanString(gender);
  String get formattedDateOfBirth => _cleanString(dateOfBirth);
  String get formattedMaritalStatus => _cleanString(maritalStatus);
  String get formattedAnniversaryDate => _cleanString(anniversaryDate);

  String get formattedRegion => primaryGeography != null ? _cleanString(primaryGeography!.regionName) : '-';
  String get formattedState => primaryGeography != null ? _cleanString(primaryGeography!.stateName) : '-';
  String get formattedZone => primaryGeography != null ? _cleanString(primaryGeography!.zoneName) : '-';
  String get formattedTerritory => primaryGeography != null ? _cleanString(primaryGeography!.territoryName) : '-';
}

class ProfileNameIdItem {
  final String? id;
  final String? name;

  ProfileNameIdItem({this.id, this.name});

  factory ProfileNameIdItem.fromJson(dynamic json) {
    if (json == null) return ProfileNameIdItem();
    if (json is String) {
      return ProfileNameIdItem(name: json);
    }
    if (json is Map<String, dynamic>) {
      return ProfileNameIdItem(
        id: json['id']?.toString() ?? json['_id']?.toString() ?? json['uuid']?.toString(),
        name: json['name']?.toString() ?? json['displayName']?.toString() ?? json['title']?.toString(),
      );
    }
    return ProfileNameIdItem();
  }
}

class EmployeeGeographyItem {
  final String? regionName;
  final String? stateName;
  final String? zoneName;
  final String? territoryName;
  final bool isPrimary;

  EmployeeGeographyItem({
    this.regionName,
    this.stateName,
    this.zoneName,
    this.territoryName,
    this.isPrimary = false,
  });

  factory EmployeeGeographyItem.fromJson(Map<String, dynamic> json) {
    String? extractName(dynamic val) {
      if (val == null) return null;
      if (val is String) return val;
      if (val is Map<String, dynamic>) {
        return val['name']?.toString() ?? val['displayName']?.toString() ?? val['title']?.toString();
      }
      return val.toString();
    }

    final bool primaryFlag = json['primary'] == true ||
        json['isPrimary'] == true ||
        json['primary'] == 1 ||
        json['isPrimary'] == 1 ||
        json['primary']?.toString().toLowerCase() == 'true';

    return EmployeeGeographyItem(
      regionName: extractName(json['region']) ?? extractName(json['regionName']),
      stateName: extractName(json['state']) ?? extractName(json['stateName']),
      zoneName: extractName(json['zone']) ?? extractName(json['zoneName']),
      territoryName: extractName(json['territory']) ??
          extractName(json['territoryName']) ??
          extractName(json['name']),
      isPrimary: primaryFlag,
    );
  }
}
