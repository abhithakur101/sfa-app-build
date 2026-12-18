import 'package:collection/collection.dart';

double _parseDouble(dynamic val) {
  if (val == null) return 0.0;
  if (val is double) return val;
  if (val is int) return val.toDouble();
  if (val is String) return double.tryParse(val) ?? 0.0;
  return 0.0;
}

int _parseInt(dynamic val) {
  if (val == null) return 0;
  if (val is int) return val;
  if (val is double) return val.toInt();
  if (val is String) return int.tryParse(val) ?? 0;
  return 0;
}

bool _parseBool(dynamic val) {
  if (val == null) return false;
  if (val is bool) return val;
  if (val is String) return val.toLowerCase() == 'true' || val == '1';
  if (val is int) return val == 1;
  return false;
}

class LeaveType {
  final String uuid;
  final String name;
  final String code;
  final bool isPaid;
  final String? description;

  LeaveType({
    required this.uuid,
    required this.name,
    required this.code,
    this.isPaid = true,
    this.description,
  });

  factory LeaveType.fromJson(Map<String, dynamic> json) {
    return LeaveType(
      uuid: (json['uuid'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? json['leaveType'] ?? json['title'] ?? json['leaveTypeName'] ?? '').toString(),
      code: (json['code'] ?? json['leaveTypeCode'] ?? '').toString(),
      isPaid: _parseBool(json['isPaid'] ?? json['paid'] ?? true),
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'name': name,
      'code': code,
      'isPaid': isPaid,
      'description': description,
    };
  }
}

class LeaveBalanceItem {
  final String? leaveTypeUuid;
  final String leaveTypeName;
  final String? leaveTypeCode;
  final double quota;
  final double used;
  final double pending;
  final double balance;
  final double? available; // Nullable for unpaid leave types

  LeaveBalanceItem({
    this.leaveTypeUuid,
    required this.leaveTypeName,
    this.leaveTypeCode,
    required this.quota,
    required this.used,
    required this.pending,
    required this.balance,
    this.available,
  });

  factory LeaveBalanceItem.fromJson(Map<String, dynamic> json) {
    return LeaveBalanceItem(
      leaveTypeUuid: json['leaveTypeUuid']?.toString() ?? json['uuid']?.toString(),
      leaveTypeName: (json['leaveTypeName'] ?? json['leaveType'] ?? json['name'] ?? json['title'] ?? 'Leave').toString(),
      leaveTypeCode: json['leaveTypeCode']?.toString() ?? json['code']?.toString(),
      quota: _parseDouble(json['quota'] ?? json['totalQuota'] ?? json['total']),
      used: _parseDouble(json['used'] ?? json['usedDays']),
      pending: _parseDouble(json['pending'] ?? json['pendingDays']),
      balance: _parseDouble(json['balance'] ?? json['remaining']),
      available: json['available'] != null 
          ? _parseDouble(json['available']) 
          : (json['availableDays'] != null ? _parseDouble(json['availableDays']) : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'leaveTypeUuid': leaveTypeUuid,
      'leaveTypeName': leaveTypeName,
      'leaveTypeCode': leaveTypeCode,
      'quota': quota,
      'used': used,
      'pending': pending,
      'balance': balance,
      'available': available,
    };
  }
}

class LeaveBalance {
  final List<LeaveBalanceItem> items;
  final double totalAvailable;

  LeaveBalance({
    required this.items,
    required this.totalAvailable,
  });

  factory LeaveBalance.fromJson(dynamic json) {
    List<LeaveBalanceItem> parsedItems = [];
    if (json is List) {
      parsedItems = json.map((e) => LeaveBalanceItem.fromJson(Map<String, dynamic>.from(e))).toList();
    } else if (json is Map) {
      final listData = json['balances'] ?? json['data'] ?? json['items'] ?? json['content'];
      if (listData is List) {
        parsedItems = listData
            .map((e) => LeaveBalanceItem.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }

    double totalAvail = 0;
    for (var item in parsedItems) {
      if (item.available != null) {
        totalAvail += item.available!;
      }
    }

    return LeaveBalance(
      items: parsedItems,
      totalAvailable: totalAvail,
    );
  }

  // Legacy convenience getters for backwards compatibility
  int get clAvailable => items.firstWhereOrNull((e) => (e.leaveTypeCode?.toUpperCase() == 'CL') || e.leaveTypeName.toUpperCase().contains('CASUAL'))?.available?.round() ?? 0;
  int get clTotal => items.firstWhereOrNull((e) => (e.leaveTypeCode?.toUpperCase() == 'CL') || e.leaveTypeName.toUpperCase().contains('CASUAL'))?.quota.round() ?? 0;
  int get slAvailable => items.firstWhereOrNull((e) => (e.leaveTypeCode?.toUpperCase() == 'SL') || e.leaveTypeName.toUpperCase().contains('SICK'))?.available?.round() ?? 0;
  int get slTotal => items.firstWhereOrNull((e) => (e.leaveTypeCode?.toUpperCase() == 'SL') || e.leaveTypeName.toUpperCase().contains('SICK'))?.quota.round() ?? 0;
  int get elAvailable => items.firstWhereOrNull((e) => (e.leaveTypeCode?.toUpperCase() == 'EL') || e.leaveTypeName.toUpperCase().contains('EARNED'))?.available?.round() ?? 0;
  int get elTotal => items.firstWhereOrNull((e) => (e.leaveTypeCode?.toUpperCase() == 'EL') || e.leaveTypeName.toUpperCase().contains('EARNED'))?.quota.round() ?? 0;
}

class LeaveRequestPayload {
  final String leaveTypeUuid;
  final String fromDate; // yyyy-MM-dd
  final String toDate; // yyyy-MM-dd
  final bool halfDay;
  final String reason;
  final String? clientReference;

  LeaveRequestPayload({
    required this.leaveTypeUuid,
    required this.fromDate,
    required this.toDate,
    required this.halfDay,
    required this.reason,
    this.clientReference,
  });

  Map<String, dynamic> toJson() {
    return {
      'leaveTypeUuid': leaveTypeUuid,
      'fromDate': fromDate,
      'toDate': toDate,
      'halfDay': halfDay,
      'reason': reason,
      if (clientReference != null && clientReference!.isNotEmpty)
        'clientReference': clientReference,
    };
  }
}

class LeaveRequestData {
  final String uuid;
  final String? leaveTypeUuid;
  final String leaveTypeName;
  final String? leaveTypeCode;
  final String fromDate;
  final String toDate;
  final bool halfDay;
  final String? halfDaySession;
  final double totalDays;
  final String reason;
  final String status; // PENDING, APPROVED, REJECTED, CANCELLED
  final String? appliedAt;
  final String? reviewerName;
  final String? reviewerComment;
  final String? reviewedAt;
  final String? reportingManagerName;
  final String? reportingManagerUuid;
  final String? pendingWith;
  final String? clientReference;

  LeaveRequestData({
    required this.uuid,
    this.leaveTypeUuid,
    required this.leaveTypeName,
    this.leaveTypeCode,
    required this.fromDate,
    required this.toDate,
    this.halfDay = false,
    this.halfDaySession,
    required this.totalDays,
    required this.reason,
    required this.status,
    this.appliedAt,
    this.reviewerName,
    this.reviewerComment,
    this.reviewedAt,
    this.reportingManagerName,
    this.reportingManagerUuid,
    this.pendingWith,
    this.clientReference,
  });

  factory LeaveRequestData.fromJson(Map<String, dynamic> json) {
    // 1. leaveType parsing
    String typeName = 'Leave';
    String? typeUuid = json['leaveTypeUuid']?.toString();
    String? typeCode;

    if (json['leaveType'] != null) {
      if (json['leaveType'] is Map) {
        final lMap = Map<String, dynamic>.from(json['leaveType']);
        typeName = (lMap['name'] ?? lMap['leaveTypeName'] ?? lMap['title'] ?? 'Leave').toString();
        typeUuid ??= lMap['uuid']?.toString() ?? lMap['id']?.toString();
        typeCode = lMap['code']?.toString();
      } else {
        typeName = json['leaveType'].toString();
      }
    } else if (json['leaveTypeName'] != null) {
      typeName = json['leaveTypeName'].toString();
    } else if (json['type'] != null) {
      typeName = json['type'].toString();
    }

    // 2. reportingManager / reviewer parsing
    String? mgrName;
    String? mgrUuid;

    if (json['reportingManager'] != null) {
      if (json['reportingManager'] is Map) {
        final rMap = Map<String, dynamic>.from(json['reportingManager']);
        mgrName = rMap['name']?.toString();
        mgrUuid = rMap['employeeUuid']?.toString() ?? rMap['uuid']?.toString();
      } else {
        mgrName = json['reportingManager'].toString();
      }
    }

    String? revName = json['reviewerName']?.toString() ??
        json['reviewedByName']?.toString() ??
        json['approverName']?.toString() ??
        mgrName;

    return LeaveRequestData(
      uuid: (json['uuid'] ?? json['id'] ?? '').toString(),
      leaveTypeUuid: typeUuid,
      leaveTypeName: typeName,
      leaveTypeCode: typeCode,
      fromDate: (json['fromDate'] ?? '').toString(),
      toDate: (json['toDate'] ?? '').toString(),
      halfDay: _parseBool(json['halfDay'] ?? json['isHalfDay']),
      halfDaySession: json['halfDaySession']?.toString(),
      totalDays: _parseDouble(json['days'] ?? json['totalDays'] ?? json['numberOfDays'] ?? json['duration']),
      reason: (json['reason'] ?? '').toString(),
      status: (json['status'] ?? 'PENDING').toString().toUpperCase(),
      appliedAt: (json['createdAt'] ?? json['appliedAt'] ?? json['appliedOn'] ?? json['submittedAt'])?.toString(),
      reviewerName: revName,
      reviewerComment: json['reviewerComment']?.toString() ?? json['reviewComment']?.toString() ?? json['decisionReason']?.toString(),
      reviewedAt: json['reviewedAt']?.toString() ?? json['decidedAt']?.toString() ?? json['approvedAt']?.toString(),
      reportingManagerName: mgrName,
      reportingManagerUuid: mgrUuid,
      pendingWith: json['pendingWith']?.toString(),
      clientReference: json['clientReference']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'leaveTypeUuid': leaveTypeUuid,
      'leaveTypeName': leaveTypeName,
      'leaveTypeCode': leaveTypeCode,
      'fromDate': fromDate,
      'toDate': toDate,
      'halfDay': halfDay,
      'halfDaySession': halfDaySession,
      'totalDays': totalDays,
      'reason': reason,
      'status': status,
      'appliedAt': appliedAt,
      'reviewerName': reviewerName,
      'reviewerComment': reviewerComment,
      'reviewedAt': reviewedAt,
      'reportingManagerName': reportingManagerName,
      'reportingManagerUuid': reportingManagerUuid,
      'pendingWith': pendingWith,
      'clientReference': clientReference,
    };
  }

  LeaveHistoryItem toLeaveHistoryItem() {
    String dateRangeStr = fromDate;
    if (toDate.isNotEmpty && toDate != fromDate) {
      dateRangeStr = '$fromDate – $toDate';
    }

    String durStr = totalDays > 0 
        ? '${totalDays.toStringAsFixed(totalDays % 1 == 0 ? 0 : 1)} ${totalDays == 1 ? "day" : "days"}' 
        : '1 day';
    if (halfDay) {
      durStr += ' · Half Day';
    }

    return LeaveHistoryItem(
      id: uuid,
      leaveType: leaveTypeName,
      dateRange: dateRangeStr,
      status: status,
      appliedOn: appliedAt ?? fromDate,
      reason: reason,
      reportingManager: reviewerName ?? reportingManagerName ?? '',
      duration: durStr,
      submittedAt: appliedAt,
      approvedAt: reviewedAt,
      requestData: this,
    );
  }
}

class LeaveHistoryItem {
  final String id;
  final String leaveType;
  final String dateRange;
  final String status;
  final String appliedOn;
  final String reason;
  final String reportingManager;
  final String duration;
  final String? submittedAt;
  final String? approvedAt;
  final String? cancelledAt;
  final LeaveRequestData? requestData;

  LeaveHistoryItem({
    required this.id,
    required this.leaveType,
    required this.dateRange,
    required this.status,
    required this.appliedOn,
    required this.reason,
    required this.reportingManager,
    required this.duration,
    this.submittedAt,
    this.approvedAt,
    this.cancelledAt,
    this.requestData,
  });

  factory LeaveHistoryItem.fromJson(Map<String, dynamic> json) {
    final reqData = LeaveRequestData.fromJson(json);
    return reqData.toLeaveHistoryItem();
  }
}

class LeaveHistoryPaginatedResponse {
  final List<LeaveRequestData> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  LeaveHistoryPaginatedResponse({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });

  factory LeaveHistoryPaginatedResponse.fromJson(Map<String, dynamic> json) {
    List<LeaveRequestData> list = [];
    final contentData = json['content'] ?? json['data'] ?? json['records'] ?? json['requests'];

    if (contentData is List) {
      list = contentData
          .map((e) => LeaveRequestData.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else if (contentData is Map && contentData['content'] is List) {
      list = (contentData['content'] as List)
          .map((e) => LeaveRequestData.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    int p = _parseInt(json['page'] ?? json['pageNumber'] ?? (contentData is Map ? contentData['page'] : 0));
    int s = _parseInt(json['size'] ?? json['pageSize'] ?? (contentData is Map ? contentData['size'] : 20));
    int te = _parseInt(json['totalElements'] ?? (contentData is Map ? contentData['totalElements'] : list.length));
    int tp = _parseInt(json['totalPages'] ?? (contentData is Map ? contentData['totalPages'] : 1));

    return LeaveHistoryPaginatedResponse(
      content: list,
      page: p,
      size: s,
      totalElements: te,
      totalPages: tp,
    );
  }
}
