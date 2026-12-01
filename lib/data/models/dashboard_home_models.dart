import 'dart:convert';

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
  final EmployeeInfo? employee;
  final String? beat;
  final DashboardAttendance? attendance;
  final TodaySummary? todaySummary;
  final List<dynamic>? todayBusiness;
  final List<dynamic>? journey;
  final Map<String, dynamic>? targetKpis;
  final CoverageMetrics? coverage;
  final PerformanceMetrics? performance;
  final DashboardDataAvailability? dataAvailability;

  DashboardHomeData({
    this.employee,
    this.beat,
    this.attendance,
    this.todaySummary,
    this.todayBusiness,
    this.journey,
    this.targetKpis,
    this.coverage,
    this.performance,
    this.dataAvailability,
  });

  factory DashboardHomeData.fromJson(Map<String, dynamic> json) {
    return DashboardHomeData(
      employee: json['employee'] != null ? EmployeeInfo.fromJson(json['employee']) : null,
      beat: json['beat']?.toString(),
      attendance: json['attendance'] != null ? DashboardAttendance.fromJson(json['attendance']) : null,
      todaySummary: json['todaySummary'] != null ? TodaySummary.fromJson(json['todaySummary']) : null,
      todayBusiness: json['todayBusiness'] is List ? json['todayBusiness'] : null,
      journey: json['journey'] is List ? json['journey'] : null,
      targetKpis: json['targetKpis'] is Map ? Map<String, dynamic>.from(json['targetKpis']) : null,
      coverage: json['coverage'] != null ? CoverageMetrics.fromJson(json['coverage']) : null,
      performance: json['performance'] != null ? PerformanceMetrics.fromJson(json['performance']) : null,
      dataAvailability: json['dataAvailability'] != null ? DashboardDataAvailability.fromJson(json['dataAvailability']) : null,
    );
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
  final dynamic plannedVisits;
  final dynamic ordersCount;

  TodaySummary({
    this.plannedVisits,
    this.ordersCount,
  });

  factory TodaySummary.fromJson(Map<String, dynamic> json) {
    return TodaySummary(
      plannedVisits: json['plannedVisits'],
      ordersCount: json['ordersCount'],
    );
  }
}

class CoverageMetrics {
  final dynamic coveragePercent;
  final dynamic productivityPercent;

  CoverageMetrics({
    this.coveragePercent,
    this.productivityPercent,
  });

  factory CoverageMetrics.fromJson(Map<String, dynamic> json) {
    return CoverageMetrics(
      coveragePercent: json['coveragePercent'],
      productivityPercent: json['productivityPercent'],
    );
  }
}

class PerformanceMetrics {
  final SalesPerformance? sales;
  final dynamic collection;
  final dynamic newBusiness;
  final dynamic rank;

  PerformanceMetrics({
    this.sales,
    this.collection,
    this.newBusiness,
    this.rank,
  });

  factory PerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return PerformanceMetrics(
      sales: json['sales'] != null ? SalesPerformance.fromJson(json['sales']) : null,
      collection: json['collection'],
      newBusiness: json['newBusiness'],
      rank: json['rank'],
    );
  }
}

class SalesPerformance {
  final dynamic current;
  final dynamic previous;
  final dynamic changePercent;

  SalesPerformance({
    this.current,
    this.previous,
    this.changePercent,
  });

  factory SalesPerformance.fromJson(Map<String, dynamic> json) {
    return SalesPerformance(
      current: json['current'],
      previous: json['previous'],
      changePercent: json['changePercent'],
    );
  }
}

class DashboardDataAvailability {
  final bool lateStatus;

  DashboardDataAvailability({
    this.lateStatus = true,
  });

  factory DashboardDataAvailability.fromJson(Map<String, dynamic> json) {
    return DashboardDataAvailability(
      lateStatus: json['lateStatus'] as bool? ?? true,
    );
  }
}
