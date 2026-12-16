import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../config/api_config.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/product_catalog_response.dart';
import '../../models/place_order_models.dart';

class ProductApiService {
  String get baseUrl => ApiConfig.baseUrl;
  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: {"Accept": "application/json"},
      validateStatus: (status) => status != null,
    ),
  );

  Future<ProductCatalogResponse> getProducts({
    int page = 0,
    int size = 20,
  }) async {
    final endpoint = "/api/v1/sfa/catalog/products";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    if (kDebugMode) {
      print("GET $endpoint query: page=$page, size=$size");
    }

    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: {'page': page, 'size': size},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      try {
        final data = response.data;
        if (data == null) {
          throw Exception(
            "Server returned empty body (Status: ${response.statusCode})",
          );
        }

        final Map<String, dynamic> json = data is String
            ? Map<String, dynamic>.from(jsonDecode(data))
            : Map<String, dynamic>.from(data);

        if (kDebugMode) {
          print("GET $endpoint Response (${response.statusCode}): ${jsonEncode(json)}");
        }

        final catalogResponse = ProductCatalogResponse.fromJson(json);

        if (response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300) {
          if (catalogResponse.success &&
              (catalogResponse.code == "SUCCESS" ||
                  catalogResponse.code == "200")) {
            return catalogResponse;
          } else {
            String msg = catalogResponse.message.isNotEmpty
                ? catalogResponse.message
                : "Failed to fetch products (Code: ${catalogResponse.code})";
            throw Exception(msg);
          }
        } else {
          String errorMessage = catalogResponse.message.isNotEmpty
              ? catalogResponse.message
              : "Server Error: ${response.statusCode}";
          throw Exception(errorMessage);
        }
      } catch (e) {
        if (e is Exception) rethrow;
        debugPrint("Parsing Error: $e");
        throw Exception(
          "Failed to process server response: ${response.statusCode}",
        );
      }
    } catch (e) {
      if (e is Exception) rethrow;
      debugPrint("Dio Error: $e");
      throw Exception("Failed to connect to server: $e");
    }
  }

  /// POST /api/v1/sfa/orders
  Future<PlaceOrderResponse> placeOrder(PlaceOrderRequest request) async {
    final endpoint = "/api/v1/sfa/orders";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please log in again.");
    }

    if (kDebugMode) {
      print("POST $endpoint Payload: ${jsonEncode(request.toJson())}");
    }

    try {
      final response = await _dio.post(
        endpoint,
        data: request.toJson(),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "application/json",
          },
        ),
      );

      final data = response.data;
      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data ?? {});

      final statusCode = response.statusCode ?? 500;

      if (kDebugMode) {
        print("POST $endpoint Response ($statusCode): $json");
      }

      if (statusCode >= 200 && statusCode < 300) {
        return PlaceOrderResponse.fromJson(json);
      } else if (statusCode == 400) {
        final msg = json['message']?.toString() ?? "Validation error. Please check your order request.";
        throw Exception(msg);
      } else if (statusCode == 401) {
        throw Exception("Session expired or missing authentication token. Please log in again.");
      } else if (statusCode == 403) {
        final msg = json['message']?.toString() ?? "Missing ORDER_CREATE permission.";
        throw Exception(msg);
      } else if (statusCode == 409) {
        final msg = json['message']?.toString() ?? "Conflict or order setup error.";
        throw Exception(msg);
      } else {
        final msg = json['message']?.toString() ?? "Server error ($statusCode). Please try again.";
        throw Exception(msg);
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        print("DioException on placeOrder: ${e.message}, response: ${e.response?.data}");
      }
      if (e.response != null && e.response?.data != null) {
        try {
          final resData = e.response!.data;
          final Map<String, dynamic> json = resData is String
              ? Map<String, dynamic>.from(jsonDecode(resData))
              : Map<String, dynamic>.from(resData);
          if (json.containsKey('message') && json['message']?.toString().isNotEmpty == true) {
            throw Exception(json['message'].toString());
          }
        } catch (inner) {
          if (inner is Exception) rethrow;
        }
      }
      throw Exception("Network error connecting to server. Please try again.");
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception(e.toString());
    }
  }
}
