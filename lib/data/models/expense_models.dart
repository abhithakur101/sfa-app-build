/// Helper function to parse double safely from num or String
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
// A0. Eligible Plans Response & Models
// ==========================================
class EligiblePlansResponse {
  final bool success;
  final String message;
  final List<EligiblePlanModel> data;

  EligiblePlansResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory EligiblePlansResponse.fromJson(Map<String, dynamic> json) {
    List<EligiblePlanModel> list = [];
    if (json['data'] is List) {
      list = (json['data'] as List)
          .map((item) => EligiblePlanModel.fromJson(item))
          .toList();
    }
    return EligiblePlansResponse(
      success: json['success'] ?? true,
      message: json['message'] ?? '',
      data: list,
    );
  }
}

class EligiblePlanModel {
  final String planUuid;
  final String planReference;
  final String planType; // LOCAL, OUTSTATION
  final String fromDate; // YYYY-MM-DD
  final String toDate; // YYYY-MM-DD
  final int customerCount;
  final String? destination;

  EligiblePlanModel({
    required this.planUuid,
    required this.planReference,
    required this.planType,
    required this.fromDate,
    required this.toDate,
    required this.customerCount,
    this.destination,
  });

  factory EligiblePlanModel.fromJson(Map<String, dynamic> json) {
    return EligiblePlanModel(
      planUuid: json['planUuid']?.toString() ?? json['uuid']?.toString() ?? json['id']?.toString() ?? '',
      planReference: json['planReference']?.toString() ?? json['reference']?.toString() ?? '',
      planType: json['planType']?.toString() ?? 'LOCAL',
      fromDate: json['fromDate']?.toString() ?? '',
      toDate: json['toDate']?.toString() ?? '',
      customerCount: _parseInt(json['customerCount'] ?? json['customersCount']),
      destination: json['destination']?.toString(),
    );
  }

  static String _formatDateString(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      return "${dt.day} ${months[dt.month - 1]} ${dt.year}";
    } catch (_) {
      return dateStr;
    }
  }

  String get displayText {
    final type = planType.toUpperCase();
    final custText = "$customerCount ${customerCount == 1 ? 'customer' : 'customers'}";

    if (fromDate.isNotEmpty && toDate.isNotEmpty && fromDate != toDate) {
      try {
        final fDt = DateTime.parse(fromDate);
        final tDt = DateTime.parse(toDate);
        final months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
        ];
        String rangeStr;
        if (fDt.year == tDt.year) {
          if (fDt.month == tDt.month) {
            rangeStr = "${fDt.day} ${months[fDt.month - 1]} to ${tDt.day} ${months[tDt.month - 1]} ${tDt.year}";
          } else {
            rangeStr = "${fDt.day} ${months[fDt.month - 1]} to ${tDt.day} ${months[tDt.month - 1]} ${tDt.year}";
          }
        } else {
          rangeStr = "${fDt.day} ${months[fDt.month - 1]} ${fDt.year} to ${tDt.day} ${months[tDt.month - 1]} ${tDt.year}";
        }
        return "$type - $rangeStr - $custText";
      } catch (_) {}
    }

    final formattedFrom = _formatDateString(fromDate);
    return "$type - $formattedFrom - $custText";
  }
}

class ExpensePlanInfoModel {
  final String planUuid;
  final String? planReference;
  final String? planType;
  final String? fromDate;
  final String? toDate;
  final String? destination;

  ExpensePlanInfoModel({
    required this.planUuid,
    this.planReference,
    this.planType,
    this.fromDate,
    this.toDate,
    this.destination,
  });

  factory ExpensePlanInfoModel.fromJson(Map<String, dynamic> json) {
    return ExpensePlanInfoModel(
      planUuid: json['planUuid']?.toString() ?? json['uuid']?.toString() ?? '',
      planReference: json['planReference']?.toString(),
      planType: json['planType']?.toString(),
      fromDate: json['fromDate']?.toString(),
      toDate: json['toDate']?.toString(),
      destination: json['destination']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'planUuid': planUuid,
      if (planReference != null) 'planReference': planReference,
      if (planType != null) 'planType': planType,
      if (fromDate != null) 'fromDate': fromDate,
      if (toDate != null) 'toDate': toDate,
      if (destination != null) 'destination': destination,
    };
  }
}

// ==========================================
// A. Expense Form Options Response
// ==========================================
class ExpenseFormOptionsResponse {
  final bool success;
  final String message;
  final String? code;
  final ExpenseFormOptionsData data;

  ExpenseFormOptionsResponse({
    required this.success,
    required this.message,
    this.code,
    required this.data,
  });

  factory ExpenseFormOptionsResponse.fromJson(Map<String, dynamic> json) {
    return ExpenseFormOptionsResponse(
      success: json['success'] ?? true,
      message: json['message'] ?? '',
      code: json['code']?.toString(),
      data: json['data'] != null
          ? ExpenseFormOptionsData.fromJson(json['data'])
          : ExpenseFormOptionsData.empty(),
    );
  }
}

class ExpenseFormOptionsData {
  final List<String> claimTypes;
  final List<String> expenseTypes;
  final List<String> travelModes;
  final List<String> travelClasses;
  final List<String> roomTypes;
  final List<String> mealTypes;
  final List<String> vehicleTypes;
  final List<String> fuelTypes;
  final int maxClaimDays;
  final int maxDocuments;
  final int maxDocumentBytes;

  ExpenseFormOptionsData({
    required this.claimTypes,
    required this.expenseTypes,
    required this.travelModes,
    required this.travelClasses,
    required this.roomTypes,
    required this.mealTypes,
    required this.vehicleTypes,
    required this.fuelTypes,
    required this.maxClaimDays,
    required this.maxDocuments,
    required this.maxDocumentBytes,
  });

  factory ExpenseFormOptionsData.empty() {
    return ExpenseFormOptionsData(
      claimTypes: ['LOCAL', 'OUTSTATION'],
      expenseTypes: [
        'TRAVEL',
        'LODGING',
        'FOOD_MEAL',
        'DAILY_ALLOWANCE',
        'FUEL',
        'LOCAL_CONVEYANCE',
        'OTHER'
      ],
      travelModes: ['TRAIN', 'BUS', 'FLIGHT', 'CAR', 'TAXI', 'AUTO', 'BIKE', 'OTHER'],
      travelClasses: [
        'ECONOMY',
        'SLEEPER',
        'AC_3_TIER',
        'AC_2_TIER',
        'AC_1_TIER',
        'BUSINESS',
        'GENERAL'
      ],
      roomTypes: ['SINGLE', 'DOUBLE', 'DELUXE', 'SUITE', 'DORMITORY'],
      mealTypes: ['BREAKFAST', 'LUNCH', 'DINNER', 'SNACKS'],
      vehicleTypes: ['TWO_WHEELER', 'THREE_WHEELER', 'FOUR_WHEELER'],
      fuelTypes: ['PETROL', 'DIESEL', 'CNG', 'ELECTRIC'],
      maxClaimDays: 31,
      maxDocuments: 10,
      maxDocumentBytes: 5242880,
    );
  }

  factory ExpenseFormOptionsData.fromJson(Map<String, dynamic> json) {
    List<String> listFrom(dynamic src, List<String> fallback) {
      if (src is List) return src.map((e) => e.toString()).toList();
      return fallback;
    }

    return ExpenseFormOptionsData(
      claimTypes: listFrom(json['claimTypes'], ['LOCAL', 'OUTSTATION']),
      expenseTypes: listFrom(json['expenseTypes'], [
        'TRAVEL',
        'LODGING',
        'FOOD_MEAL',
        'DAILY_ALLOWANCE',
        'FUEL',
        'LOCAL_CONVEYANCE',
        'OTHER'
      ]),
      travelModes: listFrom(json['travelModes'], [
        'TRAIN', 'BUS', 'FLIGHT', 'CAR', 'TAXI', 'AUTO', 'BIKE', 'OTHER'
      ]),
      travelClasses: listFrom(json['travelClasses'], [
        'ECONOMY', 'SLEEPER', 'AC_3_TIER', 'AC_2_TIER', 'AC_1_TIER', 'BUSINESS', 'GENERAL'
      ]),
      roomTypes: listFrom(json['roomTypes'], ['SINGLE', 'DOUBLE', 'DELUXE', 'SUITE', 'DORMITORY']),
      mealTypes: listFrom(json['mealTypes'], ['BREAKFAST', 'LUNCH', 'DINNER', 'SNACKS']),
      vehicleTypes: listFrom(json['vehicleTypes'], ['TWO_WHEELER', 'THREE_WHEELER', 'FOUR_WHEELER']),
      fuelTypes: listFrom(json['fuelTypes'], ['PETROL', 'DIESEL', 'CNG', 'ELECTRIC']),
      maxClaimDays: _parseInt(json['maxClaimDays']) > 0 ? _parseInt(json['maxClaimDays']) : 31,
      maxDocuments: _parseInt(json['maxDocuments']) > 0 ? _parseInt(json['maxDocuments']) : 10,
      maxDocumentBytes: _parseInt(json['maxDocumentBytes']) > 0
          ? _parseInt(json['maxDocumentBytes'])
          : 5242880,
    );
  }
}

// ==========================================
// B. Expense Categories Response
// ==========================================
class ExpenseCategoriesResponse {
  final bool success;
  final String message;
  final List<ExpenseCategoryModel> data;

  ExpenseCategoriesResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ExpenseCategoriesResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'] is List
        ? (json['data'] as List)
            .map((item) => ExpenseCategoryModel.fromJson(item))
            .toList()
        : <ExpenseCategoryModel>[];
    return ExpenseCategoriesResponse(
      success: json['success'] ?? true,
      message: json['message'] ?? '',
      data: list,
    );
  }
}

class ExpenseCategoryModel {
  final String code;
  final String name;

  ExpenseCategoryModel({required this.code, required this.name});

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryModel(
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

// ==========================================
// C. Expense Limits Response
// ==========================================
class ExpenseLimitsResponse {
  final bool success;
  final String message;
  final List<ExpenseLimitData> data;

  ExpenseLimitsResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ExpenseLimitsResponse.fromJson(Map<String, dynamic> json) {
    final list = json['data'] is List
        ? (json['data'] as List)
            .map((item) => ExpenseLimitData.fromJson(item))
            .toList()
        : <ExpenseLimitData>[];
    return ExpenseLimitsResponse(
      success: json['success'] ?? true,
      message: json['message'] ?? '',
      data: list,
    );
  }
}

class ExpenseLimitData {
  final String categoryCode;
  final double? maxAmount;
  final String? limitAction; // BLOCK, WARN, NONE
  final bool requiresException;
  final String? description;

  ExpenseLimitData({
    required this.categoryCode,
    this.maxAmount,
    this.limitAction,
    this.requiresException = false,
    this.description,
  });

  factory ExpenseLimitData.fromJson(Map<String, dynamic> json) {
    return ExpenseLimitData(
      categoryCode: json['categoryCode']?.toString() ?? '',
      maxAmount: json['maxAmount'] != null ? _parseDouble(json['maxAmount']) : null,
      limitAction: json['limitAction']?.toString(),
      requiresException: json['requiresException'] ?? false,
      description: json['description']?.toString(),
    );
  }
}

// ==========================================
// D. Expense Claims Listing Response & Models
// ==========================================
class ExpenseClaimListResponse {
  final bool success;
  final String message;
  final ExpenseClaimListData data;

  ExpenseClaimListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ExpenseClaimListResponse.fromJson(Map<String, dynamic> json) {
    return ExpenseClaimListResponse(
      success: json['success'] ?? true,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? ExpenseClaimListData.fromJson(json['data'])
          : ExpenseClaimListData.empty(),
    );
  }
}

class ExpenseClaimListData {
  final List<ExpenseClaimSummaryModel> claims;
  final StatusCountsModel counts;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;

  ExpenseClaimListData({
    required this.claims,
    required this.counts,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  factory ExpenseClaimListData.empty() {
    return ExpenseClaimListData(
      claims: [],
      counts: StatusCountsModel.empty(),
      page: 0,
      size: 20,
      totalElements: 0,
      totalPages: 0,
      last: true,
    );
  }

  factory ExpenseClaimListData.fromJson(Map<String, dynamic> json) {
    List<ExpenseClaimSummaryModel> claimsList = [];
    final claimsJson = json['claims'] ?? json['content'] ?? json['items'];
    if (claimsJson is List) {
      claimsList = claimsJson
          .map((item) => ExpenseClaimSummaryModel.fromJson(item))
          .toList();
    }

    return ExpenseClaimListData(
      claims: claimsList,
      counts: json['counts'] != null
          ? StatusCountsModel.fromJson(json['counts'])
          : StatusCountsModel.empty(),
      page: _parseInt(json['page'] ?? json['number']),
      size: _parseInt(json['size']) > 0 ? _parseInt(json['size']) : 20,
      totalElements: _parseInt(json['totalElements']),
      totalPages: _parseInt(json['totalPages']),
      last: json['last'] ?? true,
    );
  }
}

class StatusCountsModel {
  final int all;
  final int pending;
  final int approved;
  final int rejected;
  final int cancelled;

  StatusCountsModel({
    required this.all,
    required this.pending,
    required this.approved,
    required this.rejected,
    required this.cancelled,
  });

  factory StatusCountsModel.empty() {
    return StatusCountsModel(
      all: 0,
      pending: 0,
      approved: 0,
      rejected: 0,
      cancelled: 0,
    );
  }

  factory StatusCountsModel.fromJson(Map<String, dynamic> json) {
    final p = _parseInt(json['PENDING'] ?? json['pending']);
    final a = _parseInt(json['APPROVED'] ?? json['approved']);
    final r = _parseInt(json['REJECTED'] ?? json['rejected']);
    final c = _parseInt(json['CANCELLED'] ?? json['cancelled']);
    final total = _parseInt(json['ALL'] ?? json['all']);

    return StatusCountsModel(
      all: total > 0 ? total : (p + a + r + c),
      pending: p,
      approved: a,
      rejected: r,
      cancelled: c,
    );
  }

  int getCountForStatus(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return pending;
      case 'APPROVED':
        return approved;
      case 'REJECTED':
        return rejected;
      case 'CANCELLED':
        return cancelled;
      case 'ALL':
      default:
        return all;
    }
  }
}

class ExpenseClaimSummaryModel {
  final String claimUuid;
  final String claimNumber;
  final String claimType; // LOCAL, OUTSTATION
  final String status; // PENDING_MANAGER, PENDING_ADMIN, SENT_BACK, APPROVED, PAID, REJECTED, CANCELLED
  final String statusLabel;
  final String statusGroup; // PENDING, APPROVED, REJECTED, CANCELLED
  final String fromDate;
  final String toDate;
  final String? location;
  final String travelPurpose;
  final double totalAmount;
  final int expenseCount;
  final int documentCount;
  final String? title;
  final List<String> expenseTypes;
  final List<String> placesToVisit;
  final List<DocumentItemModel> documents;
  final ExpensePlanInfoModel? plan;

  ExpenseClaimSummaryModel({
    required this.claimUuid,
    required this.claimNumber,
    required this.claimType,
    required this.status,
    required this.statusLabel,
    required this.statusGroup,
    required this.fromDate,
    required this.toDate,
    this.location,
    required this.travelPurpose,
    required this.totalAmount,
    required this.expenseCount,
    required this.documentCount,
    this.title,
    required this.expenseTypes,
    required this.placesToVisit,
    required this.documents,
    this.plan,
  });

  factory ExpenseClaimSummaryModel.fromJson(Map<String, dynamic> json) {
    List<String> parseStringList(dynamic src) {
      if (src is List) return src.map((e) => e.toString()).toList();
      if (src is String && src.isNotEmpty) {
        return src.split(',').map((e) => e.trim()).toList();
      }
      return [];
    }

    List<DocumentItemModel> docs = [];
    if (json['documents'] is List) {
      docs = (json['documents'] as List)
          .map((item) => DocumentItemModel.fromJson(item))
          .toList();
    }

    final rawStatus = json['status']?.toString() ?? 'PENDING_MANAGER';
    final rawStatusGroup = json['statusGroup']?.toString() ?? _deriveStatusGroup(rawStatus);
    final rawStatusLabel = json['statusLabel']?.toString() ?? _formatStatusLabel(rawStatus);

    ExpensePlanInfoModel? parsedPlan;
    if (json['plan'] != null && json['plan'] is Map<String, dynamic>) {
      parsedPlan = ExpensePlanInfoModel.fromJson(json['plan']);
    }

    return ExpenseClaimSummaryModel(
      claimUuid: json['claimUuid']?.toString() ?? json['uuid']?.toString() ?? json['id']?.toString() ?? '',
      claimNumber: json['claimNumber']?.toString() ?? '',
      claimType: json['claimType']?.toString() ?? 'LOCAL',
      status: rawStatus,
      statusLabel: rawStatusLabel,
      statusGroup: rawStatusGroup,
      fromDate: json['fromDate']?.toString() ?? '',
      toDate: json['toDate']?.toString() ?? '',
      location: json['location']?.toString() ?? json['placesToVisit']?.toString(),
      travelPurpose: json['travelPurpose']?.toString() ?? json['purpose']?.toString() ?? '',
      totalAmount: _parseDouble(json['totalAmount'] ?? json['amount']),
      expenseCount: _parseInt(json['expenseCount']),
      documentCount: _parseInt(json['documentCount'] ?? docs.length),
      title: json['title']?.toString(),
      expenseTypes: parseStringList(json['expenseTypes'] ?? json['categories']),
      placesToVisit: parseStringList(json['placesToVisit'] ?? json['location']),
      documents: docs,
      plan: parsedPlan,
    );
  }

  static String _deriveStatusGroup(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING_MANAGER':
      case 'PENDING_ADMIN':
      case 'SENT_BACK':
      case 'PENDING':
        return 'PENDING';
      case 'APPROVED':
      case 'PAID':
        return 'APPROVED';
      case 'REJECTED':
        return 'REJECTED';
      case 'CANCELLED':
        return 'CANCELLED';
      default:
        return 'PENDING';
    }
  }

  static String _formatStatusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING_MANAGER':
        return 'Pending Manager';
      case 'PENDING_ADMIN':
        return 'Pending Admin';
      case 'SENT_BACK':
        return 'Sent Back';
      case 'APPROVED':
        return 'Approved';
      case 'PAID':
        return 'Paid';
      case 'REJECTED':
        return 'Rejected';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  String get dateRange => "$fromDate – $toDate";
}

// ==========================================
// E. Expense Claim Detail Response & Models
// ==========================================
class ExpenseClaimDetailResponse {
  final bool success;
  final String message;
  final ExpenseClaimDetailModel data;

  ExpenseClaimDetailResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ExpenseClaimDetailResponse.fromJson(Map<String, dynamic> json) {
    // Note: Detail response is flat under 'data'
    final dataJson = json['data'] is Map<String, dynamic> ? json['data'] : json;
    return ExpenseClaimDetailResponse(
      success: json['success'] ?? true,
      message: json['message'] ?? '',
      data: ExpenseClaimDetailModel.fromJson(dataJson),
    );
  }
}

class ExpenseClaimDetailModel {
  final String claimUuid;
  final String claimNumber;
  final String claimType;
  final String status;
  final String statusLabel;
  final String statusGroup;
  final String fromDate;
  final String toDate;
  final String? location;
  final String travelPurpose;
  final double totalAmount;
  final int expenseCount;
  final int documentCount;
  final bool policyException;
  final List<String> policyAlerts;
  final String? reportingManagerName;
  final String? managerApprovalStatus;
  final String? adminApprovalStatus;
  final String? pendingWith;
  final List<ExpenseItemModel> items;
  final List<DocumentItemModel> documents;
  final List<ClaimHistoryModel> history;
  final ExpensePlanInfoModel? plan;

  ExpenseClaimDetailModel({
    required this.claimUuid,
    required this.claimNumber,
    required this.claimType,
    required this.status,
    required this.statusLabel,
    required this.statusGroup,
    required this.fromDate,
    required this.toDate,
    this.location,
    required this.travelPurpose,
    required this.totalAmount,
    required this.expenseCount,
    required this.documentCount,
    this.policyException = false,
    required this.policyAlerts,
    this.reportingManagerName,
    this.managerApprovalStatus,
    this.adminApprovalStatus,
    this.pendingWith,
    required this.items,
    required this.documents,
    required this.history,
    this.plan,
  });

  factory ExpenseClaimDetailModel.fromJson(Map<String, dynamic> json) {
    List<ExpenseItemModel> itemList = [];
    if (json['items'] is List) {
      itemList = (json['items'] as List)
          .map((item) => ExpenseItemModel.fromJson(item))
          .toList();
    }

    List<DocumentItemModel> docList = [];
    if (json['documents'] is List) {
      docList = (json['documents'] as List)
          .map((item) => DocumentItemModel.fromJson(item))
          .toList();
    }

    List<ClaimHistoryModel> historyList = [];
    if (json['history'] is List) {
      historyList = (json['history'] as List)
          .map((item) => ClaimHistoryModel.fromJson(item))
          .toList();
    }

    List<String> alerts = [];
    if (json['policyAlerts'] is List) {
      alerts = (json['policyAlerts'] as List).map((e) => e.toString()).toList();
    }

    final rawStatus = json['status']?.toString() ?? 'PENDING_MANAGER';
    final rawStatusGroup = json['statusGroup']?.toString() ?? ExpenseClaimSummaryModel._deriveStatusGroup(rawStatus);
    final rawStatusLabel = json['statusLabel']?.toString() ?? ExpenseClaimSummaryModel._formatStatusLabel(rawStatus);

    ExpensePlanInfoModel? parsedPlan;
    if (json['plan'] != null && json['plan'] is Map<String, dynamic>) {
      parsedPlan = ExpensePlanInfoModel.fromJson(json['plan']);
    }

    return ExpenseClaimDetailModel(
      claimUuid: json['claimUuid']?.toString() ?? json['uuid']?.toString() ?? '',
      claimNumber: json['claimNumber']?.toString() ?? '',
      claimType: json['claimType']?.toString() ?? 'LOCAL',
      status: rawStatus,
      statusLabel: rawStatusLabel,
      statusGroup: rawStatusGroup,
      fromDate: json['fromDate']?.toString() ?? '',
      toDate: json['toDate']?.toString() ?? '',
      location: json['location']?.toString(),
      travelPurpose: json['travelPurpose']?.toString() ?? '',
      totalAmount: _parseDouble(json['totalAmount']),
      expenseCount: _parseInt(json['expenseCount'] ?? itemList.length),
      documentCount: _parseInt(json['documentCount'] ?? docList.length),
      policyException: json['policyException'] ?? false,
      policyAlerts: alerts,
      reportingManagerName: json['reportingManagerName']?.toString() ?? json['reportingManager']?.toString(),
      managerApprovalStatus: json['managerApprovalStatus']?.toString(),
      adminApprovalStatus: json['adminApprovalStatus']?.toString(),
      pendingWith: json['pendingWith']?.toString(),
      items: itemList,
      documents: docList,
      history: historyList,
      plan: parsedPlan,
    );
  }

  String get dateRange => "$fromDate – $toDate";

  bool get isCancelable =>
      status == 'PENDING_MANAGER' ||
      status == 'PENDING_ADMIN' ||
      status == 'SENT_BACK';

  bool get isResubmittable => status == 'SENT_BACK';
}

class ExpenseItemModel {
  final String? uuid;
  final String categoryCode;
  final String? categoryName;
  final String? expenseDate;
  final double amount;
  final Map<String, dynamic> details;

  ExpenseItemModel({
    this.uuid,
    required this.categoryCode,
    this.categoryName,
    this.expenseDate,
    required this.amount,
    required this.details,
  });

  factory ExpenseItemModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> detailsMap = {};
    if (json['details'] is Map<String, dynamic>) {
      detailsMap = Map<String, dynamic>.from(json['details']);
    } else {
      // Extract non-core fields into details
      json.forEach((k, v) {
        if (!['uuid', 'categoryCode', 'categoryName', 'expenseDate', 'amount'].contains(k)) {
          detailsMap[k] = v;
        }
      });
    }

    return ExpenseItemModel(
      uuid: json['uuid']?.toString(),
      categoryCode: json['categoryCode']?.toString() ?? '',
      categoryName: json['categoryName']?.toString(),
      expenseDate: json['expenseDate']?.toString(),
      amount: _parseDouble(json['amount']),
      details: detailsMap,
    );
  }
}

class DocumentItemModel {
  final String documentUuid;
  final String fileName;
  final int? fileSize;
  final String? contentType;
  final String? downloadUrl;

  DocumentItemModel({
    required this.documentUuid,
    required this.fileName,
    this.fileSize,
    this.contentType,
    this.downloadUrl,
  });

  factory DocumentItemModel.fromJson(Map<String, dynamic> json) {
    return DocumentItemModel(
      documentUuid: json['documentUuid']?.toString() ?? json['uuid']?.toString() ?? json['id']?.toString() ?? '',
      fileName: json['fileName']?.toString() ?? json['name']?.toString() ?? 'Document',
      fileSize: json['fileSize'] != null ? _parseInt(json['fileSize']) : null,
      contentType: json['contentType']?.toString() ?? json['mimeType']?.toString(),
      downloadUrl: json['downloadUrl']?.toString() ?? json['url']?.toString(),
    );
  }
}

class ClaimHistoryModel {
  final String action;
  final String? stage;
  final String? statusTransition;
  final String? actorName;
  final String? timestamp;
  final String? remarks;

  ClaimHistoryModel({
    required this.action,
    this.stage,
    this.statusTransition,
    this.actorName,
    this.timestamp,
    this.remarks,
  });

  factory ClaimHistoryModel.fromJson(Map<String, dynamic> json) {
    return ClaimHistoryModel(
      action: json['action']?.toString() ?? 'Action',
      stage: json['stage']?.toString(),
      statusTransition: json['statusTransition']?.toString(),
      actorName: json['actorName']?.toString() ?? json['actor']?.toString(),
      timestamp: json['timestamp']?.toString() ?? json['createdAt']?.toString(),
      remarks: json['remarks']?.toString() ?? json['comments']?.toString(),
    );
  }
}

// ==========================================
// F. Request Models for Create & Resubmit
// ==========================================
class ExpenseClaimCreateRequest {
  final String? planUuid;
  final String? claimType; // LOCAL, OUTSTATION (used for resubmit if planUuid is null)
  final String fromDate; // YYYY-MM-DD
  final String toDate; // YYYY-MM-DD
  final String travelPurpose;
  final String location;
  final bool policyException;
  final List<ExpenseItemCreateRequest> items;
  final List<String>? removeDocumentUuids; // For resubmit

  ExpenseClaimCreateRequest({
    this.planUuid,
    this.claimType,
    required this.fromDate,
    required this.toDate,
    required this.travelPurpose,
    required this.location,
    this.policyException = false,
    required this.items,
    this.removeDocumentUuids,
  });

  Map<String, dynamic> toJson() {
    return {
      if (planUuid != null && planUuid!.isNotEmpty) 'planUuid': planUuid,
      if (planUuid == null || planUuid!.isEmpty)
        if (claimType != null && claimType!.isNotEmpty) 'claimType': claimType,
      'fromDate': fromDate,
      'toDate': toDate,
      'travelPurpose': travelPurpose,
      'location': location,
      'policyException': policyException,
      'items': items.map((i) => i.toJson()).toList(),
      if (removeDocumentUuids != null && removeDocumentUuids!.isNotEmpty)
        'removeDocumentUuids': removeDocumentUuids,
    };
  }
}

class ExpenseItemCreateRequest {
  final String categoryCode; // TRAVEL, LODGING, FOOD_MEAL, DAILY_ALLOWANCE, FUEL, LOCAL_CONVEYANCE, OTHER
  final String? expenseDate; // YYYY-MM-DD
  final double amount;

  // TRAVEL
  final String? travelMode;
  final String? travelClass;
  final String? fromLocation;
  final String? toLocation;
  final String? ticketReference;

  // LODGING
  final String? hotelName;
  final String? city;
  final String? roomType;
  final String? checkInDate;
  final String? checkOutDate;

  // FOOD_MEAL
  final String? mealType;
  final int? numberOfMeals;

  // DAILY_ALLOWANCE
  final String? allowanceFrom;
  final String? allowanceTo;
  final double? dailyRate;
  final String? remarks;

  // FUEL
  final String? vehicleType;
  final String? vehicleNumber;
  final String? fuelType;
  final double? quantity;
  final double? ratePerUnit;

  // OTHER
  final String? title;
  final String? description;

  ExpenseItemCreateRequest({
    required this.categoryCode,
    this.expenseDate,
    required this.amount,
    this.travelMode,
    this.travelClass,
    this.fromLocation,
    this.toLocation,
    this.ticketReference,
    this.hotelName,
    this.city,
    this.roomType,
    this.checkInDate,
    this.checkOutDate,
    this.mealType,
    this.numberOfMeals,
    this.allowanceFrom,
    this.allowanceTo,
    this.dailyRate,
    this.remarks,
    this.vehicleType,
    this.vehicleNumber,
    this.fuelType,
    this.quantity,
    this.ratePerUnit,
    this.title,
    this.description,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'categoryCode': categoryCode,
      'amount': amount,
    };

    if (expenseDate != null && expenseDate!.isNotEmpty) {
      map['expenseDate'] = expenseDate;
    }

    final details = <String, dynamic>{};

    switch (categoryCode.toUpperCase()) {
      case 'TRAVEL':
        if (travelMode != null && travelMode!.isNotEmpty) details['travelMode'] = travelMode;
        if (travelClass != null && travelClass!.isNotEmpty) details['travelClass'] = travelClass;
        if (fromLocation != null && fromLocation!.isNotEmpty) details['fromLocation'] = fromLocation;
        if (toLocation != null && toLocation!.isNotEmpty) details['toLocation'] = toLocation;
        if (ticketReference != null && ticketReference!.isNotEmpty) details['ticketReference'] = ticketReference;
        break;

      case 'LODGING':
        if (hotelName != null && hotelName!.isNotEmpty) details['hotelName'] = hotelName;
        if (city != null && city!.isNotEmpty) details['city'] = city;
        if (roomType != null && roomType!.isNotEmpty) details['roomType'] = roomType;
        if (checkInDate != null && checkInDate!.isNotEmpty) details['checkInDate'] = checkInDate;
        if (checkOutDate != null && checkOutDate!.isNotEmpty) details['checkOutDate'] = checkOutDate;
        break;

      case 'FOOD_MEAL':
        if (mealType != null && mealType!.isNotEmpty) details['mealType'] = mealType;
        if (numberOfMeals != null && numberOfMeals! > 0) details['numberOfMeals'] = numberOfMeals;
        break;

      case 'DAILY_ALLOWANCE':
        if (allowanceFrom != null && allowanceFrom!.isNotEmpty) details['allowanceFrom'] = allowanceFrom;
        if (allowanceTo != null && allowanceTo!.isNotEmpty) details['allowanceTo'] = allowanceTo;
        if (dailyRate != null) details['dailyRate'] = dailyRate;
        if (remarks != null && remarks!.isNotEmpty) details['remarks'] = remarks;
        break;

      case 'FUEL':
        if (vehicleType != null && vehicleType!.isNotEmpty) details['vehicleType'] = vehicleType;
        if (vehicleNumber != null && vehicleNumber!.isNotEmpty) details['vehicleNumber'] = vehicleNumber;
        if (fuelType != null && fuelType!.isNotEmpty) details['fuelType'] = fuelType;
        if (quantity != null) details['quantity'] = quantity;
        if (ratePerUnit != null) details['ratePerUnit'] = ratePerUnit;
        break;

      case 'LOCAL_CONVEYANCE':
        if (travelMode != null && travelMode!.isNotEmpty) details['travelMode'] = travelMode;
        if (fromLocation != null && fromLocation!.isNotEmpty) details['fromLocation'] = fromLocation;
        if (toLocation != null && toLocation!.isNotEmpty) details['toLocation'] = toLocation;
        break;

      case 'OTHER':
        if (title != null && title!.isNotEmpty) details['title'] = title;
        if (description != null && description!.isNotEmpty) details['description'] = description;
        break;
    }

    if (details.isNotEmpty) {
      map['details'] = details;
    }

    return map;
  }
}
