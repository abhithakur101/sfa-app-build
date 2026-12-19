class PlaceOrderRequest {
  final String sfaReference;
  final String clientCreatedAt;
  final String customerUuid;
  final String distributorUuid;
  final String branchUuid;
  final List<OrderItemRequest> items;

  /// Optional: UUID of the active IN_PROGRESS visit for the same customer.
  /// Omitted from the JSON body when null/empty.
  final String? visitUuid;

  PlaceOrderRequest({
    required this.sfaReference,
    required this.clientCreatedAt,
    required this.customerUuid,
    required this.distributorUuid,
    required this.branchUuid,
    required this.items,
    this.visitUuid,
  });

  Map<String, dynamic> toJson() {
    return {
      'sfaReference': sfaReference,
      'clientCreatedAt': clientCreatedAt,
      'customerUuid': customerUuid,
      'distributorUuid': distributorUuid,
      'branchUuid': branchUuid,
      'items': items.map((i) => i.toJson()).toList(),
      if (visitUuid != null && visitUuid!.trim().isNotEmpty)
        'visitUuid': visitUuid!.trim(),
    };
  }
}

class OrderItemRequest {
  final String productUuid;
  final int quantity;

  OrderItemRequest({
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

class PlaceOrderResponse {
  final bool success;
  final String? code;
  final String? message;
  final PlaceOrderData? data;

  PlaceOrderResponse({
    required this.success,
    this.code,
    this.message,
    this.data,
  });

  factory PlaceOrderResponse.fromJson(Map<String, dynamic> json) {
    return PlaceOrderResponse(
      success: json['success'] as bool? ?? (json['data'] != null),
      code: json['code']?.toString(),
      message: json['message']?.toString(),
      data: json['data'] != null ? PlaceOrderData.fromJson(json['data']) : null,
    );
  }
}

class PlaceOrderData {
  final String? orderUuid;
  final String? orderNumber;
  final String? sfaReference;
  final String? status;
  final String? orderDate;
  final String? distributorUuid;
  final String? branchUuid;
  final String? customerUuid;
  final double? totalAmount;
  final double? taxAmount;
  final bool replayed;
  final List<PlaceOrderItemData> items;

  PlaceOrderData({
    this.orderUuid,
    this.orderNumber,
    this.sfaReference,
    this.status,
    this.orderDate,
    this.distributorUuid,
    this.branchUuid,
    this.customerUuid,
    this.totalAmount,
    this.taxAmount,
    this.replayed = false,
    this.items = const [],
  });

  factory PlaceOrderData.fromJson(Map<String, dynamic> json) {
    var rawItems = json['items'] as List? ?? [];
    return PlaceOrderData(
      orderUuid: json['orderUuid']?.toString() ?? json['id']?.toString(),
      orderNumber: json['orderNumber']?.toString() ?? json['orderNo']?.toString(),
      sfaReference: json['sfaReference']?.toString(),
      status: json['status']?.toString() ?? 'PENDING',
      orderDate: json['orderDate']?.toString(),
      distributorUuid: json['distributorUuid']?.toString(),
      branchUuid: json['branchUuid']?.toString(),
      customerUuid: json['customerUuid']?.toString(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      taxAmount: (json['taxAmount'] as num?)?.toDouble(),
      replayed: json['replayed'] as bool? ?? false,
      items: rawItems.map((i) => PlaceOrderItemData.fromJson(i)).toList(),
    );
  }
}

class PlaceOrderItemData {
  final String? productUuid;
  final String? productCode;
  final String? name;
  final String? uomCode;
  final int quantity;
  final double? rate;
  final double? lineTotal;

  PlaceOrderItemData({
    this.productUuid,
    this.productCode,
    this.name,
    this.uomCode,
    required this.quantity,
    this.rate,
    this.lineTotal,
  });

  factory PlaceOrderItemData.fromJson(Map<String, dynamic> json) {
    return PlaceOrderItemData(
      productUuid: json['productUuid']?.toString(),
      productCode: json['productCode']?.toString(),
      name: json['name']?.toString(),
      uomCode: json['uomCode']?.toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      rate: (json['rate'] as num?)?.toDouble(),
      lineTotal: (json['lineTotal'] as num?)?.toDouble(),
    );
  }
}
