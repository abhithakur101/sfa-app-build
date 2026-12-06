import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../config/api_config.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/dashboard_home_models.dart';
export '../../models/dashboard_home_models.dart';

class DashboardApiService {
  String get baseUrl => ApiConfig.baseUrl;
  late final Dio _dio;

  DashboardApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {"Accept": "application/json"},
        validateStatus: (status) => status != null,
      ),
    );
  }

  /// Helper to print log messages in chunks without truncation in debug console
  void _logInChunks(String text) {
    if (text.isEmpty) return;
    final lines = text.split('\n');
    for (final line in lines) {
      if (line.length <= 800) {
        // ignore: avoid_print
        print(line);
      } else {
        for (int i = 0; i < line.length; i += 800) {
          final end = (i + 800 < line.length) ? i + 800 : line.length;
          // ignore: avoid_print
          print(line.substring(i, end));
        }
      }
    }
  }

  Future<DashboardHomeResponse> getDashboardHome({String? date}) async {
    final endpoint = "/api/v1/sfa/dashboard/home";
    final fullUrl = "$baseUrl$endpoint";
    final token = SharedPrefsManager.getToken();
    final maskedToken = (token != null && token.isNotEmpty)
        ? "Bearer ${token.length > 8 ? '${token.substring(0, 4)}***${token.substring(token.length - 4)}' : '[MASKED]'}"
        : "None";

    final queryParams = <String, dynamic>{};
    if (date != null && date.isNotEmpty) {
      queryParams['date'] = date;
    }

    final headers = <String, String>{
      "Accept": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
    };

    final maskedHeaders = <String, String>{
      "Accept": "application/json",
      "Authorization": maskedToken,
    };

    // 1. LOG REQUEST DETAILS
    final reqLog = StringBuffer();
    reqLog.writeln("========== DASHBOARD HOME API REQUEST ==========");
    reqLog.writeln("URL: $fullUrl");
    reqLog.writeln("Method: GET");
    reqLog.writeln("Headers: ${jsonEncode(maskedHeaders)}");
    reqLog.writeln("Query Parameters: ${queryParams.isNotEmpty ? jsonEncode(queryParams) : 'None'}");
    reqLog.writeln("Request Body: No Request Body");
    reqLog.writeln("================================================");
    _logInChunks(reqLog.toString());

    if (token == null || token.isEmpty) {
      final noTokenLog = StringBuffer();
      noTokenLog.writeln("========== DASHBOARD HOME API RESPONSE ==========");
      noTokenLog.writeln("Status: FAILED");
      noTokenLog.writeln("Error: Authentication token not found.");
      noTokenLog.writeln("=================================================");
      _logInChunks(noTokenLog.toString());

      return DashboardHomeResponse(
        success: false,
        message: "Authentication token not found.",
      );
    }

    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
        options: Options(headers: headers),
      );

      final statusCode = response.statusCode ?? 500;
      final responseHeaders = response.headers.map;
      final data = response.data;

      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data ?? {});

      final isSuccess = json['success'] as bool? ?? (statusCode >= 200 && statusCode < 300);
      final formattedJson = const JsonEncoder.withIndent('  ').convert(json);

      // 2. LOG RESPONSE DETAILS
      final resLog = StringBuffer();
      resLog.writeln("========== DASHBOARD HOME API RESPONSE ==========");
      resLog.writeln("HTTP Status Code: $statusCode");
      resLog.writeln("Response Headers: ${jsonEncode(responseHeaders)}");
      resLog.writeln("Success Status: $isSuccess");
      if (json.containsKey('code')) {
        resLog.writeln("Error Code: ${json['code']}");
      }
      if (json.containsKey('message')) {
        resLog.writeln("Message: ${json['message']}");
      }
      resLog.writeln("Response Body:");
      resLog.writeln(formattedJson);
      resLog.writeln("=================================================");
      _logInChunks(resLog.toString());

      return DashboardHomeResponse.fromJson(json);
    } catch (e) {
      final errLog = StringBuffer();
      errLog.writeln("========== DASHBOARD HOME API RESPONSE ==========");
      errLog.writeln("Success Status: false");
      if (e is DioException) {
        errLog.writeln("HTTP Status Code: ${e.response?.statusCode ?? 'N/A'}");
        errLog.writeln("Error Message: ${e.message}");
        if (e.response?.data != null) {
          errLog.writeln("Raw Error Response Data: ${e.response?.data}");
        }
      } else {
        errLog.writeln("Exception: $e");
      }
      errLog.writeln("=================================================");
      _logInChunks(errLog.toString());

      return DashboardHomeResponse(
        success: false,
        message: e.toString(),
      );
    }
  }
}
