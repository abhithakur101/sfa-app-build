int _parseInt(dynamic val) {
  if (val == null) return 0;
  if (val is int) return val;
  if (val is double) return val.toInt();
  if (val is String) return int.tryParse(val) ?? 0;
  return 0;
}

bool _parseBool(dynamic val) {
  if (val == null) return false;
  if (val is bool) return val;
  if (val is String) return val.toLowerCase() == 'true' || val == '1';
  if (val is int) return val == 1;
  return false;
}

class AttendanceCalendarResponse {
  final bool success;
  final String code;
  final String message;
  final String? correlationId;
  final AttendanceCalendarData? data;
  final String timestamp;

  AttendanceCalendarResponse({
    required this.success,
    required this.code,
    required this.message,
    this.correlationId,
    this.data,
    required this.timestamp,
  });

  factory AttendanceCalendarResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceCalendarResponse(
      success: json['success'] ?? false,
      code: json['code']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      correlationId: json['correlationId']?.toString(),
      data: json['data'] != null ? AttendanceCalendarData.fromJson(json['data']) : null,
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }
}

class AttendanceCalendarData {
  final AttendanceCalendarTotals totals;
  final List<AttendanceCalendarDay> days;

  AttendanceCalendarData({
    required this.totals,
    required this.days,
  });

  factory AttendanceCalendarData.fromJson(Map<String, dynamic> json) {
    final totalsJson = json['totals'] as Map<String, dynamic>? ?? {};
    final daysListJson = (json['days'] ?? json['calendar'] ?? json['records'] ?? json['content']) as List? ?? [];

    return AttendanceCalendarData(
      totals: AttendanceCalendarTotals.fromJson(totalsJson),
      days: daysListJson.map((e) => AttendanceCalendarDay.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class AttendanceCalendarTotals {
  final int present;
  final int absent;
  final int approvedLeaves;
  final int late;
  final int halfDay;
  final String? attendancePercentage;

  AttendanceCalendarTotals({
    this.present = 0,
    this.absent = 0,
    this.approvedLeaves = 0,
    this.late = 0,
    this.halfDay = 0,
    this.attendancePercentage,
  });

  factory AttendanceCalendarTotals.fromJson(Map<String, dynamic> json) {
    return AttendanceCalendarTotals(
      present: _parseInt(json['present']),
      absent: _parseInt(json['absent']),
      approvedLeaves: _parseInt(json['approvedLeaves'] ?? json['leave'] ?? json['leaves']),
      late: _parseInt(json['late']),
      halfDay: _parseInt(json['halfDay'] ?? json['half_day']),
      attendancePercentage: json['attendancePercentage']?.toString() ?? json['percentage']?.toString(),
    );
  }
}

class AttendanceCalendarDay {
  final String date;
  final String dayStatus;
  final String? dayStatusLabel;
  final bool countsAsAbsent;
  final bool isLate;
  final String? checkInAt;
  final String? checkOutAt;
  final String? checkInLocal;
  final String? checkOutLocal;
  final String? companyTimeZone;
  final int? workedMinutes;

  AttendanceCalendarDay({
    required this.date,
    required this.dayStatus,
    this.dayStatusLabel,
    this.countsAsAbsent = false,
    this.isLate = false,
    this.checkInAt,
    this.checkOutAt,
    this.checkInLocal,
    this.checkOutLocal,
    this.companyTimeZone,
    this.workedMinutes,
  });

  factory AttendanceCalendarDay.fromJson(Map<String, dynamic> json) {
    return AttendanceCalendarDay(
      date: json['date']?.toString() ?? '',
      dayStatus: json['dayStatus']?.toString() ?? json['status']?.toString() ?? '',
      dayStatusLabel: json['dayStatusLabel']?.toString() ?? json['statusLabel']?.toString(),
      countsAsAbsent: _parseBool(json['countsAsAbsent']),
      isLate: _parseBool(json['isLate'] ?? json['late']),
      checkInAt: json['checkInAt']?.toString() ?? json['checkIn']?.toString(),
      checkOutAt: json['checkOutAt']?.toString() ?? json['checkOut']?.toString(),
      checkInLocal: json['checkInLocal']?.toString(),
      checkOutLocal: json['checkOutLocal']?.toString(),
      companyTimeZone: json['companyTimeZone']?.toString(),
      workedMinutes: json['workedMinutes'] != null ? _parseInt(json['workedMinutes']) : null,
    );
  }
}
