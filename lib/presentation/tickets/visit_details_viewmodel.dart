import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../data/datasource/remote/visit_api_service.dart';
import '../../data/models/visit_details_models.dart';

class VisitDetailsViewModel extends GetxController {
  final VisitApiService _visitApiService = VisitApiService();

  final isLoading = false.obs;
  final visitDetailsData = Rxn<VisitDetailsData>();
  final errorMessage = RxnString();

  final visitId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      if (args is String) {
        visitId.value = args;
      } else if (args is Map && args.containsKey('visitId')) {
        visitId.value = args['visitId'].toString();
      }
    }

    if (visitId.value.isNotEmpty) {
      fetchVisitDetails(visitId.value);
    }
  }

  Future<void> fetchVisitDetails(String id) async {
    if (id.isEmpty) return;
    visitId.value = id;
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final response = await _visitApiService.getVisitDetails(id);
      if (response.success && response.data != null) {
        visitDetailsData.value = response.data;
      } else {
        errorMessage.value = response.message ?? 'Failed to load visit details';
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching visit details: $e");
      }
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
