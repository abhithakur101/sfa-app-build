import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../core/network/api_exception.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/unplanned_customers_response.dart';
import '../../models/my_geographies_response.dart';
import '../../models/visit_plan_customers_response.dart';
import '../../models/create_visit_plan_models.dart';
import '../../models/my_visits_response.dart';
import '../../../config/api_config.dart';
import '../../models/visit_plan_models.dart';

class VisitPlansApiService {
  String get baseUrl => ApiConfig.baseUrl;

  void _logChunked(String tag, String message, {int chunkSize = 800}) {
    if (message.length <= chunkSize) {
      developer.log(message, name: tag);
      print("[$tag] $message");
    } else {
      int totalChunks = (message.length / chunkSize).ceil();
      for (int i = 0; i < message.length; i += chunkSize) {
        final end = (i + chunkSize < message.length) ? i + chunkSize : message.length;
        final chunk = message.substring(i, end);
        final chunkIndex = (i / chunkSize).floor() + 1;
        final chunkHeader = "--- Chunk [$chunkIndex/$totalChunks] ---\n";
        developer.log("$chunkHeader$chunk", name: tag);
        print("[$tag] $chunkHeader$chunk");
      }
    }
  }

  Map<String, String> _maskHeaders(Map<String, String> headers) {
    final masked = Map<String, String>.from(headers);
    if (masked.containsKey('Authorization')) {
      final token = masked['Authorization']!;
      if (token.startsWith('Bearer ')) {
        final actualToken = token.substring(7);
        if (actualToken.length > 10) {
          masked['Authorization'] =
              'Bearer ${actualToken.substring(0, 6)}...${actualToken.substring(actualToken.length - 4)} [MASKED]';
        } else {
          masked['Authorization'] = 'Bearer [MASKED]';
        }
      } else {
        masked['Authorization'] = '[MASKED]';
      }
    }
    return masked;
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = SharedPrefsManager.getToken();
    return {
      "Accept": "application/json",
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  Future<MyGeographiesResponse> getMyGeographies() async {
    final uri = Uri.parse("$baseUrl/api/v1/sfa/visit-plans/my-geographies");
    final response = await http.get(uri, headers: await _getHeaders());

    if (kDebugMode) {
      print("GET /my-geographies status: ${response.statusCode}, body: ${response.body}");
    }

    if (response.statusCode == 200) {
      return MyGeographiesResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
          "Failed to load geographies: ${response.statusCode} - ${response.body}");
    }
  }

  /// Primary Customers API
  /// GET /api/v1/sfa/customers
  Future<VisitPlanCustomersResponse> getCustomers({
    required String planType,
    bool? planned,
    String type = 'ALL',
    String? date,
    String? destinationGeographyUuid,
    String? search,
    String? sort,
    double? latitude,
    double? longitude,
    int page = 0,
    int size = 20,
    String view = 'summary',
  }) async {
    final clampedSize = size.clamp(1, 100).toInt();
    final queryParams = <String, String>{
      'planType': planType,
      'view': view,
      if (planned != null) 'planned': planned.toString(),
      if (type != 'ALL') ...{
        'type': type,
        'customerType': type,
        'customerTypeCode': type,
      },
      if (date != null && date.trim().isNotEmpty) 'date': date.trim(),
      if (destinationGeographyUuid != null && destinationGeographyUuid.trim().isNotEmpty) ...{
        'destinationGeographyUuid': destinationGeographyUuid.trim(),
        'destinationGeoGraphyUuid': destinationGeographyUuid.trim(),
      },
      if (search != null && search.trim().isNotEmpty) ...{
        'search': search.trim(),
        'q': search.trim(),
      },
      if (sort != null && sort.trim().isNotEmpty) 'sort': sort.trim(),
      if (latitude != null) 'latitude': latitude.toString(),
      if (longitude != null) 'longitude': longitude.toString(),
      'page': page.toString(),
      'size': clampedSize.toString(),
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/customers")
        .replace(queryParameters: queryParams);

    final headers = await _getHeaders();
    final maskedHeaders = _maskHeaders(headers);

    final requestLogBuffer = StringBuffer();
    requestLogBuffer.writeln("==================== BUSINESS PARTNER CUSTOMER REQUEST ====================");
    requestLogBuffer.writeln("HTTP Method: GET");
    requestLogBuffer.writeln("Complete API URL: $uri");
    requestLogBuffer.writeln("Request Headers:");
    maskedHeaders.forEach((key, value) {
      requestLogBuffer.writeln("  $key: $value");
    });
    requestLogBuffer.writeln("Query Parameters:");
    queryParams.forEach((key, value) {
      requestLogBuffer.writeln("  $key: $value");
    });
    requestLogBuffer.writeln("Complete Request Body: None (GET Request)");
    requestLogBuffer.writeln("==========================================================================");

    _logChunked("BUSINESS_PARTNER_CUSTOMER_REQUEST", requestLogBuffer.toString());

    if (kDebugMode) {
      print("GET /api/v1/sfa/customers request URL: $uri");
    }

    try {
      final response = await http.get(uri, headers: headers);

      final responseLogBuffer = StringBuffer();
      responseLogBuffer.writeln("==================== BUSINESS PARTNER CUSTOMER RESPONSE ====================");
      responseLogBuffer.writeln("HTTP Status Code: ${response.statusCode}");
      responseLogBuffer.writeln("Complete API URL: $uri");
      responseLogBuffer.writeln("Complete Response Body:");
      responseLogBuffer.writeln(response.body);
      responseLogBuffer.writeln("===========================================================================");

      _logChunked("BUSINESS_PARTNER_CUSTOMER_RESPONSE", responseLogBuffer.toString());

      if (kDebugMode) {
        print("GET /api/v1/sfa/customers status: ${response.statusCode}, body: ${response.body}");
      }

      if (response.statusCode == 200) {
        return VisitPlanCustomersResponse.fromJson(jsonDecode(response.body));
      } else {
        final errorLogBuffer = StringBuffer();
        errorLogBuffer.writeln("==================== BUSINESS PARTNER CUSTOMER ERROR ====================");
        errorLogBuffer.writeln("HTTP Status Code: ${response.statusCode}");
        errorLogBuffer.writeln("Complete API URL: $uri");
        errorLogBuffer.writeln("API Error Response Body:");
        errorLogBuffer.writeln(response.body);
        errorLogBuffer.writeln("=========================================================================");

        _logChunked("BUSINESS_PARTNER_CUSTOMER_ERROR", errorLogBuffer.toString());

        throw Exception(
            "Failed to load customers: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      if (e is! Exception || !e.toString().contains("Failed to load customers")) {
        final errorLogBuffer = StringBuffer();
        errorLogBuffer.writeln("==================== BUSINESS PARTNER CUSTOMER ERROR ====================");
        errorLogBuffer.writeln("Exception: ${e.toString()}");
        errorLogBuffer.writeln("Complete API URL: $uri");
        errorLogBuffer.writeln("=========================================================================");

        _logChunked("BUSINESS_PARTNER_CUSTOMER_ERROR", errorLogBuffer.toString());
      }
      rethrow;
    }
  }

  /// Wrapper for backward compatibility
  Future<VisitPlanCustomersResponse> getVisitPlanCustomers({
    required String planType,
    String type = 'ALL',
    String? date,
    String? destinationGeographyUuid,
    String? search,
    String? sort,
    double? latitude,
    double? longitude,
    int page = 0,
    int size = 20,
  }) async {
    return getCustomers(
      planType: planType,
      type: type,
      date: date,
      destinationGeographyUuid: destinationGeographyUuid,
      search: search,
      sort: sort,
      latitude: latitude,
      longitude: longitude,
      page: page,
      size: size,
    );
  }

  /// My Visits / My Plans API
  /// GET /api/v1/sfa/visits
  Future<MyVisitsResponse> getMyVisits({
    String scope = 'MINE',
    String? date,
    int page = 0,
    int size = 20,
  }) async {
    final queryParams = <String, String>{
      'scope': scope,
      if (date != null && date.trim().isNotEmpty) 'date': date.trim(),
      'page': page.toString(),
      'size': size.toString(),
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/visits")
        .replace(queryParameters: queryParams);

    if (kDebugMode) {
      print("GET /api/v1/sfa/visits request URL: $uri");
    }

    final response = await http.get(uri, headers: await _getHeaders());

    if (kDebugMode) {
      print("GET /api/v1/sfa/visits status: ${response.statusCode}, body: ${response.body}");
    }

    if (response.statusCode == 200) {
      return MyVisitsResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
          "Failed to load my visits: ${response.statusCode} - ${response.body}");
    }
  }

  /// GET /api/v1/sfa/visit-plans
  Future<VisitPlanResponseModel> getVisitPlans({
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    final queryParams = <String, String>{
      if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
      'page': page.toString(),
      'size': size.toString(),
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/visit-plans")
        .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    if (kDebugMode) {
      print("GET /api/v1/sfa/visit-plans request URL: $uri");
    }

    final response = await http.get(uri, headers: await _getHeaders());

    if (kDebugMode) {
      print("GET /api/v1/sfa/visit-plans status: ${response.statusCode}, body: ${response.body}");
    }

    if (response.statusCode == 200) {
      return VisitPlanResponseModel.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
          "Failed to load visit plans: ${response.statusCode} - ${response.body}");
    }
  }

  /// Submit for Approval API
  /// POST /api/v1/sfa/visit-plans
  Future<SubmitPlanResponse> createVisitPlan(Map<String, dynamic> body) async {
    final uri = Uri.parse("$baseUrl/api/v1/sfa/visit-plans");
    final jsonBody = jsonEncode(body);

    if (kDebugMode) {
      print("POST /api/v1/sfa/visit-plans payload: $jsonBody");
    }

    final response = await http.post(
      uri,
      headers: await _getHeaders(),
      body: jsonBody,
    );

    if (kDebugMode) {
      print("POST /api/v1/sfa/visit-plans status: ${response.statusCode}, body: ${response.body}");
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return SubmitPlanResponse.fromJson(jsonDecode(response.body));
    } else {
      throw ApiException.fromResponse(
        response.statusCode,
        response.body,
        defaultTitle: 'Unable to Create Plan',
      );
    }
  }

  /// Deprecated legacy endpoint wrapper for backward compatibility
  Future<UnplannedCustomersResponse> getUnplannedCustomers({
    required String date,
    int page = 0,
    int size = 20,
    String planType = 'LOCAL',
    String? destinationGeoGraphyUuid,
  }) async {
    try {
      final res = await getVisitPlanCustomers(
        planType: planType,
        type: 'UNPLANNED',
        date: date,
        destinationGeographyUuid: destinationGeoGraphyUuid,
        page: page,
        size: size,
      );

      final content = (res.data?.content ?? []).map((c) {
        return UnplannedCustomer(
          uuid: c.uuid,
          customerCode: c.customerCode,
          shopName: c.shopName,
          area: c.area,
          latitude: c.latitude,
          longitude: c.longitude,
          distanceKm: c.distanceKm,
          outstandingAmount: c.outstandingAmount,
          lastOrderDays: c.lastOrderDays,
        );
      }).toList();

      return UnplannedCustomersResponse(
        success: res.success,
        code: res.code,
        message: res.message,
        data: UnplannedCustomersData(
          content: content,
          page: res.data?.page ?? page,
          size: res.data?.size ?? size,
          totalElements: res.data?.totalElements ?? content.length,
          totalPages: res.data?.totalPages ?? 1,
        ),
      );
    } catch (_) {
      final queryParams = <String, String>{
        'date': date,
        'page': page.toString(),
        'size': size.toString(),
        'planType': planType,
        if (destinationGeoGraphyUuid != null && destinationGeoGraphyUuid.isNotEmpty) ...{
          'destinationGeoGraphyUuid': destinationGeoGraphyUuid,
          'destinationGeographyUuid': destinationGeoGraphyUuid,
        },
      };

      final uri = Uri.parse("$baseUrl/api/v1/sfa/visit-plans/unplanned-customers")
          .replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: await _getHeaders());

      if (response.statusCode == 200) {
        return UnplannedCustomersResponse.fromJson(jsonDecode(response.body));
      } else {
        throw Exception(
            "Failed to load unplanned customers: ${response.statusCode} - ${response.body}");
      }
    }
  }
}
