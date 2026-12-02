import 'package:intl/intl.dart';

/// Data object returned in Check-Out response
class VisitCheckOutData {
  final String visitId;
  final String status;
  final String checkOutTime;
  final int durationSeconds;
  final double distanceM;
  final double allowedRadiusM;
  final List<String> photoUrls;

  VisitCheckOutData({
    required this.visitId,
    required this.status,
    required this.checkOutTime,
    required this.durationSeconds,
    required this.distanceM,
    required this.allowedRadiusM,
    required this.photoUrls,
  });

  factory VisitCheckOutData.fromJson(Map<String, dynamic> json) {
    List<String> photos = [];
    if (json['photoUrls'] is List) {
      photos = (json['photoUrls'] as List).map((e) => e.toString()).toList();
    }

    return VisitCheckOutData(
      visitId: json['visitId']?.toString() ?? '',
      status: json['status']?.toString() ?? 'COMPLETED',
      checkOutTime: json['checkOutTime']?.toString() ?? '',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      distanceM: (json['distanceM'] as num?)?.toDouble() ?? 0.0,
      allowedRadiusM: (json['allowedRadiusM'] as num?)?.toDouble() ?? 100.0,
      photoUrls: photos,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'visitId': visitId,
      'status': status,
      'checkOutTime': checkOutTime,
      'durationSeconds': durationSeconds,
      'distanceM': distanceM,
      'allowedRadiusM': allowedRadiusM,
      'photoUrls': photoUrls,
    };
  }

  /// Formatted check-out local time
  String get formattedLocalCheckOutTime {
    if (checkOutTime.isEmpty) return DateFormat('hh:mm a').format(DateTime.now());
    try {
      final utcDate = DateTime.parse(checkOutTime).toUtc();
      final localDate = utcDate.toLocal();
      return DateFormat('hh:mm a, dd MMM yyyy').format(localDate);
    } catch (_) {
      return checkOutTime;
    }
  }

  /// Formatted duration string (e.g. "12 mins 45 secs")
  String get formattedDuration {
    if (durationSeconds <= 0) return '0 secs';
    final mins = durationSeconds ~/ 60;
    final secs = durationSeconds % 60;
    if (mins > 0) {
      return '$mins min${mins > 1 ? 's' : ''} $secs sec${secs != 1 ? 's' : ''}';
    }
    return '$secs sec${secs != 1 ? 's' : ''}';
  }
}

/// Response model for POST /api/v1/sfa/visits/{visitId}/check-out
class VisitCheckOutResponse {
  final bool success;
  final String code;
  final String message;
  final VisitCheckOutData? data;

  VisitCheckOutResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
  });

  factory VisitCheckOutResponse.fromJson(Map<String, dynamic> json) {
    final bool isSuccess = json['success'] == true || json['code'] == 'SUCCESS';
    Map<String, dynamic>? rawData;
    if (json['data'] is Map<String, dynamic>) {
      rawData = Map<String, dynamic>.from(json['data']);
    }

    return VisitCheckOutResponse(
      success: isSuccess,
      code: json['code']?.toString() ?? (isSuccess ? 'SUCCESS' : 'ERROR'),
      message: json['message']?.toString() ?? '',
      data: rawData != null ? VisitCheckOutData.fromJson(rawData) : null,
    );
  }
}
