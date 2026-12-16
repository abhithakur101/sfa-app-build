import '../../domain/repositories/primary_order_repository.dart';
import '../datasource/remote/primary_order_api_service.dart';
import '../models/primary_order_models.dart';

class PrimaryOrderRepositoryImpl implements PrimaryOrderRepository {
  final PrimaryOrderApiService _apiService;

  PrimaryOrderRepositoryImpl(this._apiService);

  @override
  Future<List<PrimaryOrderSupplierModel>> getSuppliers(String distributorUuid) async {
    return await _apiService.getSuppliers(distributorUuid);
  }

  @override
  Future<PrimaryOrderProductData> getProducts(
    String distributorUuid,
    String supplierUuid, {
    String? q,
    int page = 0,
    int size = 20,
  }) async {
    final response = await _apiService.getProducts(
      distributorUuid,
      supplierUuid,
      q: q,
      page: page,
      size: size,
    );
    return response.data;
  }

  @override
  Future<PrimaryOrderDetailModel> createPrimaryOrder(
    PrimaryOrderCreateRequest request,
  ) async {
    final response = await _apiService.createPrimaryOrder(request);
    return response.data;
  }

  @override
  Future<PrimaryOrderListData> getPrimaryOrders({
    int page = 0,
    int size = 20,
  }) async {
    final response = await _apiService.getPrimaryOrders(page: page, size: size);
    return response.data;
  }

  @override
  Future<PrimaryOrderDetailModel> getPrimaryOrderDetail(String orderUuid) async {
    final response = await _apiService.getPrimaryOrderDetail(orderUuid);
    return response.data;
  }
}
