import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/primary_order_models.dart';
import '../../domain/repositories/primary_order_repository.dart';
import '../../routes/route_names.dart';

class PrimaryOrderController extends GetxController {
  PrimaryOrderRepository get _repository => Get.find<PrimaryOrderRepository>();

  final distributorUuid = ''.obs;
  final distributorName = ''.obs;

  // Supplier State
  final suppliers = <PrimaryOrderSupplierModel>[].obs;
  final selectedSupplier = Rxn<PrimaryOrderSupplierModel>();
  final isLoadingSuppliers = false.obs;
  final supplierError = ''.obs;
  final supplierSearchQuery = ''.obs;

  List<PrimaryOrderSupplierModel> get filteredSuppliers {
    if (supplierSearchQuery.value.trim().isEmpty) return suppliers;
    final q = supplierSearchQuery.value.trim().toLowerCase();
    return suppliers.where((s) {
      final name = s.name.toLowerCase();
      final code = s.supplierCode.toLowerCase();
      final address = s.fullAddress.toLowerCase();
      return name.contains(q) || code.contains(q) || address.contains(q);
    }).toList();
  }

  void setSupplierSearchQuery(String query) {
    supplierSearchQuery.value = query;
  }

  // Product State
  final products = <PrimaryOrderProductModel>[].obs;
  final isLoadingProducts = false.obs;
  final isLoadingMoreProducts = false.obs;
  final productSearchQuery = ''.obs;
  final productError = ''.obs;

  int productPage = 0;
  final int productSize = 20;
  bool hasMoreProducts = true;

  // Cart State (productUuid -> quantity)
  final cartQuantities = <String, int>{}.obs;
  final cartProducts = <String, PrimaryOrderProductModel>{}.obs;

  // Order Submission State
  final isSubmitting = false.obs;
  String? currentClientReference;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      distributorUuid.value = args['distributorUuid']?.toString() ?? args['uuid']?.toString() ?? args['id']?.toString() ?? '';
      distributorName.value = args['distributorName']?.toString() ?? args['name']?.toString() ?? 'Distributor';
    } else if (args is String) {
      distributorUuid.value = args;
    } else if (args != null) {
      try {
        final dynamic obj = args;
        if (obj.id != null && obj.id.toString().isNotEmpty) {
          distributorUuid.value = obj.id.toString();
        }
        if (obj.firmName != null && obj.firmName.toString().isNotEmpty) {
          distributorName.value = obj.firmName.toString();
        }
      } catch (_) {}
    }

    if (distributorUuid.value.isNotEmpty) {
      fetchSuppliers();
    } else {
      supplierError.value = 'Distributor context is missing.';
      isLoadingSuppliers.value = false;
    }
  }

  String _generateUuidV4() {
    final random = Random();
    String hexString(int length) {
      final buffer = StringBuffer();
      for (int i = 0; i < length; i++) {
        buffer.write(random.nextInt(16).toRadixString(16));
      }
      return buffer.toString();
    }
    return '${hexString(8)}-${hexString(4)}-4${hexString(3)}-a${hexString(3)}-${hexString(12)}';
  }

  Future<void> fetchSuppliers() async {
    if (distributorUuid.value.isEmpty) {
      supplierError.value = 'Distributor UUID is missing. Cannot fetch suppliers.';
      isLoadingSuppliers.value = false;
      return;
    }

    isLoadingSuppliers.value = true;
    supplierError.value = '';
    suppliers.clear();
    selectedSupplier.value = null;
    products.clear();
    cartQuantities.clear();
    cartProducts.clear();

    try {
      final list = await _repository.getSuppliers(distributorUuid.value);
      suppliers.assignAll(list);
      if (suppliers.isNotEmpty) {
        selectedSupplier.value = suppliers.first;
        fetchProducts(refresh: true);
      }
    } catch (e) {
      String msg = e.toString();
      if (msg.startsWith("Exception: ")) msg = msg.substring(11);
      supplierError.value = msg;
    } finally {
      isLoadingSuppliers.value = false;
    }
  }

  void onSupplierChanged(PrimaryOrderSupplierModel? supplier) {
    if (supplier == null || selectedSupplier.value?.supplierUuid == supplier.supplierUuid) return;
    selectedSupplier.value = supplier;
    cartQuantities.clear();
    cartProducts.clear();
    fetchProducts(refresh: true);
  }

  Future<void> fetchProducts({bool refresh = false}) async {
    if (distributorUuid.value.isEmpty || selectedSupplier.value == null) return;

    if (refresh) {
      productPage = 0;
      hasMoreProducts = true;
      isLoadingProducts.value = true;
      productError.value = '';
    } else {
      if (!hasMoreProducts || isLoadingMoreProducts.value || isLoadingProducts.value) return;
      isLoadingMoreProducts.value = true;
    }

    try {
      final productData = await _repository.getProducts(
        distributorUuid.value,
        selectedSupplier.value!.supplierUuid,
        q: productSearchQuery.value.isEmpty ? null : productSearchQuery.value,
        page: productPage,
        size: productSize,
      );

      // Only display orderable products
      final orderableList = productData.content.where((p) => p.orderable).toList();

      if (refresh) {
        products.assignAll(orderableList);
      } else {
        // Merge without duplicates
        for (final p in orderableList) {
          if (!products.any((existing) => existing.productUuid == p.productUuid)) {
            products.add(p);
          }
        }
      }

      hasMoreProducts = (productPage + 1 < productData.totalPages) &&
          (productData.content.length >= productSize);
      if (hasMoreProducts) productPage++;
    } catch (e) {
      String msg = e.toString();
      if (msg.startsWith("Exception: ")) msg = msg.substring(11);
      productError.value = msg;
    } finally {
      isLoadingProducts.value = false;
      isLoadingMoreProducts.value = false;
    }
  }

  void setSearchQuery(String query) {
    productSearchQuery.value = query.trim();
    fetchProducts(refresh: true);
  }

  void setProductQuantity(PrimaryOrderProductModel product, int qty) {
    if (!product.orderable) return;

    if (qty <= 0) {
      cartQuantities.remove(product.productUuid);
      cartProducts.remove(product.productUuid);
    } else {
      if (qty > 200) qty = 200;
      cartQuantities[product.productUuid] = qty;
      cartProducts[product.productUuid] = product;
    }
  }

  void incrementQuantity(PrimaryOrderProductModel product) {
    final current = cartQuantities[product.productUuid] ?? 0;
    setProductQuantity(product, current + 1);
  }

  void decrementQuantity(PrimaryOrderProductModel product) {
    final current = cartQuantities[product.productUuid] ?? 0;
    setProductQuantity(product, current - 1);
  }

  int get totalItemCount => cartQuantities.length;

  int get totalQuantity => cartQuantities.values.fold(0, (sum, q) => sum + q);

  double get totalEstimatedAmount {
    double total = 0.0;
    cartQuantities.forEach((uuid, qty) {
      final prod = cartProducts[uuid];
      if (prod != null && prod.purchaseRate != null) {
        total += (prod.purchaseRate! * qty);
      }
    });
    return total;
  }

  bool validateCart() {
    if (selectedSupplier.value == null) {
      Get.snackbar('Error', 'Please select a supplier.');
      return false;
    }
    if (cartQuantities.isEmpty) {
      Get.snackbar('Error', 'Please select at least 1 product.');
      return false;
    }
    if (cartQuantities.length > 200) {
      Get.snackbar('Error', 'Maximum 200 products allowed per order.');
      return false;
    }
    return true;
  }

  Future<void> submitPrimaryOrder({String? remarks}) async {
    if (isSubmitting.value) return;

    if (!validateCart()) return;

    isSubmitting.value = true;

    // Generate clientReference if not already generated for this attempt
    currentClientReference ??= _generateUuidV4();

    final itemRequests = cartQuantities.entries.map((entry) {
      return PrimaryOrderItemRequest(
        productUuid: entry.key,
        quantity: entry.value,
      );
    }).toList();

    final request = PrimaryOrderCreateRequest(
      clientReference: currentClientReference!,
      distributorUuid: distributorUuid.value,
      supplierUuid: selectedSupplier.value!.supplierUuid,
      remarks: remarks,
      items: itemRequests,
    );

    if (kDebugMode) {
      final prettyJson = const JsonEncoder.withIndent('  ').convert(request.toJson());
      debugPrint('\n==================================================');
      debugPrint('======== PRIMARY ORDER CREATE REQUEST JSON ========');
      debugPrint(prettyJson);
      debugPrint('==================================================\n');
    }

    try {
      final detail = await _repository.createPrimaryOrder(request);
      isSubmitting.value = false;

      // Reset clientReference on successful creation
      currentClientReference = null;

      Get.back(); // close review dialog if open

      Get.snackbar(
        'Order Placed Successfully',
        'Primary Order ${detail.orderNumber} placed successfully ✓',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade50,
        colorText: Colors.green.shade900,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 4),
      );

      // Navigate to Primary Order Details
      Get.offNamed(
        RoutesName.primary_order_detail_view,
        arguments: detail.orderUuid,
      );
    } catch (e) {
      isSubmitting.value = false;
      String msg = e.toString();
      if (msg.startsWith("Exception: ")) msg = msg.substring(11);

      Get.snackbar(
        'Primary Order Error',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 5),
      );
    }
  }
}
