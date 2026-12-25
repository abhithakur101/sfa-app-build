class VisitHistoryResponse {
  final bool success;
  final String code;
  final String message;
  final VisitHistoryData? data;

  VisitHistoryResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
  });

  factory VisitHistoryResponse.fromJson(Map<String, dynamic> json) {
    return VisitHistoryResponse(
      success: json['success'] is bool ? json['success'] : (json['success']?.toString().toLowerCase() == 'true'),
      code: json['code']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? VisitHistoryData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class VisitHistoryData {
  final VisitHistorySummary? summary;
  final List<VisitHistoryItem> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;

  VisitHistoryData({
    this.summary,
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  factory VisitHistoryData.fromJson(Map<String, dynamic> json) {
    final rawContent = (json['content'] as List?) ?? (json['items'] as List?) ?? [];
    return VisitHistoryData(
      summary: json['summary'] != null && json['summary'] is Map<String, dynamic>
          ? VisitHistorySummary.fromJson(json['summary'] as Map<String, dynamic>)
          : null,
      content: rawContent
          .whereType<Map<String, dynamic>>()
          .map((e) => VisitHistoryItem.fromJson(e))
          .toList(),
      page: json['page'] is int ? json['page'] : (json['page'] as num?)?.toInt() ?? 0,
      size: json['size'] is int ? json['size'] : (json['size'] as num?)?.toInt() ?? 20,
      totalElements: json['totalElements'] is int
          ? json['totalElements']
          : (json['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: json['totalPages'] is int
          ? json['totalPages']
          : (json['totalPages'] as num?)?.toInt() ?? 0,
      last: json['last'] is bool ? json['last'] : (json['last']?.toString().toLowerCase() == 'true'),
    );
  }
}

class VisitHistorySummary {
  final int totalVisits;
  final int visitsWithOrder;
  final int visitsWithoutOrder;
  final double totalOrderAmount;

  VisitHistorySummary({
    required this.totalVisits,
    required this.visitsWithOrder,
    required this.visitsWithoutOrder,
    required this.totalOrderAmount,
  });

  factory VisitHistorySummary.fromJson(Map<String, dynamic> json) {
    return VisitHistorySummary(
      totalVisits: (json['totalVisits'] as num?)?.toInt() ?? 0,
      visitsWithOrder: (json['visitsWithOrder'] as num?)?.toInt() ?? 0,
      visitsWithoutOrder: (json['visitsWithoutOrder'] as num?)?.toInt() ?? 0,
      totalOrderAmount: (json['totalOrderAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class VisitHistoryItem {
  final String visitUuid;
  final String? visitDate;
  final String visitType; // PLANNED / UNPLANNED
  final String status; // COMPLETED / IN_PROGRESS / MISSED
  final String? checkInTime;
  final String? checkOutTime;
  final String? checkInLocal;
  final String? checkOutLocal;
  final String? companyTimeZone;
  final int? durationSeconds;
  final VisitHistoryOutlet? outlet;
  final String visitResult; // WITH_ORDER / WITHOUT_ORDER
  final int orderCount;
  final double? orderAmount;
  final List<VisitHistoryOrder> orders;

  VisitHistoryItem({
    required this.visitUuid,
    this.visitDate,
    required this.visitType,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
    this.checkInLocal,
    this.checkOutLocal,
    this.companyTimeZone,
    this.durationSeconds,
    this.outlet,
    required this.visitResult,
    required this.orderCount,
    this.orderAmount,
    required this.orders,
  });

  factory VisitHistoryItem.fromJson(Map<String, dynamic> json) {
    final rawOrders = (json['orders'] as List?) ?? [];
    final parsedOrders = rawOrders
        .whereType<Map<String, dynamic>>()
        .map((e) => VisitHistoryOrder.fromJson(e))
        .toList();

    final orderAmountVal = (json['orderAmount'] as num?)?.toDouble();

    final resultStr = json['visitResult']?.toString().toUpperCase() ??
        (parsedOrders.isNotEmpty || (orderAmountVal != null && orderAmountVal > 0)
            ? 'WITH_ORDER'
            : 'WITHOUT_ORDER');

    final String vType = json['visitType']?.toString().toUpperCase() ??
        (json['planned'] == true ? 'PLANNED' : 'UNPLANNED');

    final String vStatus = json['status']?.toString().toUpperCase() ?? 'COMPLETED';

    return VisitHistoryItem(
      visitUuid: json['visitUuid']?.toString() ??
          json['uuid']?.toString() ??
          json['id']?.toString() ??
          '',
      visitDate: json['visitDate']?.toString() ?? json['date']?.toString(),
      visitType: vType,
      status: vStatus,
      checkInTime: json['checkInTime']?.toString() ??
          json['checkIn']?.toString() ??
          json['startedAt']?.toString(),
      checkOutTime: json['checkOutTime']?.toString() ??
          json['checkOut']?.toString() ??
          json['completedAt']?.toString(),
      checkInLocal: json['checkInLocal']?.toString(),
      checkOutLocal: json['checkOutLocal']?.toString(),
      companyTimeZone: json['companyTimeZone']?.toString(),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ??
          (json['duration'] as num?)?.toInt(),
      outlet: json['outlet'] != null && json['outlet'] is Map<String, dynamic>
          ? VisitHistoryOutlet.fromJson(json['outlet'] as Map<String, dynamic>)
          : VisitHistoryOutlet.fromFallbackJson(json),
      visitResult: resultStr,
      orderCount: (json['orderCount'] as num?)?.toInt() ?? parsedOrders.length,
      orderAmount: orderAmountVal,
      orders: parsedOrders,
    );
  }
}

class VisitHistoryOutlet {
  final String customerCode;
  final String shopName;
  final String customerTypeName;
  final String? mobile;
  final String? address;
  final String? city;

  VisitHistoryOutlet({
    required this.customerCode,
    required this.shopName,
    required this.customerTypeName,
    this.mobile,
    this.address,
    this.city,
  });

  factory VisitHistoryOutlet.fromJson(Map<String, dynamic> json) {
    return VisitHistoryOutlet(
      customerCode: json['customerCode']?.toString() ??
          json['code']?.toString() ??
          '',
      shopName: json['shopName']?.toString() ??
          json['customerName']?.toString() ??
          json['outletName']?.toString() ??
          'Unknown Outlet',
      customerTypeName: json['customerTypeName']?.toString() ??
          json['customerType']?.toString() ??
          json['type']?.toString() ??
          'Retailer',
      mobile: json['mobile']?.toString() ??
          json['mobileNumber']?.toString() ??
          json['phone']?.toString(),
      address: json['address']?.toString() ?? json['addr']?.toString(),
      city: json['city']?.toString(),
    );
  }

  factory VisitHistoryOutlet.fromFallbackJson(Map<String, dynamic> json) {
    return VisitHistoryOutlet(
      customerCode: json['customerCode']?.toString() ??
          json['code']?.toString() ??
          '',
      shopName: json['customerName']?.toString() ??
          json['shopName']?.toString() ??
          json['outlet']?.toString() ??
          'Unknown Outlet',
      customerTypeName: json['customerType']?.toString() ??
          json['customerTypeName']?.toString() ??
          'Retailer',
      mobile: json['mobile']?.toString() ?? json['phone']?.toString(),
      address: json['address']?.toString() ?? json['addr']?.toString(),
      city: json['city']?.toString(),
    );
  }
}

class VisitHistoryOrder {
  final String orderNumber;
  final String? orderDate;
  final String status;
  final int itemCount;
  final double amount;

  VisitHistoryOrder({
    required this.orderNumber,
    this.orderDate,
    required this.status,
    required this.itemCount,
    required this.amount,
  });

  factory VisitHistoryOrder.fromJson(Map<String, dynamic> json) {
    return VisitHistoryOrder(
      orderNumber: json['orderNumber']?.toString() ??
          json['no']?.toString() ??
          json['orderNo']?.toString() ??
          '',
      orderDate: json['orderDate']?.toString() ?? json['date']?.toString(),
      status: json['status']?.toString() ?? 'Confirmed',
      itemCount: (json['itemCount'] as num?)?.toInt() ??
          (json['items'] as num?)?.toInt() ??
          0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
