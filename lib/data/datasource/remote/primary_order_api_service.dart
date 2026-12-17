import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../config/api_config.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/primary_order_models.dart';

class PrimaryOrderApiException implements Exception {
  final int statusCode;
  final String? code;
  final String message;
  final dynamic details;

  PrimaryOrderApiException({
    required this.statusCode,
    this.code,
    required this.message,
    this.details,
  });

  factory PrimaryOrderApiException.fromResponse(int statusCode, String body) {
    String message = '';
    String? code;
    dynamic details;

    try {
      final json = jsonDecode(body);
      if (json is Map) {
        if (json['message'] != null && json['message'].toString().isNotEmpty) {
          message = json['message'].toString();
        }
        if (json['code'] != null) {
          code = json['code'].toString();
        }
        if (json['details'] != null) {
          details = json['details'];
        } else if (json['errors'] != null) {
          details = json['errors'];
        }
      }
    } catch (_) {}

    if (message.isEmpty) {
      switch (statusCode) {
        case 400:
          message = 'Invalid order details or supplier mapping.';
          break;
        case 403:
          message = 'Access denied to primary orders.';
          break;
        case 404:
          message = 'Supplier or primary order not found.';
          break;
        case 409:
          message = 'Order reference conflict. Duplicate client reference with modified payload.';
          break;
        default:
          message = 'Primary order request failed ($statusCode)';
      }
    }

    return PrimaryOrderApiException(
      statusCode: statusCode,
      code: code,
      message: message,
      details: details,
    );
  }

  @override
  String toString() => message;
}

class PrimaryOrderApiService {
  String get baseUrl => ApiConfig.baseUrl;

  Future<Map<String, String>> _getHeaders() async {
    final token = SharedPrefsManager.getToken();
    return {
      "Accept": "application/json",
      "Content-Type": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
    };
  }

  void _logInChunks(String text) {
    const int chunkSize = 800;
    final lines = text.split('\n');
    for (final line in lines) {
      if (line.length <= chunkSize) {
        debugPrint(line);
      } else {
        for (int i = 0; i < line.length; i += chunkSize) {
          final end = (i + chunkSize < line.length) ? i + chunkSize : line.length;
          debugPrint(line.substring(i, end));
        }
      }
    }
  }

  void _logApiCall({
    required String method,
    required String url,
    required Map<String, String> headers,
    required Object? requestBody,
    required DateTime startTime,
    required http.Response? response,
    required Object? error,
  }) {
    if (!kDebugMode) return;

    final endTime = DateTime.now();
    final executionTimeMs = endTime.difference(startTime).inMilliseconds;

    final maskedHeaders = Map<String, String>.from(headers);
    if (maskedHeaders.containsKey('Authorization')) {
      final auth = maskedHeaders['Authorization']!;
      if (auth.length > 15) {
        maskedHeaders['Authorization'] = '${auth.substring(0, 12)}...[MASKED]';
      } else {
        maskedHeaders['Authorization'] = 'Bearer [MASKED]';
      }
    }

    String prettyReqBody = 'N/A';
    if (requestBody != null) {
      if (requestBody is String) {
        try {
          final parsed = jsonDecode(requestBody);
          prettyReqBody = const JsonEncoder.withIndent('  ').convert(parsed);
        } catch (_) {
          prettyReqBody = requestBody;
        }
      } else {
        try {
          prettyReqBody = const JsonEncoder.withIndent('  ').convert(requestBody);
        } catch (_) {
          prettyReqBody = jsonEncode(requestBody);
        }
      }
    }

    String prettyRespBody = response?.body ?? 'N/A';
    if (response != null && response.body.isNotEmpty) {
      try {
        final parsedResp = jsonDecode(response.body);
        prettyRespBody = const JsonEncoder.withIndent('  ').convert(parsedResp);
      } catch (_) {
        prettyRespBody = response.body;
      }
    }

    final StringBuffer buffer = StringBuffer();
    buffer.writeln("\n==================================================");
    buffer.writeln(">>> [PRIMARY ORDER API REQUEST & RESPONSE]");
    buffer.writeln("Method            : $method");
    buffer.writeln("Complete API URL  : $url");
    buffer.writeln("Timestamp         : ${startTime.toIso8601String()}");
    buffer.writeln("Request Headers   : ${jsonEncode(maskedHeaders)}");
    buffer.writeln("Request Body      :\n$prettyReqBody");
    buffer.writeln("--------------------------------------------------");

    if (response != null) {
      buffer.writeln("<<< [PRIMARY ORDER API RESPONSE]");
      buffer.writeln("HTTP Status Code  : ${response.statusCode}");
      buffer.writeln("Execution Time    : ${executionTimeMs}ms");
      buffer.writeln("Complete Body     :\n$prettyRespBody");
    }

    if (error != null) {
      buffer.writeln("!!! [PRIMARY ORDER API ERROR]");
      buffer.writeln("Error Details     : $error");
      buffer.writeln("Execution Time    : ${executionTimeMs}ms");
    }

    buffer.writeln("==================================================\n");
    _logInChunks(buffer.toString());
  }

  // 1. GET /primary-orders/distributors/{distributorUuid}/suppliers
  Future<List<PrimaryOrderSupplierModel>> getSuppliers(String distributorUuid) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/primary-orders/distributors/$distributorUuid/suppliers";
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(Uri.parse(url), headers: headers);
      _logApiCall(
        method: "GET",
        url: url,
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        dynamic dataRaw;
        if (json is Map) {
          dataRaw = json['data'] ?? json['suppliers'] ?? json['content'];
        } else if (json is List) {
          dataRaw = json;
        }

        if (dataRaw is List) {
          return dataRaw
              .whereType<Map<String, dynamic>>()
              .map((item) => PrimaryOrderSupplierModel.fromJson(item))
              .toList();
        }
        return [];
      } else {
        throw PrimaryOrderApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: url,
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // 2. GET /primary-orders/distributors/{distributorUuid}/suppliers/{supplierUuid}/products
  Future<PrimaryOrderProductResponse> getProducts(
    String distributorUuid,
    String supplierUuid, {
    String? q,
    int page = 0,
    int size = 20,
  }) async {
    final startTime = DateTime.now();
    final queryParams = <String, String>{
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      'page': page.toString(),
      'size': size.toString(),
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/primary-orders/distributors/$distributorUuid/suppliers/$supplierUuid/products")
        .replace(queryParameters: queryParams);
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(uri, headers: headers);
      _logApiCall(
        method: "GET",
        url: uri.toString(),
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if(response.statusCode == 200) {
        return PrimaryOrderProductResponse.fromJson(jsonDecode(response.body));
      } else {
        throw PrimaryOrderApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: uri.toString(),
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // 3. POST /primary-orders
  Future<PrimaryOrderDetailResponse> createPrimaryOrder(
    PrimaryOrderCreateRequest request,
  ) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/primary-orders";
    final headers = await _getHeaders();
    final bodyJson = jsonEncode(request.toJson());

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: bodyJson,
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: bodyJson,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return PrimaryOrderDetailResponse.fromJson(jsonDecode(response.body));
      } else {
        throw PrimaryOrderApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: bodyJson,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // 4. GET /primary-orders
  Future<PrimaryOrderListResponse> getPrimaryOrders({
    int page = 0,
    int size = 20,
  }) async {
    final startTime = DateTime.now();
    final queryParams = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/primary-orders")
        .replace(queryParameters: queryParams);
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(uri, headers: headers);
      _logApiCall(
        method: "GET",
        url: uri.toString(),
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        return PrimaryOrderListResponse.fromJson(jsonDecode(response.body));
      } else {
        throw PrimaryOrderApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: uri.toString(),
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // 5. GET /primary-orders/{orderUuid}
  Future<PrimaryOrderDetailResponse> getPrimaryOrderDetail(String orderUuid) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/primary-orders/$orderUuid";
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(Uri.parse(url), headers: headers);
      _logApiCall(
        method: "GET",
        url: url,
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        return PrimaryOrderDetailResponse.fromJson(jsonDecode(response.body));
      } else {
        throw PrimaryOrderApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: url,
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }
  //////
}
