import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../config/api_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/daily_visit_report_models.dart';

class DailyVisitReportApiService {
  String get baseUrl => ApiConfig.baseUrl;

  Future<Map<String, String>> _getHeaders() async {
    final token = SharedPrefsManager.getToken();
    return {
      "Accept": "application/json",
      "Content-Type": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
    };
  }

  void _log(String tag, String message) {
    if (kDebugMode) {
      developer.log(message, name: tag);
    }
  }

  /// 1. API 1 - Daily Visit Reports Summary
  /// GET /api/v1/sfa/daily-visit-plan/summary?from=YYYY-MM-DD&to=YYYY-MM-DD
  Future<DailyVisitSummaryResponse> getSummary({
    required String from,
    required String to,
  }) async {
    final queryParams = {
      'from': from,
      'to': to,
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/daily-visit-plan/summary")
        .replace(queryParameters: queryParams);

    final headers = await _getHeaders();
    _log("DAILY_VISIT_API", "GET /api/v1/sfa/daily-visit-plan/summary ($from to $to)");

    try {
      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));
      _log("DAILY_VISIT_API", "GET /summary Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return DailyVisitSummaryResponse.fromJson(decoded);
      } else {
        throw ApiException.fromResponse(
          response.statusCode,
          response.body,
          defaultTitle: 'Failed to load Daily Visit Summary',
        );
      }
    } on TimeoutException {
      throw ApiException(
        statusCode: 408,
        title: 'Request Timeout',
        message: 'The server took too long to respond. Please check your connection and try again.',
        errors: const [],
        rawBody: '',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        statusCode: 0,
        message: 'Network error occurred while fetching summary: $e',
        title: 'Network Failure',
        errors: const [],
        rawBody: '',
      );
    }
  }

  /// 2. API 2 - Customer Details / Drill-down
  /// GET /api/v1/sfa/daily-visit-plan/customers?from=YYYY-MM-DD&to=YYYY-MM-DD&page=0&size=20
  Future<DailyVisitCustomersResponse> getCustomers({
    required String from,
    required String to,
    String? classification,
    String? status,
    String? customerType,
    int page = 0,
    int size = 20,
  }) async {
    final queryParams = <String, String>{
      'from': from,
      'to': to,
      'page': page.toString(),
      'size': size.clamp(1, 100).toString(),
      if (classification != null && classification.trim().isNotEmpty)
        'classification': classification.trim().toUpperCase(),
      if (status != null && status.trim().isNotEmpty)
        'status': status.trim().toUpperCase(),
      if (customerType != null && customerType.trim().isNotEmpty)
        'customerType': customerType.trim().toUpperCase(),
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/daily-visit-plan/customers")
        .replace(queryParameters: queryParams);

    final headers = await _getHeaders();
    _log("DAILY_VISIT_API", "GET /api/v1/sfa/daily-visit-plan/customers (page=$page)");

    try {
      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));
      _log("DAILY_VISIT_API", "GET /customers Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return DailyVisitCustomersResponse.fromJson(decoded);
      } else {
        throw ApiException.fromResponse(
          response.statusCode,
          response.body,
          defaultTitle: 'Failed to load Customer Details',
        );
      }
    } on TimeoutException {
      throw ApiException(
        statusCode: 408,
        title: 'Request Timeout',
        message: 'The server took too long to respond. Please check your connection and try again.',
        errors: const [],
        rawBody: '',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        statusCode: 0,
        message: 'Network error occurred while fetching customer list: $e',
        title: 'Network Failure',
        errors: const [],
        rawBody: '',
      );
    }
  }

  /// 3. API 3 - Weekly and Monthly Comparison
  /// GET /api/v1/sfa/daily-visit-plan/comparison?compare=WEEK&date=YYYY-MM-DD
  Future<DailyVisitComparisonResponse> getComparison({
    required String compare, // WEEK or MONTH
    required String date, // YYYY-MM-DD
  }) async {
    final queryParams = <String, String>{
      'compare': compare.toUpperCase(),
      'date': date,
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/daily-visit-plan/comparison")
        .replace(queryParameters: queryParams);

    final headers = await _getHeaders();
    _log("DAILY_VISIT_API", "GET /api/v1/sfa/daily-visit-plan/comparison ($compare date=$date)");

    try {
      final response = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));
      _log("DAILY_VISIT_API", "GET /comparison Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return DailyVisitComparisonResponse.fromJson(decoded);
      } else {
        throw ApiException.fromResponse(
          response.statusCode,
          response.body,
          defaultTitle: 'Failed to load Performance Comparison',
        );
      }
    } on TimeoutException {
      throw ApiException(
        statusCode: 408,
        title: 'Request Timeout',
        message: 'The server took too long to respond. Please check your connection and try again.',
        errors: const [],
        rawBody: '',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        statusCode: 0,
        message: 'Network error occurred while fetching comparison: $e',
        title: 'Network Failure',
        errors: const [],
        rawBody: '',
      );
    }
  }
}
