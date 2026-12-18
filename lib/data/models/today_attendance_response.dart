class TodayAttendanceResponse {
  final bool success;
  final String code;
  final String message;
  final String? correlationId;
  final TodayAttendanceData? data;
  final String timestamp;

  TodayAttendanceResponse({
    required this.success,
    required this.code,
    required this.message,
    this.correlationId,
    this.data,
    required this.timestamp,
  });

  factory TodayAttendanceResponse.fromJson(Map<String, dynamic> json) {
    return TodayAttendanceResponse(
      success: json['success'] ?? false,
      code: json['code']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      correlationId: json['correlationId']?.toString(),
      data: json['data'] != null
          ? TodayAttendanceData.fromJson(
              json['data'] is Map<String, dynamic>
                  ? json['data'] as Map<String, dynamic>
                  : <String, dynamic>{},
            )
          : null,
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }
}

class TodayAttendanceData {
  final String status;
  final dynamic attendance;

  TodayAttendanceData({required this.status, this.attendance});

  factory TodayAttendanceData.fromJson(Map<String, dynamic> json) {
    String statusStr = 'NOT_MARKED';

    if (json['status'] != null && json['status'].toString().trim().isNotEmpty) {
      statusStr = json['status'].toString().trim();
    } else if (json['attendance'] is Map) {
      final att = json['attendance'] as Map<String, dynamic>;
      if (att['status'] != null && att['status'].toString().trim().isNotEmpty) {
        statusStr = att['status'].toString().trim();
      } else if (att['checkInAt'] != null) {
        statusStr = att['checkOutAt'] != null ? 'CHECKED_OUT' : 'CHECKED_IN';
      }
    } else if (json['checkInAt'] != null) {
      statusStr = json['checkOutAt'] != null ? 'CHECKED_OUT' : 'CHECKED_IN';
    }

    return TodayAttendanceData(
      status: statusStr,
      attendance: json['attendance'],
    );
  }
}
