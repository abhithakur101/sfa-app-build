import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/outlet.dart';
import '../../data/datasource/remote/visit_api_service.dart';
import '../../data/datasource/remote/visit_plans_api_service.dart';
import '../../data/datasource/remote/product_api_service.dart';
import '../../data/models/order_suppliers_models.dart';
import '../../data/models/product_catalog_response.dart';
import '../../data/models/place_order_models.dart';
import '../../data/models/visit_plan_customers_response.dart';
import '../../core/widgets/app_shimmer.dart';

// --- Data Models for Order Flow ---
class UnitOfMeasure {
  final String name;
  final int multiplier;

  UnitOfMeasure({required this.name, required this.multiplier});
}

class SchemeOffer {
  final String type; // 'f' for free item, 'd' for discount %
  final int reqQty;
  final int freeOrDiscountVal;

  SchemeOffer({
    required this.type,
    required this.reqQty,
    required this.freeOrDiscountVal,
  });

  String get description {
    if (type == 'f') {
      return 'Buy $reqQty get $freeOrDiscountVal free';
    } else {
      return '$freeOrDiscountVal% off on $reqQty+';
    }
  }
}

class TakeOrderProduct {
  final String id; // Product UUID from API
  final String code; // SKU / Product Code
  final String name;
  final String brand;
  final String category;
  final String baseUom;
  final int mrp;
  final int ptr;
  final int sellingPrice;
  final SchemeOffer? scheme;
  /// Null when the API provides no stock figure.
  final int? stock;
  final bool priceAvailable;
  final List<UnitOfMeasure> uoms;
  final String? oemPartNumber;
  final String? size;

  TakeOrderProduct({
    required this.id,
    required this.code,
    required this.name,
    required this.brand,
    required this.category,
    required this.baseUom,
    required this.mrp,
    required this.ptr,
    required this.sellingPrice,
    this.scheme,
    this.stock,
    this.priceAvailable = true,
    required this.uoms,
    this.oemPartNumber,
    this.size,
  });

  factory TakeOrderProduct.fromApiModel(ProductItemModel m) {
    final baseUomStr = (m.size != null && m.size!.trim().isNotEmpty) ? m.size!.trim() : 'Pcs';
    final sellingPriceVal = m.rate.round();
    final mrpVal = m.mrp > 0 ? m.mrp.round() : (sellingPriceVal > 0 ? (sellingPriceVal * 1.2).round() : 100);
    final ptrVal = sellingPriceVal;

    return TakeOrderProduct(
      id: m.productUuid,
      code: m.code,
      name: m.name,
      brand: m.brandName.isNotEmpty ? m.brandName : 'General',
      category: m.categoryName.isNotEmpty ? m.categoryName : 'General',
      baseUom: baseUomStr,
      mrp: mrpVal,
      ptr: ptrVal,
      sellingPrice: sellingPriceVal,
      scheme: null,
      stock: null,
      priceAvailable: m.sfaCatalogReady,
      uoms: [
        UnitOfMeasure(name: baseUomStr, multiplier: 1),
        UnitOfMeasure(name: 'Box', multiplier: 10),
        UnitOfMeasure(name: 'Case', multiplier: 50),
      ],
      oemPartNumber: m.oemPartNumber,
      size: m.size,
    );
  }
}

class OrderCalculationResult {
  final double gross;
  final double discount;
  final double taxable;
  final double gst;
  final double net;
  final int totalBaseUnits;
  final int itemTypesCount;
  final List<String> freeRewards;
  final List<String> discountSavings;

  OrderCalculationResult({
    required this.gross,
    required this.discount,
    required this.taxable,
    required this.gst,
    required this.net,
    required this.totalBaseUnits,
    required this.itemTypesCount,
    required this.freeRewards,
    required this.discountSavings,
  });
}

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  // Step state: 0 = Supplier/Address, 1 = Catalog, 2 = Preview, 3 = Confirmation
  int _currentStep = 0;

  int _selectedSupplierIndex = 0;
  String _selectedCategoryFilter = 'All';
  String _searchQuery = '';
  String _supplierSearchQuery = '';

  // Customer API & Selection state
  final VisitPlansApiService _visitPlansApiService = VisitPlansApiService();
  List<VisitPlanCustomer> _customerList = [];
  VisitPlanCustomer? _selectedCustomer;

  // Supplier API state & Pagination
  final VisitApiService _visitApiService = VisitApiService();
  List<DistributorItem> _apiSuppliers = [];
  bool _isLoadingSuppliers = true;
  int _supplierCurrentPage = 0;
  int _supplierTotalPages = 1;
  static const int _supplierPageSize = 10;
  String? activeDistributorUuid;
  String? activeBranchUuid;
  String? get currentDistributorUuid => activeDistributorUuid;
  String? get currentBranchUuid => activeBranchUuid;
  String? _supplierErrorMessage;
  String? _activeCustomerUuid;

  // Active-visit context (only set when this screen is opened from an
  // IN_PROGRESS visit). visitUuid is sent only if the order is for that same
  // customer; it lives in this screen's state only, so it cannot outlive the
  // visit flow.
  String? _visitUuid;
  String? _visitCustomerUuid;

  // Product Catalog API state
  final ProductApiService _productApiService = ProductApiService();
  List<TakeOrderProduct> _apiProducts = [];
  bool _isLoadingProducts = false;
  String? _productErrorMessage;

  // Order Submission & Idempotency State
  bool _isSubmittingOrder = false;
  String? _orderSubmitError;
  String? _persistedSfaReference;
  String? _persistedClientCreatedAt;

  String? _extractCustomerUuid(dynamic args) {
    if (args == null) return null;
    if (args is Outlet) {
      if (args.id != null && args.id!.isNotEmpty) return args.id;
      if (args.mobileNumber.isNotEmpty) return args.mobileNumber;
    }
    if (args is String) return args;
    if (args is Map) {
      if (args['customerUuid'] != null && args['customerUuid'].toString().isNotEmpty) {
        return args['customerUuid'].toString();
      }
      if (args['customerId'] != null && args['customerId'].toString().isNotEmpty) {
        return args['customerId'].toString();
      }
      if (args['id'] != null && args['id'].toString().isNotEmpty) {
        return args['id'].toString();
      }
      if (args['uuid'] != null && args['uuid'].toString().isNotEmpty) {
        return args['uuid'].toString();
      }
      if (args['outlet'] is Outlet) {
        final out = args['outlet'] as Outlet;
        if (out.id != null && out.id!.isNotEmpty) return out.id;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _activeCustomerUuid = _extractCustomerUuid(Get.arguments);
    final args = Get.arguments;
    if (args is Map) {
      final v = args['visitUuid']?.toString().trim() ?? '';
      final c = args['visitCustomerUuid']?.toString().trim() ?? '';
      if (v.isNotEmpty && c.isNotEmpty) {
        _visitUuid = v;
        _visitCustomerUuid = c;
      }
    }
    _loadCustomerListAndSuppliers();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    setState(() {
      _isLoadingProducts = true;
      _productErrorMessage = null;
    });
    try {
      final res = await _productApiService.getProducts(
        page: 0,
        size: 100,
      );
      if (res.data != null && res.data!.content.isNotEmpty) {
        setState(() {
          _apiProducts = res.data!.content
              .map((m) => TakeOrderProduct.fromApiModel(m))
              .toList();
        });
      } else {
        setState(() {
          _apiProducts = [];
          _productErrorMessage = 'No products available in the catalog.';
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching product catalog: $e");
      }
      setState(() {
        _productErrorMessage = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isLoadingProducts = false);
    }
  }

  Future<void> _loadCustomerListAndSuppliers() async {
    try {
      final res = await _visitPlansApiService.getCustomers(
        planType: 'LOCAL',
        page: 0,
        size: 50,
      );

      if (res.data != null && res.data!.content.isNotEmpty) {
        _customerList = res.data!.content;

        if (_activeCustomerUuid != null && _activeCustomerUuid!.isNotEmpty) {
          final matched = _customerList.firstWhereOrNull(
            (c) => c.uuid == _activeCustomerUuid || c.customerCode == _activeCustomerUuid,
          );
          if (matched != null) {
            _selectedCustomer = matched;
            _activeCustomerUuid = matched.uuid;
          } else {
            final dynamic rawArgs = Get.arguments;
            final Outlet? out = rawArgs is Outlet
                ? rawArgs
                : (rawArgs is Map && rawArgs['outlet'] is Outlet
                    ? rawArgs['outlet'] as Outlet
                    : null);
            _selectedCustomer = VisitPlanCustomer(
              uuid: _activeCustomerUuid!,
              shopName: out?.firmName ?? 'Selected Customer',
              customerCode: out?.mobileNumber ?? '',
            );
          }
        } else {
          _selectedCustomer = _customerList.first;
          _activeCustomerUuid = _selectedCustomer!.uuid;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error loading customer list: $e");
      }
    }

    if (_activeCustomerUuid != null && _activeCustomerUuid!.isNotEmpty) {
      _fetchSuppliers(_activeCustomerUuid!);
    } else {
      setState(() {
        _isLoadingSuppliers = false;
        _supplierErrorMessage = 'Please select a customer to view suppliers.';
      });
    }
  }

  void _onSupplierSelected(int index) {
    if (index < 0 || index >= _apiSuppliers.length) return;
    final supplier = _apiSuppliers[index];
    if (supplier.isDisabled) {
      Get.snackbar(
        'Supplier Unavailable',
        'Cannot select ${supplier.name}. ${supplier.disabledReason}.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber.shade100,
        colorText: Colors.amber.shade900,
      );
      return;
    }

    setState(() {
      _selectedSupplierIndex = index;
      activeDistributorUuid = supplier.distributorUuid;
      activeBranchUuid = supplier.defaultBranch?.branchUuid;
    });

    if (kDebugMode) {
      print("================ SECONDARY ORDER DEBUG ================");
      print("Selected Retailer Customer UUID: $_activeCustomerUuid");
      print("Selected Distributor UUID: ${supplier.distributorUuid}");
      print("Selected Distributor Name: ${supplier.name}");
      print("Selected Distributor Code: ${supplier.distributorCode ?? 'N/A'}");
      print("Default Branch UUID: ${supplier.defaultBranch?.branchUuid ?? 'NULL'}");
      print("Default Branch Name: ${supplier.defaultBranch?.name ?? 'NULL'}");
      print("Status: ${supplier.status ?? 'ACTIVE'}");
      print("Region Match: ${supplier.regionMatch}");
      print("Selected Supplier Shipping Address: ${supplier.displayAddress}");
      print("=======================================================");
    }

    _fetchProducts();
  }

  Future<void> _fetchSuppliers(String customerUuid, {int page = 0, String? query}) async {
    if (customerUuid.isEmpty) {
      setState(() {
        _supplierErrorMessage = 'Customer UUID is missing.';
        _isLoadingSuppliers = false;
      });
      return;
    }

    setState(() {
      _isLoadingSuppliers = true;
      _supplierErrorMessage = null;
    });
    try {
      final res = await _visitApiService.getOrderSuppliers(
        customerUuid: customerUuid,
        q: query,
        page: page,
        size: _supplierPageSize,
      );
      if (res.success && res.data != null) {
        final allItems = res.data!.content;

        // Sort distributors with regionMatch = true first
        allItems.sort((a, b) {
          if (a.regionMatch && !b.regionMatch) return -1;
          if (!a.regionMatch && b.regionMatch) return 1;
          return 0;
        });

        setState(() {
          _apiSuppliers = allItems;
          _supplierCurrentPage = res.data!.page;
          _supplierTotalPages = res.data!.totalPages > 0 ? res.data!.totalPages : 1;

          if (_apiSuppliers.isNotEmpty) {
            final firstValidIndex = _apiSuppliers.indexWhere((s) => !s.isDisabled);
            if (firstValidIndex != -1) {
              _selectedSupplierIndex = firstValidIndex;
              activeDistributorUuid = _apiSuppliers[firstValidIndex].distributorUuid;
              activeBranchUuid = _apiSuppliers[firstValidIndex].defaultBranch?.branchUuid;
              _onSupplierSelected(firstValidIndex);
            } else {
              _selectedSupplierIndex = 0;
              activeDistributorUuid = _apiSuppliers[0].distributorUuid;
              activeBranchUuid = _apiSuppliers[0].defaultBranch?.branchUuid;
              _onSupplierSelected(0);
            }
          } else {
            activeDistributorUuid = null;
            activeBranchUuid = null;
          }
        });
      } else {
        setState(() {
          _supplierErrorMessage = res.message ?? 'Failed to load suppliers.';
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching suppliers: $e");
      }
      setState(() {
        _supplierErrorMessage = 'Network error loading suppliers.';
      });
    } finally {
      if (mounted) setState(() => _isLoadingSuppliers = false);
    }
  }

  // Quantities stored in base UOM units for each product UUID string
  final Map<String, int> _quantities = {};

  // Selected UOM index for each product UUID string
  final Map<String, int> _selectedUomIndices = {};

  // Order result state for confirmation overlay
  Map<String, dynamic>? _placedOrderResult;

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);

  final List<TakeOrderProduct> _products = [
    TakeOrderProduct(
      id: '0',
      code: 'ENG-01',
      name: 'Engine Oil 1L',
      brand: 'Castrol',
      category: 'Lubricants',
      baseUom: 'Ltr',
      mrp: 420,
      ptr: 350,
      sellingPrice: 320,
      scheme: SchemeOffer(type: 'f', reqQty: 10, freeOrDiscountVal: 1),
      stock: 40,
      uoms: [
        UnitOfMeasure(name: 'Ltr', multiplier: 1),
        UnitOfMeasure(name: 'Box', multiplier: 12),
      ],
    ),
    TakeOrderProduct(
      id: '1',
      code: 'ENG-04',
      name: 'Engine Oil 4L',
      brand: 'Castrol',
      category: 'Lubricants',
      baseUom: 'Can',
      mrp: 1650,
      ptr: 1380,
      sellingPrice: 1260,
      scheme: SchemeOffer(type: 'd', reqQty: 5, freeOrDiscountVal: 5),
      stock: 12,
      uoms: [
        UnitOfMeasure(name: 'Can', multiplier: 1),
        UnitOfMeasure(name: 'Box', multiplier: 4),
        UnitOfMeasure(name: 'Case', multiplier: 12),
      ],
    ),
  ];

  int _getUomMultiplier(TakeOrderProduct product) {
    final uomIndex = _selectedUomIndices[product.id] ?? 0;
    if (uomIndex < product.uoms.length) {
      return product.uoms[uomIndex].multiplier;
    }
    return 1;
  }

  UnitOfMeasure _getSelectedUom(TakeOrderProduct product) {
    final uomIndex = _selectedUomIndices[product.id] ?? 0;
    if (uomIndex < product.uoms.length) {
      return product.uoms[uomIndex];
    }
    return product.uoms.first;
  }

  void _adjustQuantity(TakeOrderProduct product, int stepDelta) {
    if (stepDelta > 0 && !product.priceAvailable) {
      Get.snackbar(
        'Not available',
        'Price not available for this product',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final multiplier = _getUomMultiplier(product);
    final currentBase = _quantities[product.id] ?? 0;
    final newBase = currentBase + (stepDelta * multiplier);

    if (newBase >= 0) {
      setState(() {
        if (newBase == 0) {
          _quantities.remove(product.id);
        } else {
          _quantities[product.id] = newBase;
        }
      });
    }
  }

  OrderCalculationResult _calculateTotals() {
    double gross = 0.0;
    double discount = 0.0;
    int totalBaseUnits = 0;
    int itemTypesCount = 0;
    List<String> freeRewards = [];
    List<String> discountSavings = [];

    final activeProducts = _apiProducts.isNotEmpty ? _apiProducts : _products;

    _quantities.forEach((productUuid, baseQty) {
      if (baseQty <= 0) return;
      final product = activeProducts.firstWhereOrNull((p) => p.id == productUuid);
      if (product == null) return;

      itemTypesCount++;
      totalBaseUnits += baseQty;

      final itemGross = baseQty * product.sellingPrice.toDouble();
      gross += itemGross;

      if (product.scheme != null) {
        final scheme = product.scheme!;
        if (scheme.type == 'f' && baseQty >= scheme.reqQty) {
          final freeUnits = (baseQty ~/ scheme.reqQty) * scheme.freeOrDiscountVal;
          if (freeUnits > 0) {
            final freeVal = freeUnits * product.sellingPrice.toDouble();
            discount += freeVal;
            freeRewards.add('$freeUnits free ${product.name} (worth ${_formatCurrency(freeVal.round())})');
          }
        } else if (scheme.type == 'd' && baseQty >= scheme.reqQty) {
          final saved = (itemGross * scheme.freeOrDiscountVal) / 100.0;
          discount += saved;
          discountSavings.add('${scheme.freeOrDiscountVal}% off on ${product.name} (saved ${_formatCurrency(saved.round())})');
        }
      }
    });

    final taxable = max(0.0, gross - discount);
    final gst = taxable * 0.18;
    final net = taxable + gst;

    return OrderCalculationResult(
      gross: gross,
      discount: discount,
      taxable: taxable,
      gst: gst,
      net: net,
      totalBaseUnits: totalBaseUnits,
      itemTypesCount: itemTypesCount,
      freeRewards: freeRewards,
      discountSavings: discountSavings,
    );
  }

  String _formatCurrency(int amount) {
    return '₹${NumberFormat('#,##,###', 'en_IN').format(amount)}';
  }

  String _formatDoubleCurrency(double amount) {
    return '₹${NumberFormat('#,##,###', 'en_IN').format(amount.round())}';
  }

  void _showUomBottomSheet(TakeOrderProduct product) {
    final currentUomIndex = _selectedUomIndices[product.id] ?? 0;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(18),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select unit of measure',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryDarkBlue,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              product.stock == null
                  ? product.name
                  : '${product.name} · ${product.stock} ${product.baseUom} in stock',
              style: const TextStyle(fontSize: 12, color: secondaryTextColor),
            ),
            const SizedBox(height: 14),
            ...List.generate(product.uoms.length, (index) {
              final uom = product.uoms[index];
              final isSelected = currentUomIndex == index;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isSelected ? primaryLightBlue : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? primaryBlue : cardBorderColor,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedUomIndices[product.id] = index;
                    });
                    Get.back();
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F5FA),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            index == 0
                                ? Icons.aspect_ratio_rounded
                                : (index == 1 ? Icons.inventory_2_outlined : Icons.inventory_rounded),
                            color: primaryDarkBlue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                uom.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDarkBlue,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                uom.multiplier > 1
                                    ? '1 ${uom.name} = ${uom.multiplier} ${product.baseUom} · ${_formatCurrency(product.sellingPrice * uom.multiplier)} each'
                                    : 'Single unit · ${product.baseUom}',
                                style: const TextStyle(fontSize: 11.5, color: secondaryTextColor),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(Icons.check_circle_rounded, color: primaryBlue, size: 20),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryDarkBlue,
                  side: const BorderSide(color: cardBorderColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Submit Order invoking Place Order API (POST /api/v1/sfa/orders)
  Future<void> _submitOrder() async {
    final calc = _calculateTotals();
    if (calc.totalBaseUnits <= 0) {
      Get.snackbar(
        'Empty Cart',
        'Please select at least 1 item to submit an order.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (_activeCustomerUuid == null || _activeCustomerUuid!.isEmpty) {
      Get.snackbar(
        'Customer Required',
        'Customer context is missing. Please select a customer.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (activeDistributorUuid == null || activeDistributorUuid!.isEmpty) {
      Get.snackbar(
        'Distributor Required',
        'Distributor UUID is missing. Please select an active supplier.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (activeBranchUuid == null || activeBranchUuid!.isEmpty) {
      Get.snackbar(
        'Branch Required',
        'Default branch UUID is missing for the selected supplier.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() {
      _isSubmittingOrder = true;
      _orderSubmitError = null;
    });

    final now = DateTime.now();

    // Generate sfaReference & clientCreatedAt ONCE and reuse during retries for idempotency
    _persistedSfaReference ??= 'SFA-${DateFormat('yyyyMMdd').format(now)}-${(1000 + Random().nextInt(9000))}';
    _persistedClientCreatedAt ??= now.toUtc().toIso8601String();

    final List<OrderItemRequest> orderItems = [];

    _quantities.forEach((productUuid, baseQty) {
      if (baseQty > 0) {
        orderItems.add(OrderItemRequest(
          productUuid: productUuid,
          quantity: baseQty,
        ));
      }
    });

    final request = PlaceOrderRequest(
      sfaReference: _persistedSfaReference!,
      clientCreatedAt: _persistedClientCreatedAt!,
      customerUuid: _activeCustomerUuid!,
      distributorUuid: activeDistributorUuid!,
      branchUuid: activeBranchUuid!,
      items: orderItems,
      // Only inside an active visit AND for that visit's own customer.
      visitUuid: (_visitUuid != null &&
              _visitCustomerUuid != null &&
              _visitCustomerUuid == _activeCustomerUuid)
          ? _visitUuid
          : null,
    );

    try {
      final response = await _productApiService.placeOrder(request);

      String supplierName = 'Selected Supplier';
      String shippingAdr = 'Address Not Available';
      if (_apiSuppliers.isNotEmpty && _selectedSupplierIndex < _apiSuppliers.length) {
        supplierName = _apiSuppliers[_selectedSupplierIndex].name;
        shippingAdr = _apiSuppliers[_selectedSupplierIndex].displayAddress;
      }

      final data = response.data;
      final orderNo = data?.orderNumber ?? data?.orderUuid ?? _persistedSfaReference!;
      final netVal = data?.totalAmount ?? calc.net;
      final isReplayed = data?.replayed ?? false;

      setState(() {
        _placedOrderResult = {
          'orderUuid': data?.orderUuid ?? '',
          'orderNumber': orderNo,
          'sfaReference': _persistedSfaReference,
          'status': data?.status ?? 'PENDING',
          'net': netVal,
          'discount': calc.discount,
          'supplier': supplierName,
          'distributorUuid': activeDistributorUuid,
          'branchUuid': activeBranchUuid,
          'address': shippingAdr,
          'freeRewards': calc.freeRewards,
          'discountSavings': calc.discountSavings,
          'replayed': isReplayed,
        };
        _currentStep = 3; // Step 3: Confirmation
      });

      // Clear cart only after confirmed successful order creation
      _quantities.clear();
      _selectedUomIndices.clear();
      _persistedSfaReference = null;
      _persistedClientCreatedAt = null;

      if (isReplayed) {
        Get.snackbar(
          'Order Processed Previously',
          'This order reference was already processed ($orderNo).',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.amber.shade800,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print("Order submission error: $e");
      }
      setState(() {
        _orderSubmitError = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isSubmittingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Outlet? outlet = Get.arguments as Outlet?;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F3F9),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
            _buildHeaderBar(),

            // Step Content Body
            Expanded(
              child: _buildStepBody(outlet),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBar() {
    String stepTitle = 'Take Secondary Order';
    if (_currentStep == 2) stepTitle = 'Secondary Order Preview';
    if (_currentStep == 3) stepTitle = 'Secondary Order Confirmation';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryDarkBlue, primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 28),
            onPressed: () {
              if (_currentStep == 1) {
                setState(() => _currentStep = 0);
              } else if (_currentStep == 2) {
                setState(() => _currentStep = 1);
              } else if (_currentStep == 3) {
                setState(() {
                  _placedOrderResult = null;
                  _quantities.clear();
                  _currentStep = 0;
                });
              } else {
                Get.back();
              }
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              stepTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepBody(Outlet? outlet) {
    if (_currentStep == 3 && _placedOrderResult != null) {
      return _buildConfirmationOverlay();
    }

    if (_currentStep == 0) {
      return _buildSupplierAndAddressStep(outlet);
    } else if (_currentStep == 1) {
      return _buildProductCatalogStep();
    } else {
      return _buildOrderPreviewStep();
    }
  }

  // --- STEP 0: SUPPLIER & SHIPPING ADDRESS SELECTION ---
  Widget _buildSupplierAndAddressStep(Outlet? outlet) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Distributor',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: primaryDarkBlue,
            ),
          ),
          const SizedBox(height: 10),

          // Search Field for Supplier List
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorderColor),
            ),
            child: TextField(
              onChanged: (val) {
                _supplierSearchQuery = val;
                if (_activeCustomerUuid != null && _activeCustomerUuid!.isNotEmpty) {
                  _fetchSuppliers(_activeCustomerUuid!, page: 0, query: _supplierSearchQuery);
                }
              },
              decoration: const InputDecoration(
                hintText: 'Search distributor by name...',
                hintStyle: TextStyle(fontSize: 13, color: secondaryTextColor),
                prefixIcon: Icon(Icons.search_rounded, color: secondaryTextColor, size: 20),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              ),
            ),
          ),

          if (_isLoadingSuppliers)
            const AppShimmer(
              child: Column(
                children: [
                  SkeletonBox(height: 52, borderRadius: 12),
                  SizedBox(height: 8),
                  SkeletonBox(height: 52, borderRadius: 12),
                ],
              ),
            )
          else if (_supplierErrorMessage != null && _apiSuppliers.isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardBorderColor),
              ),
              child: Column(
                children: [
                  Text(
                    _supplierErrorMessage!,
                    style: const TextStyle(fontSize: 13, color: secondaryTextColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_activeCustomerUuid != null) {
                        _fetchSuppliers(_activeCustomerUuid!, page: 0, query: _supplierSearchQuery);
                      }
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            )
          else if (_apiSuppliers.isEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cardBorderColor),
              ),
              child: const Center(
                child: Text(
                  'No distributors available',
                  style: TextStyle(fontSize: 13, color: secondaryTextColor),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else ...[
            ...List.generate(_apiSuppliers.length, (index) {
              final apiSup = _apiSuppliers[index];
              final name = apiSup.name;
              final code = apiSup.distributorCode?.isNotEmpty == true ? apiSup.distributorCode! : 'N/A';
              final isDisabled = apiSup.isDisabled;
              final isSelected = _selectedSupplierIndex == index;
              final addressText = apiSup.displayAddress;
              final branchName = apiSup.defaultBranch?.name ?? 'No Default Branch';
              final mobileStr = apiSup.mobile?.isNotEmpty == true ? apiSup.mobile! : 'N/A';

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: isDisabled
                      ? Colors.grey.shade100
                      : (isSelected ? primaryLightBlue : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDisabled
                        ? Colors.grey.shade300
                        : (isSelected ? primaryBlue : cardBorderColor),
                    width: isSelected && !isDisabled ? 2 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: isDisabled
                      ? () {
                          Get.snackbar(
                            'Supplier Disabled',
                            '${apiSup.name} is unavailable: ${apiSup.disabledReason}.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.amber.shade100,
                            colorText: Colors.amber.shade900,
                          );
                        }
                      : () => _onSupplierSelected(index),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isDisabled
                                    ? Colors.grey.shade200
                                    : (isSelected
                                        ? primaryBlue.withValues(alpha: 0.15)
                                        : const Color(0xFFF3F5FA)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.factory_outlined,
                                color: isDisabled ? Colors.grey : primaryDarkBlue,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          name,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.bold,
                                            color: isDisabled ? Colors.grey : primaryDarkBlue,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (apiSup.regionMatch) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDCFCE7),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Text(
                                            'Region Matched',
                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Code: $code · Mobile: $mobileStr',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: isDisabled ? Colors.grey.shade500 : secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected && !isDisabled)
                              const Icon(Icons.check_circle_rounded, color: primaryBlue, size: 20),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Divider(height: 1, color: cardBorderColor),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Branch: $branchName',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDisabled ? Colors.red.shade700 : primaryDarkBlue,
                              ),
                            ),
                            if (isDisabled)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade100,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  apiSup.disabledReason,
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Address: $addressText',
                          style: const TextStyle(fontSize: 11.5, color: secondaryTextColor),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            // Pagination Controls UI
            if (_supplierTotalPages > 1) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardBorderColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: _supplierCurrentPage > 0 && !_isLoadingSuppliers
                          ? () {
                              if (_activeCustomerUuid != null) {
                                _fetchSuppliers(
                                  _activeCustomerUuid!,
                                  page: _supplierCurrentPage - 1,
                                  query: _supplierSearchQuery,
                                );
                              }
                            }
                          : null,
                    ),
                    Text(
                      'Page ${_supplierCurrentPage + 1} of $_supplierTotalPages',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: (_supplierCurrentPage + 1) < _supplierTotalPages && !_isLoadingSuppliers
                          ? () {
                              if (_activeCustomerUuid != null) {
                                _fetchSuppliers(
                                  _activeCustomerUuid!,
                                  page: _supplierCurrentPage + 1,
                                  query: _supplierSearchQuery,
                                );
                              }
                            }
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ],

          const SizedBox(height: 16),
          const Text(
            '2 · Shipping address',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: primaryDarkBlue,
            ),
          ),
          const SizedBox(height: 10),
          Builder(
            builder: (context) {
              final selectedSup = (_apiSuppliers.isNotEmpty && _selectedSupplierIndex < _apiSuppliers.length)
                  ? _apiSuppliers[_selectedSupplierIndex]
                  : null;
              final addressText = selectedSup?.displayAddress ?? 'Address Not Available';

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: primaryLightBlue,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: primaryBlue, width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primaryBlue.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_shipping_outlined,
                        color: primaryDarkBlue,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  selectedSup != null ? '${selectedSup.name} Address' : 'Supplier Address',
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                    color: primaryDarkBlue,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: primaryBlue,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Auto-Selected',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            addressText,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: primaryDarkBlue,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Automatically updated based on selected supplier',
                            style: TextStyle(
                              fontSize: 11,
                              color: secondaryTextColor,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                if (_apiSuppliers.isNotEmpty) {
                  if (_selectedSupplierIndex >= _apiSuppliers.length) {
                    Get.snackbar(
                      'Supplier Required',
                      'Please select a supplier to proceed.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                    return;
                  }
                  final selectedSup = _apiSuppliers[_selectedSupplierIndex];
                  if (selectedSup.defaultBranch == null) {
                    Get.snackbar(
                      'Supplier Disabled',
                      'Selected supplier has no default branch. Please choose another supplier.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                    return;
                  }
                }
                if (kDebugMode) {
                  print("Selected supplier dist: $activeDistributorUuid, branch: $activeBranchUuid");
                }
                setState(() => _currentStep = 1);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Continue to products',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- STEP 1: PRODUCT CATALOG STEP ---
  Widget _buildProductCatalogStep() {
    if (_isLoadingProducts) {
      return AppShimmer(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 5,
          itemBuilder: (context, index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E3F0)),
              ),
              child: Row(
                children: [
                  const SkeletonBox(width: 50, height: 50, borderRadius: 10),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        SkeletonBox(width: 160, height: 14),
                        SizedBox(height: 6),
                        SkeletonBox(width: 90, height: 12),
                      ],
                    ),
                  ),
                  const SkeletonBox(width: 70, height: 32, borderRadius: 8),
                ],
              ),
            );
          },
        ),
      );
    }

    if (_productErrorMessage != null && _apiProducts.isEmpty) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 40),
              const SizedBox(height: 12),
              Text(
                _productErrorMessage!,
                style: const TextStyle(fontSize: 13, color: secondaryTextColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _fetchProducts,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final String supplierName = (_apiSuppliers.isNotEmpty && _selectedSupplierIndex < _apiSuppliers.length)
        ? _apiSuppliers[_selectedSupplierIndex].name
        : 'Selected Supplier';
    final String shippingAddressText = (_apiSuppliers.isNotEmpty && _selectedSupplierIndex < _apiSuppliers.length)
        ? _apiSuppliers[_selectedSupplierIndex].displayAddress
        : 'Address Not Available';
    final calc = _calculateTotals();

    final activeProducts = _apiProducts.isNotEmpty ? _apiProducts : _products;

    // Dynamically build category filter chips from API products
    final Set<String> categoriesSet = {'All', 'Non zero', 'Zero', 'Scheme'};
    for (var p in activeProducts) {
      if (p.brand.isNotEmpty && p.brand != 'General') categoriesSet.add(p.brand);
      if (p.category.isNotEmpty && p.category != 'General') categoriesSet.add(p.category);
    }
    final categories = categoriesSet.toList();

    final filteredProducts = activeProducts.where((p) {
      final query = _searchQuery.toLowerCase().trim();
      final matchesSearch = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.brand.toLowerCase().contains(query) ||
          p.code.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query) ||
          p.mrp.toString().contains(query);

      if (!matchesSearch) return false;

      if (_selectedCategoryFilter == 'All') return true;
      if (_selectedCategoryFilter == 'Non zero') return (p.stock ?? 0) > 0;
      if (_selectedCategoryFilter == 'Zero') return p.stock != null && p.stock == 0;
      if (_selectedCategoryFilter == 'Scheme') return p.scheme != null;
      return p.brand == _selectedCategoryFilter || p.category == _selectedCategoryFilter;
    }).toList();

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _fetchProducts,
            color: primaryBlue,
            child: ListView(
              padding: const EdgeInsets.all(14),
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              children: [
                // Supplier Summary Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.factory_outlined, color: primaryBlue, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              supplierName,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                            ),
                            Text(
                              'Ship to: $shippingAddressText',
                              style: const TextStyle(fontSize: 11, color: secondaryTextColor),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _currentStep = 0),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Change', style: TextStyle(color: primaryBlue, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Search Bar Field
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: const InputDecoration(
                      hintText: 'Search product name, SKU code or MRP',
                      hintStyle: TextStyle(fontSize: 13, color: secondaryTextColor),
                      prefixIcon: Icon(Icons.search_rounded, color: secondaryTextColor, size: 20),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: categories.map((cat) {
                      final isSelected = _selectedCategoryFilter == cat;
                      return Container(
                        margin: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedCategoryFilter = cat);
                            }
                          },
                          selectedColor: primaryDarkBlue,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.white : primaryDarkBlue,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(color: isSelected ? primaryDarkBlue : cardBorderColor),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Products Cards List
                ...filteredProducts.map((product) => _buildProductCard(product)),

                if (filteredProducts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(
                      child: Text('No products match your criteria.', style: TextStyle(color: secondaryTextColor)),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Sticky Bottom Order Summary Footer
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: cardBorderColor)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${calc.totalBaseUnits} units · ${calc.itemTypesCount} items',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                    ),
                    Text(
                      'Net ${_formatDoubleCurrency(calc.net)}',
                      style: const TextStyle(fontSize: 12, color: secondaryTextColor),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 42,
                child: ElevatedButton(
                  onPressed: calc.totalBaseUnits > 0 ? () => setState(() => _currentStep = 2) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFCBD5E1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Preview ›', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(TakeOrderProduct product) {
    final hasStock = product.stock != null;
    final isOutOfStock = hasStock && product.stock == 0;
    final selectedUom = _getSelectedUom(product);
    final multiplier = selectedUom.multiplier;
    final baseQty = _quantities[product.id] ?? 0;
    final selectedUomUnits = baseQty ~/ multiplier;

    final List<String> details = [];
    if (product.brand.isNotEmpty && product.brand != 'General') {
      details.add(product.brand);
    }
    if (product.code.isNotEmpty) {
      details.add('Code: ${product.code}');
    }
    if (product.size != null && product.size!.trim().isNotEmpty) {
      details.add('Size: ${product.size!.trim()}');
    }
    if (product.oemPartNumber != null && product.oemPartNumber!.trim().isNotEmpty) {
      details.add('OEM No: ${product.oemPartNumber!.trim()}');
    }
    details.add('UOM ${product.baseUom}');
    final subtitleText = details.join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                    ),
                    Text(
                      subtitleText,
                      style: const TextStyle(fontSize: 11.5, color: secondaryTextColor),
                    ),
                  ],
                ),
              ),
              if (!product.priceAvailable)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBE3E3),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    'Price not available for this product',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB42F2F)),
                  ),
                )
              else if (hasStock)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isOutOfStock ? const Color(0xFFFBE3E3) : const Color(0xFFDFF4E9),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  isOutOfStock ? 'Out of stock' : '${product.stock} ${product.baseUom} in stock',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isOutOfStock ? const Color(0xFFB42F2F) : const Color(0xFF15774A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // UOM Dropdown Trigger Button
          Row(
            children: [
              InkWell(
                onTap: () => _showUomBottomSheet(product),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: primaryLightBlue,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFB4C3E3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 16, color: primaryBlue),
                      const SizedBox(width: 6),
                      Text(
                        'UOM: ${selectedUom.name} ▾',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primaryBlue),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  multiplier > 1 ? '1 ${selectedUom.name} = $multiplier ${product.baseUom}' : 'Base unit · ${product.baseUom}',
                  style: const TextStyle(fontSize: 11, color: secondaryTextColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Price Grid Tiers (MRP, Selling)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(child: _buildPriceCell('MRP', _formatCurrency(product.mrp * multiplier))),
                Expanded(child: _buildPriceCell('Selling', _formatCurrency(product.sellingPrice * multiplier), isHighlight: true)),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Scheme & Stepper Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (product.scheme != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4D6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '🎁 ${product.scheme!.description}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8A5D00)),
                  ),
                )
              else
                const Text('No scheme', style: TextStyle(fontSize: 11, color: secondaryTextColor)),

              // Stepper Quantity Controller
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: cardBorderColor),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: baseQty > 0 ? () => _adjustQuantity(product, -1) : null,
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(9)),
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        child: const Text('−', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDarkBlue)),
                      ),
                    ),
                    Container(
                      width: 40,
                      alignment: Alignment.center,
                      child: Text(
                        '$selectedUomUnits',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                      ),
                    ),
                    InkWell(
                      onTap: () => _adjustQuantity(product, 1),
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(9)),
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        child: const Text('+', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDarkBlue)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Quantity Conversion & Hint
          if (baseQty > 0) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: primaryLightBlue,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$selectedUomUnits ${selectedUom.name} × $multiplier = $baseQty ${product.baseUom} · ${_formatCurrency(baseQty * product.sellingPrice)}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryBlue),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceCell(String label, String val, {bool isHighlight = false}) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: secondaryTextColor)),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isHighlight ? primaryBlue : primaryDarkBlue,
          ),
        ),
      ],
    );
  }

  // --- STEP 2: ORDER PREVIEW STEP ---
  Widget _buildOrderPreviewStep() {
    final String supplierName = (_apiSuppliers.isNotEmpty && _selectedSupplierIndex < _apiSuppliers.length)
        ? _apiSuppliers[_selectedSupplierIndex].name
        : 'Selected Supplier';
    final String branchName = (_apiSuppliers.isNotEmpty && _selectedSupplierIndex < _apiSuppliers.length)
        ? (_apiSuppliers[_selectedSupplierIndex].defaultBranch?.name ?? 'Main Branch')
        : 'Main Branch';
    final String shippingAddressText = (_apiSuppliers.isNotEmpty && _selectedSupplierIndex < _apiSuppliers.length)
        ? _apiSuppliers[_selectedSupplierIndex].displayAddress
        : 'Address Not Available';
    final calc = _calculateTotals();

    final activeProducts = _apiProducts.isNotEmpty ? _apiProducts : _products;
    final selectedProductIds = _quantities.keys.where((id) => (_quantities[id] ?? 0) > 0).toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            physics: const BouncingScrollPhysics(),
            children: [
              // Supplier & Ship-To Card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorderColor),
                ),
                child: Column(
                  children: [
                    _buildPreviewKvRow('Supplier', supplierName),
                    _buildPreviewKvRow('Default Branch', branchName),
                    _buildPreviewKvRow('Ship to', shippingAddressText, isLast: true),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Selected Items
              ...selectedProductIds.map((id) {
                final product = activeProducts.firstWhereOrNull((p) => p.id == id);
                if (product == null) return const SizedBox.shrink();
                final baseQty = _quantities[id] ?? 0;
                final selectedUom = _getSelectedUom(product);
                final multiplier = selectedUom.multiplier;
                final uomUnits = baseQty ~/ multiplier;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$uomUnits ${selectedUom.name} · ${_formatCurrency(product.sellingPrice * multiplier)}/${selectedUom.name} = ${_formatCurrency(baseQty * product.sellingPrice)}',
                              style: const TextStyle(fontSize: 11.5, color: secondaryTextColor),
                            ),
                          ],
                        ),
                      ),

                      // Stepper
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: cardBorderColor),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => _adjustQuantity(product, -1),
                              borderRadius: const BorderRadius.horizontal(left: Radius.circular(9)),
                              child: Container(
                                width: 30,
                                height: 30,
                                alignment: Alignment.center,
                                child: const Text('−', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryDarkBlue)),
                              ),
                            ),
                            Container(
                              width: 34,
                              alignment: Alignment.center,
                              child: Text(
                                '$uomUnits',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                              ),
                            ),
                            InkWell(
                              onTap: () => _adjustQuantity(product, 1),
                              borderRadius: const BorderRadius.horizontal(right: Radius.circular(9)),
                              child: Container(
                                width: 30,
                                height: 30,
                                alignment: Alignment.center,
                                child: const Text('+', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryDarkBlue)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 12),

              // Financial Order Summary Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Order summary',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                    ),
                    const SizedBox(height: 10),
                    _buildPreviewKvRow('Gross value', _formatDoubleCurrency(calc.gross)),
                    _buildPreviewKvRow('Scheme discount', '- ${_formatDoubleCurrency(calc.discount)}', valColor: const Color(0xFF15774A)),
                    _buildPreviewKvRow('Taxable value', _formatDoubleCurrency(calc.taxable)),
                    _buildPreviewKvRow('CGST 9%', _formatDoubleCurrency(calc.gst / 2)),
                    _buildPreviewKvRow('SGST 9%', _formatDoubleCurrency(calc.gst / 2)),
                    _buildPreviewKvRow('Net payable', _formatDoubleCurrency(calc.net), isBold: true, isLast: true),

                    // Unlocked Rewards Pills
                    if (calc.freeRewards.isNotEmpty || calc.discountSavings.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          ...calc.freeRewards.map((reward) => _buildRewardPill('🎁 $reward')),
                          ...calc.discountSavings.map((sav) => _buildRewardPill('🎁 $sav')),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Error banner display if submission failed
              if (_orderSubmitError != null) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBE3E3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF87171)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: Color(0xFFB42F2F), size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _orderSubmitError!,
                          style: const TextStyle(fontSize: 12.5, color: Color(0xFFB42F2F)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Submit Order Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: (_isSubmittingOrder || calc.totalBaseUnits <= 0)
                      ? null
                      : () => _submitOrder(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: primaryBlue.withValues(alpha: 0.6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isSubmittingOrder
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          _orderSubmitError != null ? 'Retry Submit Secondary Order' : 'Submit Secondary Order',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewKvRow(String key, String value, {Color? valColor, bool isBold = false, bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: !isLast
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: cardBorderColor, width: 0.8)),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key, style: TextStyle(fontSize: 12.5, color: isBold ? primaryDarkBlue : secondaryTextColor, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: isBold ? 16 : 13,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: valColor ?? primaryDarkBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFDFF4E9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15774A)),
      ),
    );
  }

  // --- STEP 3: ORDER CONFIRMATION & CELEBRATION OVERLAY ---
  Widget _buildConfirmationOverlay() {
    final res = _placedOrderResult!;
    final double netVal = res['net'] as double;
    final double discountVal = res['discount'] as double;
    final String orderNo = res['orderNumber'] as String? ?? res['ref'] as String;
    final String statusStr = res['status'] as String? ?? 'PENDING';
    final bool isReplayed = res['replayed'] as bool? ?? false;
    final List<String> freeRewards = List<String>.from(res['freeRewards'] ?? []);

    final bool hasSavings = (discountVal > 0) || freeRewards.isNotEmpty;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hasSavings ? '🎉' : '✅',
                style: const TextStyle(fontSize: 52),
              ),
              const SizedBox(height: 6),
              Text(
                hasSavings ? 'Secondary Order Placed!' : 'Secondary Order Placed Successfully',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryDarkBlue),
              ),
              const SizedBox(height: 4),
              Text(
                hasSavings ? 'You unlocked scheme benefits on this secondary order' : 'Secondary Order $orderNo sent to ${res['supplier']}',
                style: const TextStyle(fontSize: 12.5, color: secondaryTextColor),
              ),
              if (isReplayed) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4D6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Replayed Order (Idempotency Handled)',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF8A5D00)),
                  ),
                ),
              ],
              const SizedBox(height: 14),

              if (hasSavings) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF4D6), Color(0xFFFFD36A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Text('Scheme savings on this order', style: TextStyle(fontSize: 11.5, color: primaryDarkBlue)),
                      const SizedBox(height: 2),
                      Text(
                        _formatDoubleCurrency(discountVal),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ...freeRewards.map((r) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFFDFF4E9), borderRadius: BorderRadius.circular(10)),
                      child: Row(
                        children: [
                          const Text('🎁', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(r, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF15774A)))),
                        ],
                      ),
                    )),
              ],

              // Reference Card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorderColor),
                ),
                child: Column(
                  children: [
                    _buildPreviewKvRow('Order number', orderNo),
                    if (res['sfaReference'] != null)
                      _buildPreviewKvRow('SFA reference', res['sfaReference'].toString()),
                    _buildPreviewKvRow('Total amount', _formatDoubleCurrency(netVal)),
                    _buildPreviewKvRow('Status', statusStr.toUpperCase(), valColor: const Color(0xFF15774A), isLast: true),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Share order copy', style: TextStyle(fontSize: 12, color: secondaryTextColor)),
              ),
              const SizedBox(height: 8),

              // Share Actions
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Get.snackbar('Copied', 'Order details copied to clipboard.');
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(color: const Color(0xFFF3F5FA), borderRadius: BorderRadius.circular(12)),
                        child: const Column(
                          children: [
                            Text('💬', style: TextStyle(fontSize: 20)),
                            SizedBox(height: 2),
                            Text('WhatsApp', style: TextStyle(fontSize: 11, color: primaryDarkBlue)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Get.snackbar('Email', 'Order email draft opened.');
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(color: const Color(0xFFF3F5FA), borderRadius: BorderRadius.circular(12)),
                        child: const Column(
                          children: [
                            Text('✉️', style: TextStyle(fontSize: 20)),
                            SizedBox(height: 2),
                            Text('Email', style: TextStyle(fontSize: 11, color: primaryDarkBlue)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Get.snackbar('Copied', 'Order summary copied.');
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(color: const Color(0xFFF3F5FA), borderRadius: BorderRadius.circular(12)),
                        child: const Column(
                          children: [
                            Text('📋', style: TextStyle(fontSize: 20)),
                            SizedBox(height: 2),
                            Text('Copy', style: TextStyle(fontSize: 11, color: primaryDarkBlue)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _placedOrderResult = null;
                      _quantities.clear();
                      _currentStep = 0;
                    });
                    Get.back(); // returns to Visit Details
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Done', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
