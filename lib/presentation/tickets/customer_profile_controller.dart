import 'package:get/get.dart';
import '../../data/datasource/remote/customer_api_service.dart';
import '../../data/models/customer_detail_response.dart';
import '../../domain/entities/outlet.dart';

class CustomerProfileController extends GetxController {
  final CustomerApiService _customerApiService = CustomerApiService();

  final outlet = Rxn<Outlet>();
  final customerDetail = Rxn<CustomerDetailData>();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      if (args is Outlet) {
        outlet.value = args;
        final id = args.id;
        if (id != null && id.isNotEmpty) {
          fetchCustomerDetail(id);
        }
      } else if (args is Map) {
        if (args['outlet'] is Outlet) {
          outlet.value = args['outlet'] as Outlet;
        }
        final uuid = args['customerUuid']?.toString() ?? args['id']?.toString() ?? outlet.value?.id;
        if (uuid != null && uuid.isNotEmpty) {
          fetchCustomerDetail(uuid);
        }
      } else if (args is String && args.isNotEmpty) {
        fetchCustomerDetail(args);
      }
    }
  }

  Future<void> fetchCustomerDetail(String customerUuid) async {
    if (customerUuid.isEmpty) return;

    isLoading.value = true;
    errorMessage.value = null;

    try {
      final res = await _customerApiService.getCustomerDetail(customerUuid);
      if (res.success && res.data != null) {
        customerDetail.value = res.data;
      } else {
        errorMessage.value = res.message ?? 'Failed to load customer details';
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void retry() {
    final uuid = customerDetail.value?.uuid ?? outlet.value?.id;
    if (uuid != null && uuid.isNotEmpty) {
      fetchCustomerDetail(uuid);
    }
  }
}
