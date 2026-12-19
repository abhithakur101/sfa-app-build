/// Models for GET /api/v1/sfa/visits/history. All parsing is null-safe and
/// tolerates missing fields.

double? _toDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

int _toInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? fallback;
}

String? _toStr(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

class VisitHistoryOutlet {
  final String? customerUuid;
  final String? customerCode;
  final String shopName;
  final String? customerTypeCode;
  final String? customerTypeName;
  final String? contactPerson;
  final String? mobile;
  final String? address;
  final String? city;
  final String? pincode;

  VisitHistoryOutlet({
    this.customerUuid,
    this.customerCode,
    required this.shopName,
    this.customerTypeCode,
    this.customerTypeName,
    this.contactPerson,
    this.mobile,
    this.address,
    this.city,
    this.pincode,
  });

  factory VisitHistoryOutlet.fromJson(Map<String, dynamic> json) {
    return VisitHistoryOutlet(
      customerUuid: _toStr(json['customerUuid']),
      customerCode: _toStr(json['customerCode']),
      shopName: _toStr(json['shopName']) ?? '-',
      customerTypeCode: _toStr(json['customerTypeCode']),
      customerTypeName: _toStr(json['customerTypeName']),
      contactPerson: _toStr(json['contactPerson']),
      mobile: _toStr(json['mobile']),
      address: _toStr(json['address']),
      city: _toStr(json['city']),
      pincode: _toStr(json['pincode']),
    );
  }

  /// Address, falling back to city; null when both are missing.
  String? get locationText => address ?? city;
}

class VisitHistoryOrder {
  final String? orderUuid;
  final String? orderNumber;
  final String? orderDate;
  final String? status;
  final int itemCount;
  final double amount;

  VisitHistoryOrder({
    this.orderUuid,
    this.orderNumber,
    this.orderDate,
    this.status,
    this.itemCount = 0,
    this.amount = 0,
  });

  factory VisitHistoryOrder.fromJson(Map<String, dynamic> json) {
    return VisitHistoryOrder(
      orderUuid: _toStr(json['orderUuid']),
      orderNumber: _toStr(json['orderNumber']),
      orderDate: _toStr(json['orderDate']),
      status: _toStr(json['status']),
      itemCount: _toInt(json['itemCount']),
      amount: _toDouble(json['amount']) ?? 0,
    );
  }
}

class VisitHistoryItem {
  final String? visitUuid;
  final String visitDate; // yyyy-MM-dd
  final String? visitType; // PLANNED | UNPLANNED
  final String? status; // COMPLETED | IN_PROGRESS
  final DateTime? checkInTime; // parsed as UTC instant
  final DateTime? checkOutTime;
  final int? durationSeconds;
  final VisitHistoryOutlet outlet;
  final String visitResult; // WITH_ORDER | WITHOUT_ORDER
  final int orderCount;
  final double? orderAmount;
  final List<VisitHistoryOrder> orders;
  final String? noOrderReason;

  VisitHistoryItem({
    this.visitUuid,
    required this.visitDate,
    this.visitType,
    this.status,
    this.checkInTime,
    this.checkOutTime,
    this.durationSeconds,
    required this.outlet,
    required this.visitResult,
    this.orderCount = 0,
    this.orderAmount,
    this.orders = const [],
    this.noOrderReason,
  });

  bool get hasOrder => visitResult.toUpperCase() == 'WITH_ORDER';
  bool get isPlanned => (visitType ?? '').toUpperCase() == 'PLANNED';

  factory VisitHistoryItem.fromJson(Map<String, dynamic> json) {
    final outletJson = json['outlet'];
    final ordersJson = json['orders'];
    return VisitHistoryItem(
      visitUuid: _toStr(json['visitUuid']),
      visitDate: _toStr(json['visitDate']) ?? '',
      visitType: _toStr(json['visitType']),
      status: _toStr(json['status']),
      checkInTime: _parseInstant(json['checkInTime']),
      checkOutTime: _parseInstant(json['checkOutTime']),
      durationSeconds:
          json['durationSeconds'] == null ? null : _toInt(json['durationSeconds']),
      outlet: outletJson is Map
          ? VisitHistoryOutlet.fromJson(Map<String, dynamic>.from(outletJson))
          : VisitHistoryOutlet(shopName: '-'),
      visitResult: _toStr(json['visitResult']) ?? 'WITHOUT_ORDER',
      orderCount: _toInt(json['orderCount']),
      orderAmount: _toDouble(json['orderAmount']),
      orders: ordersJson is List
          ? ordersJson
              .whereType<Map>()
              .map((e) => VisitHistoryOrder.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      noOrderReason: _toStr(json['noOrderReason']),
    );
  }

  static DateTime? _parseInstant(dynamic v) {
    final s = _toStr(v);
    if (s == null) return null;
    return DateTime.tryParse(s);
  }
}

class VisitHistorySummary {
  final int totalVisits;
  final int visitsWithOrder;
  final int visitsWithoutOrder;
  final double totalOrderAmount;

  VisitHistorySummary({
    this.totalVisits = 0,
    this.visitsWithOrder = 0,
    this.visitsWithoutOrder = 0,
    this.totalOrderAmount = 0,
  });

  factory VisitHistorySummary.fromJson(Map<String, dynamic> json) {
    return VisitHistorySummary(
      totalVisits: _toInt(json['totalVisits']),
      visitsWithOrder: _toInt(json['visitsWithOrder']),
      visitsWithoutOrder: _toInt(json['visitsWithoutOrder']),
      totalOrderAmount: _toDouble(json['totalOrderAmount']) ?? 0,
    );
  }
}

class VisitHistoryData {
  final VisitHistorySummary summary;
  final List<VisitHistoryItem> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  VisitHistoryData({
    required this.summary,
    required this.content,
    this.page = 0,
    this.size = 20,
    this.totalElements = 0,
    this.totalPages = 0,
  });

  factory VisitHistoryData.fromJson(Map<String, dynamic> json) {
    final summaryJson = json['summary'];
    final contentJson = json['content'];
    return VisitHistoryData(
      summary: summaryJson is Map
          ? VisitHistorySummary.fromJson(Map<String, dynamic>.from(summaryJson))
          : VisitHistorySummary(),
      content: contentJson is List
          ? contentJson
              .whereType<Map>()
              .map((e) => VisitHistoryItem.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <VisitHistoryItem>[],
      page: _toInt(json['page']),
      size: _toInt(json['size'], 20),
      totalElements: _toInt(json['totalElements']),
      totalPages: _toInt(json['totalPages']),
    );
  }
}

class VisitHistoryResponse {
  final bool success;
  final String? message;
  final String? code;
  final VisitHistoryData? data;

  VisitHistoryResponse({
    required this.success,
    this.message,
    this.code,
    this.data,
  });

  factory VisitHistoryResponse.fromJson(Map<String, dynamic> json) {
    final d = json['data'];
    return VisitHistoryResponse(
      success: json['success'] ?? true,
      message: _toStr(json['message']),
      code: _toStr(json['code']),
      data: d is Map ? VisitHistoryData.fromJson(Map<String, dynamic>.from(d)) : null,
    );
  }
}
