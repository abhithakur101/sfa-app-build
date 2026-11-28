import 'package:intl/intl.dart';

/// Request body for POST /api/v1/sfa/visits/validate-location
class ValidateLocationRequest {
  final String customerId;
  final double latitude;
  final double longitude;
  final double accuracy;
  final bool isMockLocation;

  ValidateLocationRequest({
    required this.customerId,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    this.isMockLocation = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'isMockLocation': isMockLocation,
    };
  }
}

/// Data payload for Validate Location response
class ValidateLocationData {
  final bool withinRange;
  final double distanceM;
  final double allowedRadiusM;
  final double? customerLatitude;
  final double? customerLongitude;
  final String? message;

  ValidateLocationData({
    required this.withinRange,
    required this.distanceM,
    required this.allowedRadiusM,
    this.customerLatitude,
    this.customerLongitude,
    this.message,
  });

  factory ValidateLocationData.fromJson(Map<String, dynamic> json) {
    return ValidateLocationData(
      withinRange: json['withinRange'] is bool ? json['withinRange'] as bool : false,
      distanceM: (json['distanceM'] as num?)?.toDouble() ?? 0.0,
      allowedRadiusM: (json['allowedRadiusM'] as num?)?.toDouble() ?? 100.0,
      customerLatitude: (json['customerLatitude'] as num?)?.toDouble(),
      customerLongitude: (json['customerLongitude'] as num?)?.toDouble(),
      message: json['message']?.toString(),
    );
  }
}

/// Full response model for Validate Location API
class ValidateLocationResponse {
  final bool success;
  final String code;
  final String message;
  final ValidateLocationData? data;

  ValidateLocationResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
  });

  factory ValidateLocationResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return ValidateLocationResponse(
      success: json['success'] is bool ? json['success'] as bool : true,
      code: json['code']?.toString() ?? 'SUCCESS',
      message: json['message']?.toString() ?? '',
      data: rawData is Map<String, dynamic>
          ? ValidateLocationData.fromJson(rawData)
          : null,
    );
  }
}

/// Common payload for Check-In responses
class VisitCheckInData {
  final String visitId;
  final String customerId;
  final String checkInTime; // UTC timestamp string
  final double distanceM;
  final double allowedRadiusM;
  final String photoUrl;
  final bool? customerLocationSaved;
  final double? latitude;
  final double? longitude;

  VisitCheckInData({
    required this.visitId,
    required this.customerId,
    required this.checkInTime,
    required this.distanceM,
    required this.allowedRadiusM,
    required this.photoUrl,
    this.customerLocationSaved,
    this.latitude,
    this.longitude,
  });

  factory VisitCheckInData.fromJson(Map<String, dynamic> json) {
    return VisitCheckInData(
      visitId: json['visitId']?.toString() ?? '',
      customerId: json['customerId']?.toString() ?? '',
      checkInTime: json['checkInTime']?.toString() ?? '',
      distanceM: (json['distanceM'] as num?)?.toDouble() ?? 0.0,
      allowedRadiusM: (json['allowedRadiusM'] as num?)?.toDouble() ?? 100.0,
      photoUrl: json['photoUrl']?.toString() ?? '',
      customerLocationSaved: json['customerLocationSaved'] is bool
          ? json['customerLocationSaved'] as bool
          : null,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  /// Converts UTC checkInTime into device's local formatted time string
  String get formattedLocalCheckInTime {
    if (checkInTime.isEmpty) return '';
    try {
      final utcDate = DateTime.parse(checkInTime).toUtc();
      final localDate = utcDate.toLocal();
      return DateFormat('hh:mm a').format(localDate);
    } catch (_) {
      return checkInTime;
    }
  }
}

/// Response model for Check-In APIs (First-Time and Normal)
class VisitCheckInResponse {
  final bool success;
  final String code;
  final String message;
  final VisitCheckInData? data;

  VisitCheckInResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
  });

  factory VisitCheckInResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return VisitCheckInResponse(
      success: json['success'] is bool ? json['success'] as bool : true,
      code: json['code']?.toString() ?? 'SUCCESS',
      message: json['message']?.toString() ?? '',
      data: rawData is Map<String, dynamic>
          ? VisitCheckInData.fromJson(rawData)
          : null,
    );
  }
}

/// Custom Exception for Visit APIs to hold structured error details
class VisitApiException implements Exception {
  final String code;
  final String message;
  final int statusCode;
  final double? distanceM;
  final double? allowedRadiusM;

  VisitApiException({
    required this.code,
    required this.message,
    required this.statusCode,
    this.distanceM,
    this.allowedRadiusM,
  });

  @override
  String toString() => message;
}
