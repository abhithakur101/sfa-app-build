class OrderSuppliersResponse {
  final bool success;
  final String? message;
  final String? code;
  final OrderSuppliersData? data;

  OrderSuppliersResponse({
    required this.success,
    this.message,
    this.code,
    this.data,
  });

  factory OrderSuppliersResponse.fromJson(Map<String, dynamic> json) {
    OrderSuppliersData? parsedData;
    if (json['data'] != null) {
      if (json['data'] is Map<String, dynamic>) {
        parsedData = OrderSuppliersData.fromJson(json['data'] as Map<String, dynamic>);
      } else if (json['data'] is List) {
        final list = (json['data'] as List)
            .map((i) => DistributorItem.fromJson(i))
            .toList();
        parsedData = OrderSuppliersData(content: list, totalElements: list.length);
      }
    } else if (json['content'] != null || json['suppliers'] != null) {
      parsedData = OrderSuppliersData.fromJson(json);
    }

    return OrderSuppliersResponse(
      success: json['success'] as bool? ?? true,
      message: json['message']?.toString(),
      code: json['code']?.toString(),
      data: parsedData,
    );
  }
}

class OrderSuppliersData {
  final List<DistributorItem> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  OrderSuppliersData({
    required this.content,
    this.page = 0,
    this.size = 20,
    this.totalElements = 0,
    this.totalPages = 0,
  });

  factory OrderSuppliersData.fromJson(Map<String, dynamic> json) {
    var rawList = json['content'] ?? json['suppliers'] ?? json['distributors'] ?? json['items'];
    List<DistributorItem> items = [];
    if (rawList is List) {
      items = rawList.map((i) => DistributorItem.fromJson(i)).toList();
    }
    return OrderSuppliersData(
      content: items,
      page: (json['page'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 20,
      totalElements: (json['totalElements'] as num?)?.toInt() ?? items.length,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}

class DistributorItem {
  final String distributorUuid;
  final String? distributorCode;
  final String name;
  final DistributorAddress? address;
  final String? mobile;
  final String? status;
  final DefaultBranchInfo? defaultBranch;
  final CreditInfo? credit;
  final bool regionMatch;

  DistributorItem({
    required this.distributorUuid,
    this.distributorCode,
    required this.name,
    this.address,
    this.mobile,
    this.status,
    this.defaultBranch,
    this.credit,
    this.regionMatch = true,
  });

  factory DistributorItem.fromJson(Map<String, dynamic> json) {
    return DistributorItem(
      distributorUuid: json['distributorUuid']?.toString() ?? json['id']?.toString() ?? '',
      distributorCode: json['distributorCode']?.toString() ?? json['code']?.toString(),
      name: json['name']?.toString() ?? json['firmName']?.toString() ?? 'Supplier',
      address: json['address'] != null ? DistributorAddress.fromJson(json['address']) : null,
      mobile: json['mobile']?.toString() ?? json['phone']?.toString() ?? json['contactNumber']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
      defaultBranch: json['defaultBranch'] != null
          ? DefaultBranchInfo.fromJson(json['defaultBranch'])
          : null,
      credit: json['credit'] != null ? CreditInfo.fromJson(json['credit']) : null,
      regionMatch: json['regionMatch'] as bool? ?? true,
    );
  }

  bool get isDisabled => defaultBranch == null || status?.toUpperCase() != 'ACTIVE';

  String get disabledReason {
    if (status?.toUpperCase() != 'ACTIVE') return 'Inactive Supplier';
    if (defaultBranch == null) return 'Default Branch Required';
    return 'Unavailable';
  }

  String get displayAddress {
    if (address != null && address!.displayAddress != 'Address Not Available') {
      return address!.displayAddress;
    }
    return 'Address Not Available';
  }
}

class DistributorAddress {
  final String? line1;
  final String? line2;
  final String? area;
  final String? city;
  final String? state;
  final String? postalCode;

  DistributorAddress({
    this.line1,
    this.line2,
    this.area,
    this.city,
    this.state,
    this.postalCode,
  });

  factory DistributorAddress.fromJson(Map<String, dynamic> json) {
    return DistributorAddress(
      line1: json['line1']?.toString() ?? json['addressLine1']?.toString() ?? json['street']?.toString(),
      line2: json['line2']?.toString() ?? json['addressLine2']?.toString(),
      area: json['area']?.toString() ?? json['locality']?.toString(),
      city: json['city']?.toString() ?? json['district']?.toString(),
      state: json['state']?.toString(),
      postalCode: json['postalCode']?.toString() ?? json['pinCode']?.toString() ?? json['pincode']?.toString(),
    );
  }

  String get displayAddress {
    final parts = [line1, line2, area, city, state, postalCode]
        .where((s) => s != null && s.trim().isNotEmpty)
        .map((s) => s!.trim())
        .toList();
    if (parts.isNotEmpty) return parts.join(', ');
    return 'Address Not Available';
  }
}

class DefaultBranchInfo {
  final String branchUuid;
  final String? branchCode;
  final String name;

  DefaultBranchInfo({
    required this.branchUuid,
    this.branchCode,
    required this.name,
  });

  factory DefaultBranchInfo.fromJson(Map<String, dynamic> json) {
    return DefaultBranchInfo(
      branchUuid: json['branchUuid']?.toString() ?? '',
      branchCode: json['branchCode']?.toString(),
      name: json['name']?.toString() ?? 'Main Branch',
    );
  }
}

class CreditInfo {
  final bool? allowed;
  final dynamic limit;
  final int? days;
  final dynamic available;

  CreditInfo({
    this.allowed,
    this.limit,
    this.days,
    this.available,
  });

  factory CreditInfo.fromJson(Map<String, dynamic> json) {
    return CreditInfo(
      allowed: json['allowed'] as bool?,
      limit: json['limit'],
      days: (json['days'] as num?)?.toInt(),
      available: json['available'],
    );
  }
}
