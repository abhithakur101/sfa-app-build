/// helper function to safely parse double/num values
double? _toDouble(dynamic val) {
  if (val == null) return null;
  if (val is num) return val.toDouble();
  if (val is String) return double.tryParse(val);
  return null;
}

int _toInt(dynamic val, [int defaultValue = 0]) {
  if (val == null) return defaultValue;
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val) ?? defaultValue;
  return defaultValue;
}

// ==========================================
// 1. SUMMARY MODELS
// ==========================================

class DailyVisitTotals {
  final int planned;
  final int completed;
  final int missed;
  final int unplanned;
  final double? performancePercent;
  final int totalActualVisited;

  DailyVisitTotals({
    required this.planned,
    required this.completed,
    required this.missed,
    required this.unplanned,
    this.performancePercent,
    required this.totalActualVisited,
  });

  factory DailyVisitTotals.fromJson(Map<String, dynamic> json) {
    return DailyVisitTotals(
      planned: _toInt(json['planned']),
      completed: _toInt(json['completed'] ?? json['visited']),
      missed: _toInt(json['missed']),
      unplanned: _toInt(json['unplanned']),
      performancePercent: _toDouble(json['performancePercent']),
      totalActualVisited: _toInt(json['totalActualVisited'] ?? json['actualVisited']),
    );
  }

  Map<String, dynamic> toJson() => {
        'planned': planned,
        'completed': completed,
        'missed': missed,
        'unplanned': unplanned,
        'performancePercent': performancePercent,
        'totalActualVisited': totalActualVisited,
      };
}

class CustomerTypeSummary {
  final String customerTypeCode;
  final String customerTypeLabel;
  final int planned;
  final int completed;
  final int missed;
  final int unplanned;

  CustomerTypeSummary({
    required this.customerTypeCode,
    required this.customerTypeLabel,
    required this.planned,
    required this.completed,
    required this.missed,
    required this.unplanned,
  });

  factory CustomerTypeSummary.fromJson(Map<String, dynamic> json) {
    final code = (json['customerTypeCode'] ?? json['customerType'] ?? json['code'] ?? 'OTHER').toString();
    String label = (json['customerTypeLabel'] ?? json['label'] ?? json['name'] ?? '').toString();
    if (label.isEmpty) {
      switch (code.toUpperCase()) {
        case 'DISTRIBUTOR':
          label = 'Distributor';
          break;
        case 'RETAILER':
          label = 'Retailer';
          break;
        case 'MECHANIC':
          label = 'Mechanic';
          break;
        default:
          label = 'Other';
      }
    }
    return CustomerTypeSummary(
      customerTypeCode: code,
      customerTypeLabel: label,
      planned: _toInt(json['planned']),
      completed: _toInt(json['completed'] ?? json['visited']),
      missed: _toInt(json['missed']),
      unplanned: _toInt(json['unplanned']),
    );
  }
}

class DayVisitSummary {
  final String date;
  final int planned;
  final int completed;
  final int missed;
  final int unplanned;
  final int totalActualVisited;
  final double? performancePercent;
  final bool isClosed;
  final String dayClosedStatus;

  DayVisitSummary({
    required this.date,
    required this.planned,
    required this.completed,
    required this.missed,
    required this.unplanned,
    required this.totalActualVisited,
    this.performancePercent,
    required this.isClosed,
    required this.dayClosedStatus,
  });

  factory DayVisitSummary.fromJson(Map<String, dynamic> json) {
    final closedRaw = json['isClosed'] ?? json['closed'] ?? json['dayClosedStatus'] ?? false;
    bool closed = false;
    String statusStr = 'Open';
    if (closedRaw is bool) {
      closed = closedRaw;
      statusStr = closed ? 'Closed' : 'Open';
    } else if (closedRaw is String) {
      statusStr = closedRaw;
      closed = closedRaw.toUpperCase() == 'CLOSED';
    }

    return DayVisitSummary(
      date: (json['date'] ?? '').toString(),
      planned: _toInt(json['planned']),
      completed: _toInt(json['completed'] ?? json['visited']),
      missed: _toInt(json['missed']),
      unplanned: _toInt(json['unplanned']),
      totalActualVisited: _toInt(json['totalActualVisited'] ?? json['actualVisited']),
      performancePercent: _toDouble(json['performancePercent']),
      isClosed: closed,
      dayClosedStatus: statusStr,
    );
  }
}

class DailyVisitSummaryData {
  final DailyVisitTotals totals;
  final List<CustomerTypeSummary> byCustomerType;
  final List<DayVisitSummary> days;

  DailyVisitSummaryData({
    required this.totals,
    required this.byCustomerType,
    required this.days,
  });

  factory DailyVisitSummaryData.fromJson(Map<String, dynamic> json) {
    List<CustomerTypeSummary> types = [];
    if (json['byCustomerType'] is List) {
      types = (json['byCustomerType'] as List)
          .map((item) => CustomerTypeSummary.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (json['byCustomerType'] is Map) {
      final map = json['byCustomerType'] as Map<String, dynamic>;
      map.forEach((key, val) {
        if (val is Map<String, dynamic>) {
          val['customerTypeCode'] = key;
          types.add(CustomerTypeSummary.fromJson(val));
        }
      });
    }

    List<DayVisitSummary> dayList = [];
    if (json['days'] is List) {
      dayList = (json['days'] as List)
          .map((item) => DayVisitSummary.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return DailyVisitSummaryData(
      totals: DailyVisitTotals.fromJson(
        (json['totals'] is Map) ? json['totals'] as Map<String, dynamic> : {},
      ),
      byCustomerType: types,
      days: dayList,
    );
  }
}

class DailyVisitSummaryResponse {
  final bool success;
  final dynamic code;
  final String? message;
  final DailyVisitSummaryData? data;

  DailyVisitSummaryResponse({
    required this.success,
    this.code,
    this.message,
    this.data,
  });

  factory DailyVisitSummaryResponse.fromJson(Map<String, dynamic> json) {
    return DailyVisitSummaryResponse(
      success: json['success'] == true || json['status'] == 200 || json['status'] == 'SUCCESS',
      code: json['code'] ?? json['status'],
      message: json['message']?.toString(),
      data: json['data'] != null ? DailyVisitSummaryData.fromJson(json['data']) : null,
    );
  }
}

// ==========================================
// 2. CUSTOMER DRILL-DOWN MODELS
// ==========================================

class DailyVisitCustomerItem {
  final String uuid;
  final String customerName;
  final String customerCode;
  final String customerTypeCode;
  final String customerTypeLabel;
  final String date;
  final String classification; // PLANNED, UNPLANNED
  final String visitStatus; // COMPLETED, MISSED, IN_PROGRESS, PLANNED
  final String? checkInTime; // UTC ISO String
  final String? checkOutTime; // UTC ISO String
  final String? checkInLocal;
  final String? checkOutLocal;
  final String? phone;
  final String? address;

  DailyVisitCustomerItem({
    required this.uuid,
    required this.customerName,
    required this.customerCode,
    required this.customerTypeCode,
    required this.customerTypeLabel,
    required this.date,
    required this.classification,
    required this.visitStatus,
    this.checkInTime,
    this.checkOutTime,
    this.checkInLocal,
    this.checkOutLocal,
    this.phone,
    this.address,
  });

  factory DailyVisitCustomerItem.fromJson(Map<String, dynamic> json) {
    final typeCode = (json['customerType'] ?? json['customerTypeCode'] ?? 'RETAILER').toString();
    String typeLabel = (json['customerTypeLabel'] ?? json['typeLabel'] ?? '').toString();
    if (typeLabel.isEmpty) {
      switch (typeCode.toUpperCase()) {
        case 'DISTRIBUTOR':
          typeLabel = 'Distributor';
          break;
        case 'MECHANIC':
          typeLabel = 'Mechanic';
          break;
        case 'RETAILER':
          typeLabel = 'Retailer';
          break;
        default:
          typeLabel = 'Other';
      }
    }

    return DailyVisitCustomerItem(
      uuid: (json['uuid'] ?? json['id'] ?? '').toString(),
      customerName: (json['customerName'] ?? json['name'] ?? json['shopName'] ?? 'Unknown Customer').toString(),
      customerCode: (json['customerCode'] ?? json['code'] ?? 'N/A').toString(),
      customerTypeCode: typeCode,
      customerTypeLabel: typeLabel,
      date: (json['date'] ?? json['visitDate'] ?? '').toString(),
      classification: (json['classification'] ?? 'PLANNED').toString().toUpperCase(),
      visitStatus: (json['visitStatus'] ?? json['status'] ?? 'PLANNED').toString().toUpperCase(),
      checkInTime: json['checkInTime']?.toString(),
      checkOutTime: json['checkOutTime']?.toString(),
      checkInLocal: json['checkInLocal']?.toString(),
      checkOutLocal: json['checkOutLocal']?.toString(),
      phone: json['phone']?.toString() ?? json['mobile']?.toString(),
      address: json['address']?.toString() ?? json['area']?.toString(),
    );
  }
}

class DailyVisitCustomersData {
  final List<DailyVisitCustomerItem> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;

  DailyVisitCustomersData({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  factory DailyVisitCustomersData.fromJson(Map<String, dynamic> json) {
    List<DailyVisitCustomerItem> list = [];
    if (json['content'] is List) {
      list = (json['content'] as List)
          .map((c) => DailyVisitCustomerItem.fromJson(c as Map<String, dynamic>))
          .toList();
    }
    final p = _toInt(json['page'] ?? json['number']);
    final s = _toInt(json['size'], 20);
    final totalE = _toInt(json['totalElements'], list.length);
    final totalP = _toInt(json['totalPages'], 1);
    final isLast = json['last'] == true || (p >= totalP - 1);

    return DailyVisitCustomersData(
      content: list,
      page: p,
      size: s,
      totalElements: totalE,
      totalPages: totalP,
      last: isLast,
    );
  }
}

class DailyVisitCustomersResponse {
  final bool success;
  final dynamic code;
  final String? message;
  final DailyVisitCustomersData? data;

  DailyVisitCustomersResponse({
    required this.success,
    this.code,
    this.message,
    this.data,
  });

  factory DailyVisitCustomersResponse.fromJson(Map<String, dynamic> json) {
    return DailyVisitCustomersResponse(
      success: json['success'] == true || json['status'] == 200 || json['status'] == 'SUCCESS',
      code: json['code'] ?? json['status'],
      message: json['message']?.toString(),
      data: json['data'] != null ? DailyVisitCustomersData.fromJson(json['data']) : null,
    );
  }
}

// ==========================================
// 3. COMPARISON MODELS
// ==========================================

class ComparisonPeriodDates {
  final String from;
  final String to;

  ComparisonPeriodDates({required this.from, required this.to});

  factory ComparisonPeriodDates.fromJson(Map<String, dynamic> json) {
    return ComparisonPeriodDates(
      from: (json['from'] ?? json['startDate'] ?? '').toString(),
      to: (json['to'] ?? json['endDate'] ?? '').toString(),
    );
  }
}

class ComparisonMetricChange {
  final num? absolute;
  final double? percent;

  ComparisonMetricChange({this.absolute, this.percent});

  factory ComparisonMetricChange.fromJson(Map<String, dynamic> json) {
    return ComparisonMetricChange(
      absolute: json['absolute'] is num ? json['absolute'] as num : _toDouble(json['absolute'] ?? json['absoluteChange']),
      percent: _toDouble(json['percent'] ?? json['percentage'] ?? json['percentageChange']),
    );
  }
}

class DailyVisitComparisonChanges {
  final ComparisonMetricChange planned;
  final ComparisonMetricChange completed;
  final ComparisonMetricChange missed;
  final ComparisonMetricChange unplanned;
  final ComparisonMetricChange totalActualVisited;
  final double? performancePoints;

  DailyVisitComparisonChanges({
    required this.planned,
    required this.completed,
    required this.missed,
    required this.unplanned,
    required this.totalActualVisited,
    this.performancePoints,
  });

  factory DailyVisitComparisonChanges.fromJson(Map<String, dynamic> json) {
    final perfJson = json['performance'];
    double? points;
    if (perfJson is Map) {
      points = _toDouble(perfJson['points']);
    } else if (json['performancePoints'] != null) {
      points = _toDouble(json['performancePoints']);
    } else if (json['performanceDifference'] != null) {
      points = _toDouble(json['performanceDifference']);
    }

    return DailyVisitComparisonChanges(
      planned: ComparisonMetricChange.fromJson(json['planned'] is Map ? json['planned'] as Map<String, dynamic> : {}),
      completed: ComparisonMetricChange.fromJson(json['completed'] is Map ? json['completed'] as Map<String, dynamic> : {}),
      missed: ComparisonMetricChange.fromJson(json['missed'] is Map ? json['missed'] as Map<String, dynamic> : {}),
      unplanned: ComparisonMetricChange.fromJson(json['unplanned'] is Map ? json['unplanned'] as Map<String, dynamic> : {}),
      totalActualVisited: ComparisonMetricChange.fromJson(json['totalActualVisited'] is Map ? json['totalActualVisited'] as Map<String, dynamic> : {}),
      performancePoints: points,
    );
  }
}

class DailyVisitComparisonData {
  final String comparePeriod; // WEEK, MONTH
  final String date;
  final ComparisonPeriodDates currentPeriod;
  final ComparisonPeriodDates previousPeriod;
  final DailyVisitTotals current;
  final DailyVisitTotals previous;
  final DailyVisitComparisonChanges changes;

  DailyVisitComparisonData({
    required this.comparePeriod,
    required this.date,
    required this.currentPeriod,
    required this.previousPeriod,
    required this.current,
    required this.previous,
    required this.changes,
  });

  factory DailyVisitComparisonData.fromJson(Map<String, dynamic> json) {
    final curMap = (json['current'] is Map)
        ? json['current'] as Map<String, dynamic>
        : (json['currentTotals'] is Map
            ? json['currentTotals'] as Map<String, dynamic>
            : (json['currentPeriod'] is Map ? json['currentPeriod'] as Map<String, dynamic> : <String, dynamic>{}));
    final prevMap = (json['previous'] is Map)
        ? json['previous'] as Map<String, dynamic>
        : (json['previousTotals'] is Map
            ? json['previousTotals'] as Map<String, dynamic>
            : (json['previousPeriod'] is Map ? json['previousPeriod'] as Map<String, dynamic> : <String, dynamic>{}));

    final curPeriodMap = (json['currentPeriod'] is Map &&
            (json['currentPeriod']['from'] != null || json['currentPeriod']['to'] != null))
        ? json['currentPeriod'] as Map<String, dynamic>
        : (json['currentDateRange'] is Map ? json['currentDateRange'] as Map<String, dynamic> : <String, dynamic>{});
    final prevPeriodMap = (json['previousPeriod'] is Map &&
            (json['previousPeriod']['from'] != null || json['previousPeriod']['to'] != null))
        ? json['previousPeriod'] as Map<String, dynamic>
        : (json['previousDateRange'] is Map ? json['previousDateRange'] as Map<String, dynamic> : <String, dynamic>{});

    return DailyVisitComparisonData(
      comparePeriod: (json['comparePeriod'] ?? json['compare'] ?? 'WEEK').toString(),
      date: (json['date'] ?? '').toString(),
      currentPeriod: ComparisonPeriodDates.fromJson(curPeriodMap),
      previousPeriod: ComparisonPeriodDates.fromJson(prevPeriodMap),
      current: DailyVisitTotals.fromJson(curMap),
      previous: DailyVisitTotals.fromJson(prevMap),
      changes: DailyVisitComparisonChanges.fromJson(
        (json['changes'] is Map) ? json['changes'] as Map<String, dynamic> : <String, dynamic>{},
      ),
    );
  }
}

class DailyVisitComparisonResponse {
  final bool success;
  final dynamic code;
  final String? message;
  final DailyVisitComparisonData? data;

  DailyVisitComparisonResponse({
    required this.success,
    this.code,
    this.message,
    this.data,
  });

  factory DailyVisitComparisonResponse.fromJson(Map<String, dynamic> json) {
    return DailyVisitComparisonResponse(
      success: json['success'] == true || json['status'] == 200 || json['status'] == 'SUCCESS',
      code: json['code'] ?? json['status'],
      message: json['message']?.toString(),
      data: json['data'] != null ? DailyVisitComparisonData.fromJson(json['data']) : null,
    );
  }
}
