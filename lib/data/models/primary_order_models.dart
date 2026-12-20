double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

// ==========================================
// 1. Primary Order Supplier Model
// ==========================================
class PrimaryOrderSupplierModel {
  final String supplierUuid;
  final String supplierCode;
  final String name;
  final String? addressLine1;
  final String? addressLine2;
  final String? addressLine3;
  final String? pincode;

  PrimaryOrderSupplierModel({
    required this.supplierUuid,
    required this.supplierCode,
    required this.name,
    this.addressLine1,
    this.addressLine2,
    this.addressLine3,
    this.pincode,
  });

  factory PrimaryOrderSupplierModel.fromJson(Map<String, dynamic> json) {
    return PrimaryOrderSupplierModel(
      supplierUuid: json['supplierUuid']?.toString() ??
          json['uuid']?.toString() ??
          json['id']?.toString() ??
          '',
      supplierCode: json['supplierCode']?.toString() ??
          json['code']?.toString() ??
          json['distributorCode']?.toString() ??
          '',
      name: json['name']?.toString() ??
          json['supplierName']?.toString() ??
          json['firmName']?.toString() ??
          'Supplier',
      addressLine1: json['addressLine1']?.toString() ??
          json['address']?.toString() ??
          json['streetAddress']?.toString() ??
          json['street']?.toString(),
      addressLine2: json['addressLine2']?.toString() ??
          json['city']?.toString() ??
          json['area']?.toString(),
      addressLine3: json['addressLine3']?.toString() ??
          json['state']?.toString() ??
          json['district']?.toString(),
      pincode: json['pincode']?.toString() ??
          json['pinCode']?.toString() ??
          json['postalCode']?.toString() ??
          json['zipCode']?.toString(),
    );
  }

  String get displayName {
    if (supplierCode.isNotEmpty) {
      return '$name ($supplierCode)';
    }
    return name;
  }

  String get fullAddress {
    final parts = [addressLine1, addressLine2, addressLine3, pincode]
        .where((s) => s != null && s.trim().isNotEmpty)
        .map((s) => s!.trim())
        .toList();
    if (parts.isNotEmpty) return parts.join(', ');
    return 'Address Not Available';
  }
}

// ==========================================
// 2. Primary Order Product Model & Response
// ==========================================
class PrimaryOrderProductResponse {
  final bool success;
  final String message;
  final PrimaryOrderProductData data;

  PrimaryOrderProductResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PrimaryOrderProductResponse.fromJson(Map<String, dynamic> json) {
    return PrimaryOrderProductResponse(
      success: json['success'] ?? true,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null
          ? PrimaryOrderProductData.fromJson(json['data'])
          : PrimaryOrderProductData.empty(),
    );
  }
}

class PrimaryOrderProductData {
  final List<PrimaryOrderProductModel> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  PrimaryOrderProductData({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });

  factory PrimaryOrderProductData.empty() {
    return PrimaryOrderProductData(
      content: [],
      page: 0,
      size: 20,
      totalElements: 0,
      totalPages: 0,
    );
  }

  factory PrimaryOrderProductData.fromJson(Map<String, dynamic> json) {
    List<PrimaryOrderProductModel> list = [];
    final itemsJson = json['content'] ?? json['items'] ?? json['products'];
    if (itemsJson is List) {
      list = itemsJson
          .map((item) => PrimaryOrderProductModel.fromJson(item))
          .toList();
    }

    return PrimaryOrderProductData(
      content: list,
      page: _parseInt(json['page']),
      size: _parseInt(json['size']) > 0 ? _parseInt(json['size']) : 20,
      totalElements: _parseInt(json['totalElements']),
      totalPages: _parseInt(json['totalPages']),
    );
  }
}

class PrimaryOrderProductModel {
  final String productUuid;
  final String productCode;
  final String name;
  final double? purchaseRate;
  final double? taxRate;
  final bool orderable;
  final String? size;
  final String? brandName;
  final String? brandUuid;
  final String? oemPartNumber;

  PrimaryOrderProductModel({
    required this.productUuid,
    required this.productCode,
    required this.name,
    this.purchaseRate,
    this.taxRate,
    this.orderable = true,
    this.size,
    this.brandName,
    this.brandUuid,
    this.oemPartNumber,
  });

  factory PrimaryOrderProductModel.fromJson(Map<String, dynamic> json) {
    return PrimaryOrderProductModel(
      productUuid: json['productUuid']?.toString() ?? json['uuid']?.toString() ?? '',
      productCode: json['productCode']?.toString() ?? json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? json['productName']?.toString() ?? 'Product',
      purchaseRate: json['purchaseRate'] != null ? _parseDouble(json['purchaseRate']) : null,
      taxRate: json['taxRate'] != null ? _parseDouble(json['taxRate']) : null,
      orderable: json['orderable'] ?? true,
      size: json['size']?.toString(),
      brandName: json['brandName']?.toString() ?? json['brand']?.toString(),
      brandUuid: json['brandUuid']?.toString(),
      oemPartNumber: json['oemPartNumber']?.toString() ?? json['oemPartNo']?.toString(),
    );
  }
}

// ==========================================
// 3. Primary Order Create Request
// ==========================================
class PrimaryOrderCreateRequest {
  final String clientReference;
  final String distributorUuid;
  final String supplierUuid;
  final String? remarks;
  final List<PrimaryOrderItemRequest> items;

  PrimaryOrderCreateRequest({
    required this.clientReference,
    required this.distributorUuid,
    required this.supplierUuid,
    this.remarks,
    required this.items,
  });

  Map<String, dynamic> toJson() {
    return {
      'clientReference': clientReference,
      'distributorUuid': distributorUuid,
      'supplierUuid': supplierUuid,
      if (remarks != null && remarks!.trim().isNotEmpty) 'remarks': remarks!.trim(),
      'items': items.map((i) => i.toJson()).toList(),
    };
  }
}

class PrimaryOrderItemRequest {
  final String productUuid;
  final int quantity;

  PrimaryOrderItemRequest({
    required this.productUuid,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      'productUuid': productUuid,
      'quantity': quantity,
    };
  }
}

// ==========================================
// 4. Primary Order List Response & Models
// ==========================================
class PrimaryOrderListResponse {
  final bool success;
  final String message;
  final PrimaryOrderListData data;

  PrimaryOrderListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PrimaryOrderListResponse.fromJson(Map<String, dynamic> json) {
    return PrimaryOrderListResponse(
      success: json['success'] ?? true,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null
          ? PrimaryOrderListData.fromJson(json['data'])
          : PrimaryOrderListData.empty(),
    );
  }
}

class PrimaryOrderListData {
  final List<PrimaryOrderSummaryModel> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  PrimaryOrderListData({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });

  factory PrimaryOrderListData.empty() {
    return PrimaryOrderListData(
      content: [],
      page: 0,
      size: 20,
      totalElements: 0,
      totalPages: 0,
    );
  }

  factory PrimaryOrderListData.fromJson(Map<String, dynamic> json) {
    List<PrimaryOrderSummaryModel> list = [];
    final itemsJson = json['content'] ?? json['items'] ?? json['orders'];
    if (itemsJson is List) {
      list = itemsJson
          .map((item) => PrimaryOrderSummaryModel.fromJson(item))
          .toList();
    } else if (json is List) {
      list = (json as List)
          .map((item) => PrimaryOrderSummaryModel.fromJson(item))
          .toList();
    }

    return PrimaryOrderListData(
      content: list,
      page: _parseInt(json['page']),
      size: _parseInt(json['size']) > 0 ? _parseInt(json['size']) : 20,
      totalElements: _parseInt(json['totalElements']),
      totalPages: _parseInt(json['totalPages']),
    );
  }
}

class PrimaryOrderSummaryModel {
  final String orderUuid;
  final String orderNumber;
  final String orderDate;
  final String distributorName;
  final String supplierName;
  final int totalQuantity;
  final int itemCount;
  final double totalAmount;
  final String status;
  final String? sapSyncStatus;
  final bool replayed;

  PrimaryOrderSummaryModel({
    required this.orderUuid,
    required this.orderNumber,
    required this.orderDate,
    required this.distributorName,
    required this.supplierName,
    required this.totalQuantity,
    required this.itemCount,
    required this.totalAmount,
    required this.status,
    this.sapSyncStatus,
    this.replayed = false,
  });

  factory PrimaryOrderSummaryModel.fromJson(Map<String, dynamic> json) {
    String distName = 'Distributor';
    if (json['distributor'] is Map) {
      distName = json['distributor']['name']?.toString() ?? 'Distributor';
    } else if (json['distributor'] != null) {
      distName = json['distributor'].toString();
    }

    String suppName = 'Supplier';
    if (json['supplier'] is Map) {
      suppName = json['supplier']['name']?.toString() ?? 'Supplier';
    } else if (json['supplier'] != null) {
      suppName = json['supplier'].toString();
    }

    return PrimaryOrderSummaryModel(
      orderUuid: json['orderUuid']?.toString() ?? json['uuid']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString() ?? json['orderNo']?.toString() ?? '',
      orderDate: json['orderDate']?.toString() ?? json['createdAt']?.toString() ?? '',
      distributorName: distName,
      supplierName: suppName,
      totalQuantity: _parseInt(json['totalQuantity']),
      itemCount: _parseInt(json['itemCount']),
      totalAmount: _parseDouble(json['totalAmount']),
      status: json['status']?.toString() ?? 'SUBMITTED',
      sapSyncStatus: json['sapSyncStatus']?.toString(),
      replayed: json['replayed'] ?? false,
    );
  }
}

// ==========================================
// 5. Primary Order Detail Response & Models
// ==========================================
class PrimaryOrderDetailResponse {
  final bool success;
  final String message;
  final PrimaryOrderDetailModel data;

  PrimaryOrderDetailResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PrimaryOrderDetailResponse.fromJson(Map<String, dynamic> json) {
    final dataJson = json['data'] is Map<String, dynamic> ? json['data'] : json;
    return PrimaryOrderDetailResponse(
      success: json['success'] ?? true,
      message: json['message']?.toString() ?? '',
      data: PrimaryOrderDetailModel.fromJson(dataJson),
    );
  }
}

class PrimaryOrderDetailModel {
  final String orderUuid;
  final String orderNumber;
  final String orderDate;
  final String distributorName;
  final String supplierName;
  final int totalQuantity;
  final int itemCount;
  final double totalAmount;
  final double? grossAmount;
  final double? discountAmount;
  final double? taxAmount;
  final String? sapOrderReference;
  final String? clientReference;
  final String? remarks;
  final String? status;
  final String? sourceChannel;
  final String? createdAt;
  final String? updatedAt;
  final List<PrimaryOrderItemDetailModel> items;
  final List<PrimaryOrderStatusHistoryModel> statusHistory;
  final dynamic changeRequests;

  PrimaryOrderDetailModel({
    required this.orderUuid,
    required this.orderNumber,
    required this.orderDate,
    required this.distributorName,
    required this.supplierName,
    required this.totalQuantity,
    required this.itemCount,
    required this.totalAmount,
    this.grossAmount,
    this.discountAmount,
    this.taxAmount,
    this.sapOrderReference,
    this.clientReference,
    this.remarks,
    this.status,
    this.sourceChannel,
    this.createdAt,
    this.updatedAt,
    required this.items,
    required this.statusHistory,
    this.changeRequests,
  });

  factory PrimaryOrderDetailModel.fromJson(Map<String, dynamic> json) {
    String distName = 'Distributor';
    if (json['distributor'] is Map) {
      distName = json['distributor']['name']?.toString() ?? 'Distributor';
    } else if (json['distributor'] != null) {
      distName = json['distributor'].toString();
    }

    String suppName = 'Supplier';
    if (json['supplier'] is Map) {
      suppName = json['supplier']['name']?.toString() ?? 'Supplier';
    } else if (json['supplier'] != null) {
      suppName = json['supplier'].toString();
    }

    List<PrimaryOrderItemDetailModel> itemList = [];
    if (json['items'] is List) {
      itemList = (json['items'] as List)
          .map((i) => PrimaryOrderItemDetailModel.fromJson(i))
          .toList();
    }

    List<PrimaryOrderStatusHistoryModel> historyList = [];
    if (json['statusHistory'] is List) {
      historyList = (json['statusHistory'] as List)
          .map((i) => PrimaryOrderStatusHistoryModel.fromJson(i))
          .toList();
    }

    return PrimaryOrderDetailModel(
      orderUuid: json['orderUuid']?.toString() ?? json['uuid']?.toString() ?? '',
      orderNumber: json['orderNumber']?.toString() ?? '',
      orderDate: json['orderDate']?.toString() ?? '',
      distributorName: distName,
      supplierName: suppName,
      totalQuantity: _parseInt(json['totalQuantity']),
      itemCount: _parseInt(json['itemCount'] ?? itemList.length),
      totalAmount: _parseDouble(json['totalAmount']),
      grossAmount: json['grossAmount'] != null ? _parseDouble(json['grossAmount']) : null,
      discountAmount: json['discountAmount'] != null ? _parseDouble(json['discountAmount']) : null,
      taxAmount: json['taxAmount'] != null ? _parseDouble(json['taxAmount']) : null,
      sapOrderReference: json['sapOrderReference']?.toString(),
      clientReference: json['clientReference']?.toString(),
      remarks: json['remarks']?.toString(),
      status: json['status']?.toString() ?? 'SUBMITTED',
      sourceChannel: json['sourceChannel']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
      items: itemList,
      statusHistory: historyList,
      changeRequests: json['changeRequests'],
    );
  }
}

class PrimaryOrderItemDetailModel {
  final int? lineNo;
  final String productUuid;
  final String productCode;
  final String productName;
  final int orderedQuantity;
  final double? unitPrice;
  final double? discount;
  final double? taxRate;
  final double? taxAmount;
  final double? lineTotal;

  PrimaryOrderItemDetailModel({
    this.lineNo,
    required this.productUuid,
    required this.productCode,
    required this.productName,
    required this.orderedQuantity,
    this.unitPrice,
    this.discount,
    this.taxRate,
    this.taxAmount,
    this.lineTotal,
  });

  factory PrimaryOrderItemDetailModel.fromJson(Map<String, dynamic> json) {
    return PrimaryOrderItemDetailModel(
      lineNo: json['lineNo'] != null ? _parseInt(json['lineNo']) : null,
      productUuid: json['productUuid']?.toString() ?? '',
      productCode: json['productCode']?.toString() ?? '',
      productName: json['productName']?.toString() ?? 'Product',
      orderedQuantity: _parseInt(json['orderedQuantity'] ?? json['quantity']),
      unitPrice: json['unitPrice'] != null ? _parseDouble(json['unitPrice']) : null,
      discount: json['discount'] != null ? _parseDouble(json['discount']) : null,
      taxRate: json['taxRate'] != null ? _parseDouble(json['taxRate']) : null,
      taxAmount: json['taxAmount'] != null ? _parseDouble(json['taxAmount']) : null,
      lineTotal: json['lineTotal'] != null ? _parseDouble(json['lineTotal']) : null,
    );
  }
}

class PrimaryOrderStatusHistoryModel {
  final String? previousStatus;
  final String? currentStatus;
  final String? changedBy;
  final String? reason;
  final String? changedAt;

  PrimaryOrderStatusHistoryModel({
    this.previousStatus,
    this.currentStatus,
    this.changedBy,
    this.reason,
    this.changedAt,
  });

  factory PrimaryOrderStatusHistoryModel.fromJson(Map<String, dynamic> json) {
    return PrimaryOrderStatusHistoryModel(
      previousStatus: json['previousStatus']?.toString(),
      currentStatus: json['currentStatus']?.toString(),
      changedBy: json['changedBy']?.toString(),
      reason: json['reason']?.toString(),
      changedAt: json['changedAt']?.toString(),
    );
  }
}
