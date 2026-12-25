class VisitPlanCustomersResponse {
  final bool success;
  final String code;
  final String message;
  final VisitPlanCustomersData? data;

  VisitPlanCustomersResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
  });

  factory VisitPlanCustomersResponse.fromJson(Map<String, dynamic> json) {
    return VisitPlanCustomersResponse(
      success: json['success'] ?? false,
      code: json['code']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      data: json['data'] != null ? VisitPlanCustomersData.fromJson(json['data']) : null,
    );
  }
}

class VisitPlanCustomersData {
  final List<VisitPlanCustomer> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  VisitPlanCustomersData({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });

  factory VisitPlanCustomersData.fromJson(Map<String, dynamic> json) {
    return VisitPlanCustomersData(
      content: (json['content'] as List?)
              ?.map((e) => VisitPlanCustomer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          (json['items'] as List?)
              ?.map((e) => VisitPlanCustomer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      page: json['page'] is int ? json['page'] : (json['page'] as num?)?.toInt() ?? 0,
      size: json['size'] is int ? json['size'] : (json['size'] as num?)?.toInt() ?? 20,
      totalElements: json['totalElements'] is int ? json['totalElements'] : (json['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: json['totalPages'] is int ? json['totalPages'] : (json['totalPages'] as num?)?.toInt() ?? 0,
    );
  }
}

class VisitPlanCustomer {
  final String uuid;
  final String? customerCode;
  final String? shopName;
  final String? area;
  final String? city;
  final double? latitude;
  final double? longitude;
  final double? distanceKm;
  final double? outstandingAmount;
  final int? lastOrderDays;
  final Map<String, dynamic>? metrics;
  final bool? planned;
  final List<String>? plannedDates;
  final String? planUuid;
  final String? planStatus;
  final String? customerType;
  final bool? alreadyVisited;
  final bool? photoRequired;
  final Map<String, dynamic>? dataAvailability;

  String get customerTypeCode {
    final raw = (customerType ?? '').trim().toUpperCase();
    if (raw.contains('DISTRIBUTOR') || raw == 'D') return 'DISTRIBUTOR';
    if (raw.contains('MECHANIC') || raw == 'M') return 'MECHANIC';
    return 'RETAILER';
  }

  String get customerTypeLabel {
    switch (customerTypeCode) {
      case 'DISTRIBUTOR':
        return 'Distributor';
      case 'MECHANIC':
        return 'Mechanic';
      case 'RETAILER':
      default:
        return 'Retailer';
    }
  }

  bool get isAlreadyVisited {
    if (alreadyVisited == true) return true;
    if (dataAvailability != null && dataAvailability!['alreadyVisited'] == true) return true;
    return false;
  }

  bool get isPhotoRequired {
    if (photoRequired != null) return photoRequired!;
    if (dataAvailability != null && dataAvailability!['photoRequired'] is bool) {
      return dataAvailability!['photoRequired'] as bool;
    }
    return false;
  }

  VisitPlanCustomer({
    required this.uuid,
    this.customerCode,
    this.shopName,
    this.area,
    this.city,
    this.latitude,
    this.longitude,
    this.distanceKm,
    this.outstandingAmount,
    this.lastOrderDays,
    this.metrics,
    this.planned,
    this.plannedDates,
    this.planUuid,
    this.planStatus,
    this.customerType,
    this.alreadyVisited,
    this.photoRequired,
    this.dataAvailability,
  });

  static double? _parseDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.trim());
    return null;
  }

  static int? _parseInt(dynamic v) {
    if (v is num) return v.toInt();
    if (v is String) {
      final s = v.trim();
      return int.tryParse(s) ?? double.tryParse(s)?.toInt();
    }
    return null;
  }

  factory VisitPlanCustomer.fromJson(Map<String, dynamic> json) {
    return VisitPlanCustomer(
      uuid: (json['uuid'] ?? json['id'] ?? '').toString(),
      customerCode: json['customerCode']?.toString(),
      shopName: json['shopName']?.toString() ?? json['name']?.toString(),
      area: (json['area']?.toString().trim().isNotEmpty ?? false)
          ? json['area'].toString()
          : json['addressLine1']?.toString(),
      city: json['city']?.toString(),
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      distanceKm: json['distanceKm'] != null ? (json['distanceKm'] as num).toDouble() : null,
      outstandingAmount: _parseDouble(json['outstandingAmount'] ?? json['outstanding']),
      lastOrderDays: _parseInt(json['lastOrderDays'] ?? json['lastOrderDaysAgo']),
      metrics: json['metrics'] is Map<String, dynamic> ? json['metrics'] as Map<String, dynamic> : null,
      planned: json['planned'] is bool ? json['planned'] as bool : null,
      plannedDates: (json['plannedDates'] as List?)?.map((e) => e.toString()).toList(),
      planUuid: json['planUuid']?.toString() ?? json['planId']?.toString(),
      planStatus: json['planStatus']?.toString(),
      customerType: json['customerTypeCode']?.toString() ??
          json['customerType']?.toString() ??
          json['partyType']?.toString() ??
          json['type']?.toString() ??
          json['category']?.toString() ??
          json['role']?.toString() ??
          (json['distributorUuid'] != null || json['distributorCode'] != null || json['isDistributor'] == true
              ? 'DISTRIBUTOR'
              : null),
      alreadyVisited: json['alreadyVisited'] is bool ? json['alreadyVisited'] as bool : null,
      photoRequired: json['photoRequired'] is bool
          ? json['photoRequired'] as bool
          : (json['photoRequired']?.toString().toLowerCase() == 'true'
              ? true
              : (json['photoRequired']?.toString().toLowerCase() == 'false'
                  ? false
                  : null)),
      dataAvailability: json['dataAvailability'] is Map<String, dynamic>
          ? json['dataAvailability'] as Map<String, dynamic>
          : null,
    );
  }
}
