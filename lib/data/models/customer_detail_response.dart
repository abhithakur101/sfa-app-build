import 'package:intl/intl.dart';

class CustomerDetailResponse {
  final bool success;
  final String? message;
  final String? code;
  final CustomerDetailData? data;

  CustomerDetailResponse({
    required this.success,
    this.message,
    this.code,
    this.data,
  });

  factory CustomerDetailResponse.fromJson(Map<String, dynamic> json) {
    return CustomerDetailResponse(
      success: json['success'] is bool ? json['success'] as bool : true,
      message: json['message']?.toString(),
      code: json['code']?.toString(),
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? CustomerDetailData.fromJson(json['data'])
          : null,
    );
  }
}

class CustomerDetailData {
  final String? uuid;
  final String? customerCode;
  final String? shopName;
  final String? customerType;
  final String? mobileNumber;
  final String? email;
  final String? address;
  final String? city;
  final String? state;
  final String? pinCode;
  final double? latitude;
  final double? longitude;
  final FirstVisitPhotoData? firstVisitPhoto;
  final CustomerDataAvailability? dataAvailability;

  CustomerDetailData({
    this.uuid,
    this.customerCode,
    this.shopName,
    this.customerType,
    this.mobileNumber,
    this.email,
    this.address,
    this.city,
    this.state,
    this.pinCode,
    this.latitude,
    this.longitude,
    this.firstVisitPhoto,
    this.dataAvailability,
  });

  factory CustomerDetailData.fromJson(Map<String, dynamic> json) {
    return CustomerDetailData(
      uuid: json['uuid']?.toString() ?? json['customerUuid']?.toString(),
      customerCode: json['customerCode']?.toString(),
      shopName: json['shopName']?.toString() ?? json['customerName']?.toString(),
      customerType: json['customerType']?.toString() ?? json['customerTypeName']?.toString(),
      mobileNumber: json['mobileNumber']?.toString() ?? json['contactNumber']?.toString(),
      email: json['email']?.toString(),
      address: json['address']?.toString(),
      city: json['city']?.toString(),
      state: json['state']?.toString(),
      pinCode: json['pinCode']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble() ?? (json['savedLatitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble() ?? (json['savedLongitude'] as num?)?.toDouble(),
      firstVisitPhoto: json['firstVisitPhoto'] != null && json['firstVisitPhoto'] is Map<String, dynamic>
          ? FirstVisitPhotoData.fromJson(json['firstVisitPhoto'])
          : null,
      dataAvailability: json['dataAvailability'] != null && json['dataAvailability'] is Map<String, dynamic>
          ? CustomerDataAvailability.fromJson(json['dataAvailability'])
          : null,
    );
  }
}

class FirstVisitPhotoData {
  final String? url;
  final String? capturedAt;
  final String? visitId;

  FirstVisitPhotoData({
    this.url,
    this.capturedAt,
    this.visitId,
  });

  factory FirstVisitPhotoData.fromJson(Map<String, dynamic> json) {
    return FirstVisitPhotoData(
      url: json['url']?.toString(),
      capturedAt: json['capturedAt']?.toString(),
      visitId: json['visitId']?.toString(),
    );
  }

  /// Formatted date and time string for display (e.g. 05 Dec 2026, 10:30 AM)
  String get formattedCapturedAt {
    if (capturedAt == null || capturedAt!.isEmpty) return '';
    try {
      final dateTime = DateTime.parse(capturedAt!).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
    } catch (_) {
      return capturedAt!;
    }
  }
}

class CustomerDataAvailability {
  final bool firstVisitPhoto;

  CustomerDataAvailability({
    this.firstVisitPhoto = false,
  });

  factory CustomerDataAvailability.fromJson(Map<String, dynamic> json) {
    return CustomerDataAvailability(
      firstVisitPhoto: json['firstVisitPhoto'] is bool
          ? json['firstVisitPhoto'] as bool
          : (json['firstVisitPhoto']?.toString().toLowerCase() == 'true'),
    );
  }
}
