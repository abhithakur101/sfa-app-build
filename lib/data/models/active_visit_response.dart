class ActiveVisitResponse {
  final bool hasActiveVisit;
  final ActiveVisitInfo? activeVisit;
  final bool success;
  final String? message;

  ActiveVisitResponse({
    required this.hasActiveVisit,
    this.activeVisit,
    this.success = true,
    this.message,
  });

  factory ActiveVisitResponse.fromJson(Map<String, dynamic> json) {
    // Support envelope format ({"success": true, "data": {...}}) as well as direct JSON
    final Map<String, dynamic> data =
        (json.containsKey('data') && json['data'] is Map<String, dynamic>)
            ? Map<String, dynamic>.from(json['data'])
            : json;

    final hasActive = data['hasActiveVisit'] == true;
    final activeVisitData = data['activeVisit'];

    return ActiveVisitResponse(
      hasActiveVisit: hasActive,
      activeVisit: activeVisitData is Map<String, dynamic>
          ? ActiveVisitInfo.fromJson(Map<String, dynamic>.from(activeVisitData))
          : null,
      success: json['success'] as bool? ?? true,
      message: json['message']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hasActiveVisit': hasActiveVisit,
      'activeVisit': activeVisit?.toJson(),
      'success': success,
      'message': message,
    };
  }
}

class ActiveVisitInfo {
  final String? visitId;
  final String? customerUuid;
  final String? customerName;
  final String? visitType;
  final String? checkInTime;
  final int? durationSeconds;

  ActiveVisitInfo({
    this.visitId,
    this.customerUuid,
    this.customerName,
    this.visitType,
    this.checkInTime,
    this.durationSeconds,
  });

  factory ActiveVisitInfo.fromJson(Map<String, dynamic> json) {
    return ActiveVisitInfo(
      visitId: json['visitId']?.toString() ??
          json['id']?.toString() ??
          json['uuid']?.toString(),
      customerUuid: json['customerUuid']?.toString() ??
          json['customerId']?.toString(),
      customerName: json['customerName']?.toString() ??
          json['shopName']?.toString() ??
          json['name']?.toString(),
      visitType: json['visitType']?.toString(),
      checkInTime: json['checkInTime']?.toString() ??
          json['startedAt']?.toString() ??
          json['createdAt']?.toString() ??
          json['checkInTime']?.toString(),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ??
          (json['duration'] as num?)?.toInt() ??
          (json['elapsedSeconds'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'visitId': visitId,
      'customerUuid': customerUuid,
      'customerName': customerName,
      'visitType': visitType,
      'checkInTime': checkInTime,
      'durationSeconds': durationSeconds,
    };
  }
}
