class DashboardHomeResponse {
  final bool success;
  final String? message;
  final String? code;
  final DashboardHomeData? data;

  DashboardHomeResponse({
    required this.success,
    this.message,
    this.code,
    this.data,
  });

  factory DashboardHomeResponse.fromJson(Map<String, dynamic> json) {
    return DashboardHomeResponse(
      success: json['success'] ?? true,
      message: json['message']?.toString(),
      code: json['code']?.toString(),
      data: json['data'] != null ? DashboardHomeData.fromJson(json['data']) : null,
    );
  }
}

class DashboardHomeData {
  final String? date;
  final EmployeeInfo? employee;
  final BeatInfo? beat;
  final DashboardAttendance? attendance;
  final TodaySummary? todaySummary;
  final List<TodayBusinessItem>? todayBusiness;
  final List<JourneyItem>? journey;
  final JourneySummary? journeySummary;
  final TargetKpisInfo? targetKpis;
  final CoverageMetrics? coverage;
  final PerformanceMetrics? performance;
  final DashboardDataAvailability? dataAvailability;

  DashboardHomeData({
    this.date,
    this.employee,
    this.beat,
    this.attendance,
    this.todaySummary,
    this.todayBusiness,
    this.journey,
    this.journeySummary,
    this.targetKpis,
    this.coverage,
    this.performance,
    this.dataAvailability,
  });

  factory DashboardHomeData.fromJson(Map<String, dynamic> json) {
    List<TodayBusinessItem> bizItems = [];
    if (json['todayBusiness'] is List) {
      bizItems = (json['todayBusiness'] as List)
          .map((i) => TodayBusinessItem.fromJson(i))
          .toList();
    }

    List<JourneyItem> jItems = [];
    if (json['journey'] is List) {
      jItems = (json['journey'] as List)
          .map((i) => JourneyItem.fromJson(i))
          .toList();
    }

    return DashboardHomeData(
      date: json['date']?.toString(),
      employee: json['employee'] != null ? EmployeeInfo.fromJson(json['employee']) : null,
      beat: json['beat'] != null ? BeatInfo.fromJson(json['beat']) : null,
      attendance: json['attendance'] != null ? DashboardAttendance.fromJson(json['attendance']) : null,
      todaySummary: json['todaySummary'] != null ? TodaySummary.fromJson(json['todaySummary']) : null,
      todayBusiness: bizItems,
      journey: jItems,
      journeySummary: json['journeySummary'] != null
          ? JourneySummary.fromJson(json['journeySummary'])
          : (json['journey'] is Map ? JourneySummary.fromJson(json['journey']) : null),
      targetKpis: json['targetKpis'] != null ? TargetKpisInfo.fromJson(json['targetKpis']) : null,
      coverage: json['coverage'] != null ? CoverageMetrics.fromJson(json['coverage']) : null,
      performance: json['performance'] != null ? PerformanceMetrics.fromJson(json['performance']) : null,
      dataAvailability: json['dataAvailability'] != null ? DashboardDataAvailability.fromJson(json['dataAvailability']) : null,
    );
  }
}

class BeatInfo {
  final String? id;
  final String? name;
  final String? code;

  BeatInfo({this.id, this.name, this.code});

  factory BeatInfo.fromJson(dynamic json) {
    if (json is String) {
      return BeatInfo(name: json);
    } else if (json is Map) {
      return BeatInfo(
        id: json['id']?.toString(),
        name: json['name']?.toString() ?? json['beatName']?.toString(),
        code: json['code']?.toString(),
      );
    }
    return BeatInfo();
  }
}

class EmployeeInfo {
  final String? name;
  final String? employeeCode;
  final String? designation;

  EmployeeInfo({
    this.name,
    this.employeeCode,
    this.designation,
  });

  factory EmployeeInfo.fromJson(Map<String, dynamic> json) {
    return EmployeeInfo(
      name: json['name']?.toString(),
      employeeCode: json['employeeCode']?.toString(),
      designation: json['designation']?.toString(),
    );
  }
}

class DashboardAttendance {
  final String? status;
  final String? checkInAt;
  final String? checkOutAt;
  final bool? canCheckIn;
  final bool? canCheckOut;
  final bool? staleOpenFromPreviousDay;

  DashboardAttendance({
    this.status,
    this.checkInAt,
    this.checkOutAt,
    this.canCheckIn,
    this.canCheckOut,
    this.staleOpenFromPreviousDay,
  });

  factory DashboardAttendance.fromJson(Map<String, dynamic> json) {
    return DashboardAttendance(
      status: json['status']?.toString(),
      checkInAt: json['checkInAt']?.toString(),
      checkOutAt: json['checkOutAt']?.toString(),
      canCheckIn: json['canCheckIn'] as bool?,
      canCheckOut: json['canCheckOut'] as bool?,
      staleOpenFromPreviousDay: json['staleOpenFromPreviousDay'] as bool?,
    );
  }
}

class TodaySummary {
  final num? plannedVisits;
  final num? completedVisits;
  final num? inProgressVisits;
  final num? pendingVisits;
  final num? unplannedVisits;
  final num? ordersCount;
  final num? ordersValue;

  TodaySummary({
    this.plannedVisits,
    this.completedVisits,
    this.inProgressVisits,
    this.pendingVisits,
    this.unplannedVisits,
    this.ordersCount,
    this.ordersValue,
  });

  factory TodaySummary.fromJson(Map<String, dynamic> json) {
    return TodaySummary(
      plannedVisits: json['plannedVisits'] as num?,
      completedVisits: json['completedVisits'] as num?,
      inProgressVisits: json['inProgressVisits'] as num?,
      pendingVisits: json['pendingVisits'] as num?,
      unplannedVisits: json['unplannedVisits'] as num?,
      ordersCount: json['ordersCount'] as num?,
      ordersValue: json['ordersValue'] as num?,
    );
  }
}

class TodayBusinessItem {
  final String? type;
  final String? salesType;
  final num? amount;
  final num? target;
  final num? orders;
  final num? pending;

  TodayBusinessItem({
    this.type,
    this.salesType,
    this.amount,
    this.target,
    this.orders,
    this.pending,
  });

  factory TodayBusinessItem.fromJson(Map<String, dynamic> json) {
    return TodayBusinessItem(
      type: json['type']?.toString() ?? json['title']?.toString(),
      salesType: json['salesType']?.toString() ?? json['subtitle']?.toString(),
      amount: json['amount'] as num? ?? json['sales'] as num?,
      target: json['target'] as num?,
      orders: json['orders'] as num? ?? json['ordersCount'] as num?,
      pending: json['pending'] as num? ?? json['pendingOrders'] as num?,
    );
  }
}

class JourneySummary {
  final num? planned;
  final num? done;
  final num? productive;
  final num? unplanned;
  final num? missed;
  final String? nextOutletName;
  final String? nextOutletArea;
  final num? distanceKm;
  final num? etaMins;

  JourneySummary({
    this.planned,
    this.done,
    this.productive,
    this.unplanned,
    this.missed,
    this.nextOutletName,
    this.nextOutletArea,
    this.distanceKm,
    this.etaMins,
  });

  factory JourneySummary.fromJson(Map<String, dynamic> json) {
    return JourneySummary(
      planned: json['planned'] as num? ?? json['plan'] as num?,
      done: json['done'] as num? ?? json['completed'] as num?,
      productive: json['productive'] as num? ?? json['prod'] as num?,
      unplanned: json['unplanned'] as num? ?? json['unpl'] as num?,
      missed: json['missed'] as num? ?? json['miss'] as num?,
      nextOutletName: json['nextOutletName']?.toString() ?? json['nextName']?.toString(),
      nextOutletArea: json['nextOutletArea']?.toString() ?? json['nextArea']?.toString(),
      distanceKm: json['distanceKm'] as num? ?? json['distance'] as num?,
      etaMins: json['etaMins'] as num? ?? json['eta'] as num?,
    );
  }
}

class JourneyItem {
  final String? id;
  final String? outletName;
  final String? area;
  final String? status;
  final num? distanceKm;
  final num? etaMins;
  final bool? isNext;

  JourneyItem({
    this.id,
    this.outletName,
    this.area,
    this.status,
    this.distanceKm,
    this.etaMins,
    this.isNext,
  });

  factory JourneyItem.fromJson(Map<String, dynamic> json) {
    return JourneyItem(
      id: json['id']?.toString() ?? json['outletId']?.toString(),
      outletName: json['outletName']?.toString() ?? json['name']?.toString(),
      area: json['area']?.toString(),
      status: json['status']?.toString(),
      distanceKm: json['distanceKm'] as num? ?? json['distance'] as num?,
      etaMins: json['etaMins'] as num? ?? json['eta'] as num?,
      isNext: json['isNext'] as bool?,
    );
  }
}

class TargetKpisInfo {
  final Map<String, dynamic>? byCustomerType;
  final num? unplannedVisits;
  final ProductiveOutletsInfo? productiveOutlets;
  final num? unplannedRevenue;

  TargetKpisInfo({
    this.byCustomerType,
    this.unplannedVisits,
    this.productiveOutlets,
    this.unplannedRevenue,
  });

  factory TargetKpisInfo.fromJson(Map<String, dynamic> json) {
    return TargetKpisInfo(
      byCustomerType: json['byCustomerType'] is Map ? Map<String, dynamic>.from(json['byCustomerType']) : null,
      unplannedVisits: json['unplannedVisits'] as num?,
      productiveOutlets: json['productiveOutlets'] != null
          ? ProductiveOutletsInfo.fromJson(json['productiveOutlets'])
          : null,
      unplannedRevenue: json['unplannedRevenue'] as num? ?? json['unplannedSales'] as num?,
    );
  }
}

class ProductiveOutletsInfo {
  final num? productive;
  final num? visited;

  ProductiveOutletsInfo({this.productive, this.visited});

  factory ProductiveOutletsInfo.fromJson(Map<String, dynamic> json) {
    return ProductiveOutletsInfo(
      productive: json['productive'] as num? ?? json['prod'] as num?,
      visited: json['visited'] as num?,
    );
  }
}

class CoverageMetrics {
  final num? plannedVisits;
  final num? visited;
  final num? productive;
  final num? coveragePercent;
  final num? productivityPercent;

  CoverageMetrics({
    this.plannedVisits,
    this.visited,
    this.productive,
    this.coveragePercent,
    this.productivityPercent,
  });

  factory CoverageMetrics.fromJson(Map<String, dynamic> json) {
    return CoverageMetrics(
      plannedVisits: json['plannedVisits'] as num?,
      visited: json['visited'] as num?,
      productive: json['productive'] as num?,
      coveragePercent: json['coveragePercent'] as num?,
      productivityPercent: json['productivityPercent'] as num?,
    );
  }
}

class PerformanceMetrics {
  final String? currentPeriod;
  final String? previousPeriod;
  final MetricComparison? sales;
  final MetricComparison? coverage;
  final MetricComparison? productivity;
  final num? collection;
  final num? newBusiness;
  final num? rank;

  PerformanceMetrics({
    this.currentPeriod,
    this.previousPeriod,
    this.sales,
    this.coverage,
    this.productivity,
    this.collection,
    this.newBusiness,
    this.rank,
  });

  factory PerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return PerformanceMetrics(
      currentPeriod: json['currentPeriod']?.toString(),
      previousPeriod: json['previousPeriod']?.toString(),
      sales: json['sales'] != null ? MetricComparison.fromJson(json['sales']) : null,
      coverage: json['coverage'] != null ? MetricComparison.fromJson(json['coverage']) : null,
      productivity: json['productivity'] != null ? MetricComparison.fromJson(json['productivity']) : null,
      collection: json['collection'] as num?,
      newBusiness: json['newBusiness'] as num?,
      rank: json['rank'] as num?,
    );
  }
}

class MetricComparison {
  final num? current;
  final num? previous;
  final num? changePercent;

  MetricComparison({
    this.current,
    this.previous,
    this.changePercent,
  });

  factory MetricComparison.fromJson(Map<String, dynamic> json) {
    return MetricComparison(
      current: json['current'] as num?,
      previous: json['previous'] as num?,
      changePercent: json['changePercent'] as num?,
    );
  }
}

class DashboardDataAvailability {
  final bool orders;
  final bool collection;
  final bool newBusiness;
  final bool rank;
  final bool lateStatus;
  final bool targets;

  DashboardDataAvailability({
    this.orders = true,
    this.collection = false,
    this.newBusiness = false,
    this.rank = false,
    this.lateStatus = true,
    this.targets = false,
  });

  factory DashboardDataAvailability.fromJson(Map<String, dynamic> json) {
    return DashboardDataAvailability(
      orders: json['orders'] as bool? ?? true,
      collection: json['collection'] as bool? ?? false,
      newBusiness: json['newBusiness'] as bool? ?? false,
      rank: json['rank'] as bool? ?? false,
      lateStatus: json['lateStatus'] as bool? ?? true,
      targets: json['targets'] as bool? ?? false,
    );
  }
}
