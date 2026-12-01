import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/dashboard_home_models.dart';

class DashboardApiService {
  final String baseUrl = "https://api-staging.rahulpatel.online";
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

  Future<DashboardHomeResponse> getDashboardHome({String? date}) async {
    final endpoint = "/api/v1/sfa/dashboard/home";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      return DashboardHomeResponse(
        success: false,
        message: "Authentication token not found.",
      );
    }

    try {
      final queryParams = <String, dynamic>{};
      if (date != null && date.isNotEmpty) {
        queryParams['date'] = date;
      }

      final response = await _dio.get(
        endpoint,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final data = response.data;
      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      return DashboardHomeResponse.fromJson(json);
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching Dashboard Home API: $e");
      }
      return DashboardHomeResponse(
        success: false,
        message: e.toString(),
      );
    }
  }
}
