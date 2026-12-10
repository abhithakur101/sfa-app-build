class AttendanceCorrectionRequest {
  final String businessDate; // YYYY-MM-DD
  final String? requestedCheckInAt; // ISO 8601 with offset
  final String? requestedCheckOutAt; // ISO 8601 with offset
  final String reason;

  AttendanceCorrectionRequest({
    required this.businessDate,
    this.requestedCheckInAt,
    this.requestedCheckOutAt,
    required this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'businessDate': businessDate,
      'requestedCheckInAt': requestedCheckInAt,
      'requestedCheckOutAt': requestedCheckOutAt,
      'reason': reason,
    };
  }
}

class AttendanceCorrectionResponse {
  final bool success;
  final String code;
  final String message;
  final String? correlationId;
  final AttendanceCorrectionData? data;

  AttendanceCorrectionResponse({
    required this.success,
    required this.code,
    required this.message,
    this.correlationId,
    this.data,
  });

  factory AttendanceCorrectionResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceCorrectionResponse(
      success: json['success'] ?? false,
      code: json['code']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      correlationId: json['correlationId']?.toString(),
      data: json['data'] != null
          ? AttendanceCorrectionData.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'code': code,
      'message': message,
      'correlationId': correlationId,
      'data': data?.toJson(),
    };
  }
}

class AttendanceCorrectionData {
  final String uuid;
  final String? employeeUuid;
  final String businessDate;
  final String? requestedCheckInAt;
  final String? requestedCheckOutAt;
  final String reason;
  final String status;
  final String? attendanceUuid;
  final String? decidedAt;
  final String? decisionReason;
  final String? createdAt;
  final String? updatedAt;
  final String? reviewedByEmployeeUuid;
  final String? reviewedByName;
  final String? reviewedAt;
  final String? reviewComment;
  final String? latestStatus;
  final bool? canResubmit;

  AttendanceCorrectionData({
    required this.uuid,
    this.employeeUuid,
    required this.businessDate,
    this.requestedCheckInAt,
    this.requestedCheckOutAt,
    required this.reason,
    required this.status,
    this.attendanceUuid,
    this.decidedAt,
    this.decisionReason,
    this.createdAt,
    this.updatedAt,
    this.reviewedByEmployeeUuid,
    this.reviewedByName,
    this.reviewedAt,
    this.reviewComment,
    this.latestStatus,
    this.canResubmit,
  });

  factory AttendanceCorrectionData.fromJson(Map<String, dynamic> json) {
    return AttendanceCorrectionData(
      uuid: (json['uuid'] ?? json['id'] ?? '').toString(),
      employeeUuid: json['employeeUuid']?.toString(),
      businessDate: (json['businessDate'] ?? '').toString(),
      requestedCheckInAt: json['requestedCheckInAt']?.toString(),
      requestedCheckOutAt: json['requestedCheckOutAt']?.toString(),
      reason: (json['reason'] ?? '').toString(),
      status: (json['status'] ?? 'PENDING').toString(),
      attendanceUuid: json['attendanceUuid']?.toString(),
      decidedAt: json['decidedAt']?.toString(),
      decisionReason: json['decisionReason']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      reviewedByEmployeeUuid: json['reviewedByEmployeeUuid']?.toString(),
      reviewedByName: json['reviewedByName']?.toString(),
      reviewedAt: json['reviewedAt']?.toString(),
      reviewComment: json['reviewComment']?.toString(),
      latestStatus: json['latestStatus']?.toString(),
      canResubmit: json['canResubmit'] is bool
          ? json['canResubmit'] as bool
          : (json['canResubmit'] != null
              ? (json['canResubmit'].toString().toLowerCase() == 'true')
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'employeeUuid': employeeUuid,
      'businessDate': businessDate,
      'requestedCheckInAt': requestedCheckInAt,
      'requestedCheckOutAt': requestedCheckOutAt,
      'reason': reason,
      'status': status,
      'attendanceUuid': attendanceUuid,
      'decidedAt': decidedAt,
      'decisionReason': decisionReason,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'reviewedByEmployeeUuid': reviewedByEmployeeUuid,
      'reviewedByName': reviewedByName,
      'reviewedAt': reviewedAt,
      'reviewComment': reviewComment,
      'latestStatus': latestStatus,
      'canResubmit': canResubmit,
    };
  }
}
