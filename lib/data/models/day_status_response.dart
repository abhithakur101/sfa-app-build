int? _parseIntNullable(dynamic val) {
  if (val == null) return null;
  if (val is int) return val;
  if (val is double) return val.toInt();
  if (val is String) return int.tryParse(val);
  return null;
}

bool _parseBool(dynamic val) {
  if (val == null) return false;
  if (val is bool) return val;
  if (val is String) return val.toLowerCase() == 'true' || val == '1';
  if (val is int) return val == 1;
  return false;
}

class DayStatusResponse {
  final bool success;
  final String code;
  final String message;
  final String? correlationId;
  final DayStatusData? data;
  final String timestamp;

  DayStatusResponse({
    required this.success,
    required this.code,
    required this.message,
    this.correlationId,
    this.data,
    required this.timestamp,
  });

  factory DayStatusResponse.fromJson(Map<String, dynamic> json) {
    return DayStatusResponse(
      success: json['success'] ?? false,
      code: json['code']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      correlationId: json['correlationId']?.toString(),
      data: json['data'] != null ? DayStatusData.fromJson(json['data']) : null,
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }
}

class DayRegularizationInfo {
  final String? status;
  final bool? canResubmit;
  final String? reason;

  DayRegularizationInfo({
    this.status,
    this.canResubmit,
    this.reason,
  });

  factory DayRegularizationInfo.fromJson(Map<String, dynamic> json) {
    return DayRegularizationInfo(
      status: json['status']?.toString(),
      canResubmit: json['canResubmit'] is bool
          ? json['canResubmit'] as bool
          : (json['canResubmit']?.toString().toLowerCase() == 'true'),
      reason: json['reason']?.toString(),
    );
  }
}

class DayStatusData {
  final String date;
  final String dayStatus;
  final bool isLate;
  final int? workedMinutes;
  final bool countsAsAbsent;
  final bool holiday;
  final bool weeklyOff;
  final String? shiftUuid;
  final String? attendanceUuid;
  final String? checkInAt;
  final String? checkOutAt;
  final String? checkInLocal;
  final String? checkOutLocal;
  final String? companyTimeZone;
  final String? regularizationStatus;
  final DayRegularizationInfo? regularization;

  DayStatusData({
    required this.date,
    required this.dayStatus,
    this.isLate = false,
    this.workedMinutes,
    this.countsAsAbsent = false,
    this.holiday = false,
    this.weeklyOff = false,
    this.shiftUuid,
    this.attendanceUuid,
    this.checkInAt,
    this.checkOutAt,
    this.checkInLocal,
    this.checkOutLocal,
    this.companyTimeZone,
    this.regularizationStatus,
    this.regularization,
  });

  factory DayStatusData.fromJson(Map<String, dynamic> json) {
    DayRegularizationInfo? regInfo;
    if (json['regularization'] != null && json['regularization'] is Map<String, dynamic>) {
      regInfo = DayRegularizationInfo.fromJson(json['regularization'] as Map<String, dynamic>);
    }

    String? regStatus = json['regularizationStatus']?.toString();
    if ((regStatus == null || regStatus.trim().isEmpty) && regInfo?.status != null) {
      regStatus = regInfo?.status;
    }

    return DayStatusData(
      date: json['date']?.toString() ?? '',
      dayStatus: json['dayStatus']?.toString() ?? json['status']?.toString() ?? '',
      isLate: _parseBool(json['isLate'] ?? json['late']),
      workedMinutes: _parseIntNullable(json['workedMinutes']),
      countsAsAbsent: _parseBool(json['countsAsAbsent']),
      holiday: _parseBool(json['holiday']),
      weeklyOff: _parseBool(json['weeklyOff']),
      shiftUuid: json['shiftUuid']?.toString(),
      attendanceUuid: json['attendanceUuid']?.toString() ?? json['uuid']?.toString(),
      checkInAt: json['checkInAt']?.toString() ?? json['checkIn']?.toString(),
      checkOutAt: json['checkOutAt']?.toString() ?? json['checkOut']?.toString(),
      checkInLocal: json['checkInLocal']?.toString(),
      checkOutLocal: json['checkOutLocal']?.toString(),
      companyTimeZone: json['companyTimeZone']?.toString(),
      regularizationStatus: regStatus,
      regularization: regInfo,
    );
  }
}
