import '../../data/models/primary_order_models.dart';

abstract class PrimaryOrderRepository {
  Future<List<PrimaryOrderSupplierModel>> getSuppliers(String distributorUuid);

  Future<PrimaryOrderProductData> getProducts(
    String distributorUuid,
    String supplierUuid, {
    String? q,
    int page = 0,
    int size = 20,
  });

  Future<PrimaryOrderDetailModel> createPrimaryOrder(
    PrimaryOrderCreateRequest request,
  );

  Future<PrimaryOrderListData> getPrimaryOrders({
    int page = 0,
    int size = 20,
  });

  Future<PrimaryOrderDetailModel> getPrimaryOrderDetail(String orderUuid);
}
