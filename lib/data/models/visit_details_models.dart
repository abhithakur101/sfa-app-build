class VisitDetailsResponse {
  final bool success;
  final String? message;
  final String? code;
  final VisitDetailsData? data;

  VisitDetailsResponse({
    required this.success,
    this.message,
    this.code,
    this.data,
  });

  factory VisitDetailsResponse.fromJson(Map<String, dynamic> json) {
    return VisitDetailsResponse(
      success: json['success'] ?? true,
      message: json['message']?.toString(),
      code: json['code']?.toString(),
      data: json['data'] != null ? VisitDetailsData.fromJson(json['data']) : null,
    );
  }
}

class VisitDetailsData {
  final VisitDetailsInfo? visitDetails;
  final CustomerDetailsInfo? customerDetails;
  final DistributorDetailsInfo? distributorDetails;
  final SalesSummaryInfo? salesSummary;
  final LastVisitInfo? lastVisit;
  final FinancialSummaryInfo? financialSummary;
  final Map<String, dynamic>? dataAvailability;

  VisitDetailsData({
    this.visitDetails,
    this.customerDetails,
    this.distributorDetails,
    this.salesSummary,
    this.lastVisit,
    this.financialSummary,
    this.dataAvailability,
  });

  bool get isDistributorVisit =>
      visitDetails?.partyType?.toUpperCase() == 'DISTRIBUTOR' ||
      distributorDetails != null ||
      visitDetails?.distributorUuid != null;

  String get effectivePartyUuid {
    if (isDistributorVisit) {
      if (distributorDetails?.uuid != null && distributorDetails!.uuid!.trim().isNotEmpty) {
        return distributorDetails!.uuid!.trim();
      }
      if (visitDetails?.distributorUuid != null && visitDetails!.distributorUuid!.trim().isNotEmpty) {
        return visitDetails!.distributorUuid!.trim();
      }
    }
    return customerDetails?.customerUuid ?? '';
  }

  String get partyName =>
      distributorDetails?.name ??
      customerDetails?.customerName ??
      'Store / Party';

  String? get partyCode =>
      distributorDetails?.code ?? customerDetails?.customerCode;

  String? get partyAddress =>
      distributorDetails?.address ?? customerDetails?.address;

  String? get partyContact =>
      distributorDetails?.contact ?? customerDetails?.contactNumber;

  String get effectiveCustomerTypeCode {
    if (isDistributorVisit) return 'DISTRIBUTOR';
    final code = (customerDetails?.customerTypeCode ?? '').trim().toUpperCase();
    if (code.contains('DISTRIBUTOR')) return 'DISTRIBUTOR';
    if (code.contains('MECHANIC')) return 'MECHANIC';
    return 'RETAILER';
  }

  String get effectiveCustomerTypeLabel {
    switch (effectiveCustomerTypeCode) {
      case 'DISTRIBUTOR':
        return 'Distributor';
      case 'MECHANIC':
        return 'Mechanic';
      case 'RETAILER':
      default:
        return 'Retailer';
    }
  }

  factory VisitDetailsData.fromJson(Map<String, dynamic> json) {
    return VisitDetailsData(
      visitDetails: json['visitDetails'] != null
          ? VisitDetailsInfo.fromJson(json['visitDetails'])
          : null,
      customerDetails: json['customerDetails'] != null
          ? CustomerDetailsInfo.fromJson(json['customerDetails'])
          : null,
      distributorDetails: json['distributorDetails'] != null
          ? DistributorDetailsInfo.fromJson(json['distributorDetails'])
          : null,
      salesSummary: json['salesSummary'] != null
          ? SalesSummaryInfo.fromJson(json['salesSummary'])
          : null,
      lastVisit: json['lastVisit'] != null
          ? LastVisitInfo.fromJson(json['lastVisit'])
          : null,
      financialSummary: json['financialSummary'] != null
          ? FinancialSummaryInfo.fromJson(json['financialSummary'])
          : null,
      dataAvailability: json['dataAvailability'] is Map
          ? Map<String, dynamic>.from(json['dataAvailability'])
          : null,
    );
  }
}

class VisitDetailsInfo {
  final String? visitUuid;
  final String? status;
  final String? checkInTime;
  final int? durationSeconds;
  final String? date;
  final String? visitType;
  final double? distanceM;
  final double? allowedRadiusM;
  final String? checkInPhotoUrl;
  final double? accuracyMeters;
  final String? partyType; // CUSTOMER or DISTRIBUTOR
  final String? distributorUuid;

  VisitDetailsInfo({
    this.visitUuid,
    this.status,
    this.checkInTime,
    this.durationSeconds,
    this.date,
    this.visitType,
    this.distanceM,
    this.allowedRadiusM,
    this.checkInPhotoUrl,
    this.accuracyMeters,
    this.partyType,
    this.distributorUuid,
  });

  factory VisitDetailsInfo.fromJson(Map<String, dynamic> json) {
    return VisitDetailsInfo(
      visitUuid: json['visitUuid']?.toString(),
      status: json['status']?.toString(),
      checkInTime: json['checkInTime']?.toString(),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
      date: json['date']?.toString(),
      visitType: json['visitType']?.toString(),
      distanceM: (json['distanceM'] as num?)?.toDouble(),
      allowedRadiusM: (json['allowedRadiusM'] as num?)?.toDouble(),
      checkInPhotoUrl: json['checkInPhotoUrl']?.toString(),
      accuracyMeters: (json['accuracyMeters'] as num?)?.toDouble(),
      partyType: json['partyType']?.toString(),
      distributorUuid: json['distributorUuid']?.toString(),
    );
  }
}

class CustomerDetailsInfo {
  final String? customerUuid;
  final String? customerCode;
  final String? customerName;
  final String? address;
  final String? contactNumber;
  final String? customerTypeCode;
  final String? customerTypeName;
  final String? customerClass;
  final String? channel;
  final String? shopPhotoUrl;
  final double? savedLatitude;
  final double? savedLongitude;

  CustomerDetailsInfo({
    this.customerUuid,
    this.customerCode,
    this.customerName,
    this.address,
    this.contactNumber,
    this.customerTypeCode,
    this.customerTypeName,
    this.customerClass,
    this.channel,
    this.shopPhotoUrl,
    this.savedLatitude,
    this.savedLongitude,
  });

  factory CustomerDetailsInfo.fromJson(Map<String, dynamic> json) {
    return CustomerDetailsInfo(
      customerUuid: json['customerUuid']?.toString(),
      customerCode: json['customerCode']?.toString(),
      customerName: json['customerName']?.toString(),
      address: json['address']?.toString(),
      contactNumber: json['contactNumber']?.toString(),
      customerTypeCode: json['customerTypeCode']?.toString(),
      customerTypeName: json['customerTypeName']?.toString(),
      customerClass: json['customerClass']?.toString(),
      channel: json['channel']?.toString(),
      shopPhotoUrl: json['shopPhotoUrl']?.toString(),
      savedLatitude: (json['savedLatitude'] as num?)?.toDouble(),
      savedLongitude: (json['savedLongitude'] as num?)?.toDouble(),
    );
  }
}

class DistributorDetailsInfo {
  final String? uuid;
  final String? code;
  final String? name;
  final String? address;
  final String? contact;
  final String? status;
  final double? savedLatitude;
  final double? savedLongitude;
  final Map<String, dynamic>? defaultBranch;

  DistributorDetailsInfo({
    this.uuid,
    this.code,
    this.name,
    this.address,
    this.contact,
    this.status,
    this.savedLatitude,
    this.savedLongitude,
    this.defaultBranch,
  });

  factory DistributorDetailsInfo.fromJson(Map<String, dynamic> json) {
    double? lat;
    double? lng;
    if (json['coordinates'] is Map) {
      final coords = json['coordinates'] as Map;
      lat = (coords['latitude'] as num?)?.toDouble();
      lng = (coords['longitude'] as num?)?.toDouble();
    } else {
      lat = (json['latitude'] as num?)?.toDouble();
      lng = (json['longitude'] as num?)?.toDouble();
    }

    return DistributorDetailsInfo(
      uuid: json['uuid']?.toString() ?? json['distributorUuid']?.toString() ?? json['id']?.toString(),
      code: json['code']?.toString() ?? json['distributorCode']?.toString(),
      name: json['name']?.toString() ?? json['distributorName']?.toString(),
      address: json['address']?.toString(),
      contact: json['contact']?.toString() ?? json['mobile']?.toString(),
      status: json['status']?.toString(),
      savedLatitude: lat,
      savedLongitude: lng,
      defaultBranch: json['defaultBranch'] is Map
          ? Map<String, dynamic>.from(json['defaultBranch'])
          : null,
    );
  }
}

class SalesSummaryInfo {
  final dynamic avgL3mMonthlyValue;
  final dynamic mtdValue;
  final List<dynamic>? monthly;
  final Map<String, dynamic>? lastOrder;

  SalesSummaryInfo({
    this.avgL3mMonthlyValue,
    this.mtdValue,
    this.monthly,
    this.lastOrder,
  });

  factory SalesSummaryInfo.fromJson(Map<String, dynamic> json) {
    return SalesSummaryInfo(
      avgL3mMonthlyValue: json['avgL3mMonthlyValue'],
      mtdValue: json['mtdValue'],
      monthly: json['monthly'] is List ? json['monthly'] : null,
      lastOrder: json['lastOrder'] is Map ? Map<String, dynamic>.from(json['lastOrder']) : null,
    );
  }
}

class LastVisitInfo {
  final String? date;
  final String? executiveName;
  final String? outcome;
  final String? note;
  final dynamic orderValue;

  LastVisitInfo({
    this.date,
    this.executiveName,
    this.outcome,
    this.note,
    this.orderValue,
  });

  factory LastVisitInfo.fromJson(Map<String, dynamic> json) {
    return LastVisitInfo(
      date: json['date']?.toString(),
      executiveName: json['executiveName']?.toString(),
      outcome: json['outcome']?.toString(),
      note: json['note']?.toString(),
      orderValue: json['orderValue'],
    );
  }
}

class FinancialSummaryInfo {
  final dynamic balance;
  final dynamic outstanding;
  final dynamic creditLimit;

  FinancialSummaryInfo({
    this.balance,
    this.outstanding,
    this.creditLimit,
  });

  factory FinancialSummaryInfo.fromJson(Map<String, dynamic> json) {
    return FinancialSummaryInfo(
      balance: json['balance'],
      outstanding: json['outstanding'],
      creditLimit: json['creditLimit'],
    );
  }
}
