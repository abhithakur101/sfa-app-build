import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/outlet.dart';
import '../../routes/route_names.dart';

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
  final int id;
  final String name;
  final String brand;
  final String baseUom;
  final int mrp;
  final int ptr;
  final int sellingPrice;
  final SchemeOffer? scheme;
  final int stock;
  final List<UnitOfMeasure> uoms;

  TakeOrderProduct({
    required this.id,
    required this.name,
    required this.brand,
    required this.baseUom,
    required this.mrp,
    required this.ptr,
    required this.sellingPrice,
    this.scheme,
    required this.stock,
    required this.uoms,
  });
}

class SupplierOption {
  final String name;
  final String location;
  final String creditInfo;

  SupplierOption({
    required this.name,
    required this.location,
    required this.creditInfo,
  });
}

class ShippingAddressOption {
  final String type;
  final String address;

  ShippingAddressOption({
    required this.type,
    required this.address,
  });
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
  int _selectedAddressIndex = 0;
  String _selectedCategoryFilter = 'All';
  String _searchQuery = '';

  // Quantities stored in base UOM units for each product ID
  final Map<int, int> _quantities = {};

  // Selected UOM index for each product ID
  final Map<int, int> _selectedUomIndices = {};

  // Order result state for confirmation overlay
  Map<String, dynamic>? _placedOrderResult;

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);

  final List<SupplierOption> _suppliers = [
    SupplierOption(
      name: 'Bharat Traders',
      location: 'Habibganj, Bhopal',
      creditInfo: 'Credit ₹7.5L available',
    ),
    SupplierOption(
      name: 'Khan Wholesale',
      location: 'Old City, Bhopal',
      creditInfo: 'Credit ₹3.2L available',
    ),
    SupplierOption(
      name: 'Agrawal Agencies',
      location: 'MP Nagar, Bhopal',
      creditInfo: 'Credit ₹1.1L available',
    ),
  ];

  final List<ShippingAddressOption> _addresses = [
    ShippingAddressOption(
      type: 'Shop',
      address: '1st Cross A Block, Bhopal 462001',
    ),
    ShippingAddressOption(
      type: 'Godown',
      address: 'Plot 14, Mandideep Industrial Area',
    ),
  ];

  final List<TakeOrderProduct> _products = [
    TakeOrderProduct(
      id: 0,
      name: 'Engine Oil 1L',
      brand: 'Castrol',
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
      id: 1,
      name: 'Engine Oil 4L',
      brand: 'Castrol',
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
    TakeOrderProduct(
      id: 2,
      name: 'Brake Pad Set',
      brand: 'Bosch',
      baseUom: 'Set',
      mrp: 780,
      ptr: 640,
      sellingPrice: 540,
      scheme: SchemeOffer(type: 'f', reqQty: 6, freeOrDiscountVal: 1),
      stock: 0, // Out of stock
      uoms: [
        UnitOfMeasure(name: 'Set', multiplier: 1),
        UnitOfMeasure(name: 'Box', multiplier: 6),
      ],
    ),
    TakeOrderProduct(
      id: 3,
      name: 'Air Filter',
      brand: 'Bosch',
      baseUom: 'Pcs',
      mrp: 310,
      ptr: 250,
      sellingPrice: 210,
      scheme: null,
      stock: 25,
      uoms: [
        UnitOfMeasure(name: 'Pcs', multiplier: 1),
        UnitOfMeasure(name: 'Box', multiplier: 10),
        UnitOfMeasure(name: 'Case', multiplier: 50),
      ],
    ),
    TakeOrderProduct(
      id: 4,
      name: 'Spark Plug',
      brand: 'NGK',
      baseUom: 'Pcs',
      mrp: 180,
      ptr: 140,
      sellingPrice: 118,
      scheme: SchemeOffer(type: 'd', reqQty: 20, freeOrDiscountVal: 8),
      stock: 150,
      uoms: [
        UnitOfMeasure(name: 'Pcs', multiplier: 1),
        UnitOfMeasure(name: 'Box', multiplier: 10),
        UnitOfMeasure(name: 'Case', multiplier: 100),
      ],
    ),
    TakeOrderProduct(
      id: 5,
      name: 'Coolant 1L',
      brand: 'Gulf',
      baseUom: 'Ltr',
      mrp: 260,
      ptr: 205,
      sellingPrice: 175,
      scheme: SchemeOffer(type: 'f', reqQty: 12, freeOrDiscountVal: 2),
      stock: 0,
      uoms: [
        UnitOfMeasure(name: 'Ltr', multiplier: 1),
        UnitOfMeasure(name: 'Box', multiplier: 12),
      ],
    ),
    TakeOrderProduct(
      id: 6,
      name: 'Gear Oil 500ml',
      brand: 'Gulf',
      baseUom: 'Btl',
      mrp: 190,
      ptr: 150,
      sellingPrice: 128,
      scheme: null,
      stock: 64,
      uoms: [
        UnitOfMeasure(name: 'Btl', multiplier: 1),
        UnitOfMeasure(name: 'Box', multiplier: 12),
        UnitOfMeasure(name: 'Case', multiplier: 48),
      ],
    ),
    TakeOrderProduct(
      id: 7,
      name: 'Chain Lube',
      brand: 'Motul',
      baseUom: 'Btl',
      mrp: 350,
      ptr: 285,
      sellingPrice: 245,
      scheme: SchemeOffer(type: 'd', reqQty: 10, freeOrDiscountVal: 6),
      stock: 18,
      uoms: [
        UnitOfMeasure(name: 'Btl', multiplier: 1),
        UnitOfMeasure(name: 'Box', multiplier: 6),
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
    final multiplier = _getUomMultiplier(product);
    final currentBase = _quantities[product.id] ?? 0;
    final newBase = currentBase + (stepDelta * multiplier);

    if (newBase >= 0 && newBase <= product.stock) {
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

    _quantities.forEach((productId, baseQty) {
      if (baseQty <= 0) return;
      final product = _products.firstWhere((p) => p.id == productId);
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
              '${product.name} · ${product.stock} ${product.baseUom} in stock',
              style: const TextStyle(fontSize: 12, color: secondaryTextColor),
            ),
            const SizedBox(height: 14),
            ...List.generate(product.uoms.length, (index) {
              final uom = product.uoms[index];
              final isSelected = currentUomIndex == index;
              final isStockEnough = product.stock >= uom.multiplier;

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
                  onTap: isStockEnough
                      ? () {
                          setState(() {
                            _selectedUomIndices[product.id] = index;
                          });
                          Get.back();
                        }
                      : null,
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

  void _submitOrder() {
    final calc = _calculateTotals();
    final now = DateTime.now();
    final randomSuffix = (1000 + Random().nextInt(9000)).toString();
    final orderRef = 'ORD-${DateFormat('yyMMdd').format(now)}-$randomSuffix';

    final supplier = _suppliers[_selectedSupplierIndex];
    final address = _addresses[_selectedAddressIndex];

    setState(() {
      _placedOrderResult = {
        'ref': orderRef,
        'net': calc.net,
        'discount': calc.discount,
        'supplier': supplier.name,
        'address': '${address.type} · ${address.address}',
        'freeRewards': calc.freeRewards,
        'discountSavings': calc.discountSavings,
      };
      _currentStep = 3; // Confirmation
    });
  }

  @override
  Widget build(BuildContext context) {
    final Outlet? outlet = Get.arguments as Outlet?;
    final String shopName = outlet?.firmName.isNotEmpty == true
        ? outlet!.firmName
        : (outlet != null ? '${outlet.firstName} ${outlet.lastName}' : 'MANAV MEWA BANDI');

    return Scaffold(
      backgroundColor: const Color(0xFFF4F3F9),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
            _buildHeaderBar(shopName),

            // Step Content Body
            Expanded(
              child: _buildStepBody(outlet),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderBar(String shopName) {
    String stepTitle = 'Take order';
    if (_currentStep == 2) stepTitle = 'Order preview';
    if (_currentStep == 3) stepTitle = 'Order confirmation';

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
          Text(
            shopName.split(' ')[0],
            style: const TextStyle(color: Colors.white70, fontSize: 12),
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
      return _buildSupplierAndAddressStep();
    } else if (_currentStep == 1) {
      return _buildProductCatalogStep();
    } else {
      return _buildOrderPreviewStep();
    }
  }

  // --- STEP 0: SUPPLIER & SHIPPING ADDRESS SELECTION ---
  Widget _buildSupplierAndAddressStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '1 · Select supplier',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: primaryDarkBlue,
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(_suppliers.length, (index) {
            final sup = _suppliers[index];
            final isSelected = _selectedSupplierIndex == index;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: isSelected ? primaryLightBlue : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? primaryBlue : cardBorderColor,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: InkWell(
                onTap: () => setState(() => _selectedSupplierIndex = index),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected ? primaryBlue.withValues(alpha: 0.15) : const Color(0xFFF3F5FA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.factory_outlined, color: primaryDarkBlue, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sup.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: primaryDarkBlue,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${sup.location} · ${sup.creditInfo}',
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
          ...List.generate(_addresses.length, (index) {
            final adr = _addresses[index];
            final isSelected = _selectedAddressIndex == index;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: isSelected ? primaryLightBlue : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? primaryBlue : cardBorderColor,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: InkWell(
                onTap: () => setState(() => _selectedAddressIndex = index),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected ? primaryBlue.withValues(alpha: 0.15) : const Color(0xFFF3F5FA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          index == 0 ? Icons.storefront_outlined : Icons.apartment_outlined,
                          color: primaryDarkBlue,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              adr.type,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: primaryDarkBlue,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              adr.address,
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

          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => setState(() => _currentStep = 1),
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
    final sup = _suppliers[_selectedSupplierIndex];
    final adr = _addresses[_selectedAddressIndex];
    final calc = _calculateTotals();

    final categories = ['All', 'Non zero', 'Zero', 'Scheme', 'Castrol', 'Bosch', 'NGK', 'Gulf', 'Motul'];

    final filteredProducts = _products.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.brand.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.mrp.toString().contains(_searchQuery);

      if (!matchesSearch) return false;

      if (_selectedCategoryFilter == 'All') return true;
      if (_selectedCategoryFilter == 'Non zero') return p.stock > 0;
      if (_selectedCategoryFilter == 'Zero') return p.stock == 0;
      if (_selectedCategoryFilter == 'Scheme') return p.scheme != null;
      return p.brand == _selectedCategoryFilter;
    }).toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            physics: const BouncingScrollPhysics(),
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
                            sup.name,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                          ),
                          Text(
                            'Ship to: ${adr.type}',
                            style: const TextStyle(fontSize: 11, color: secondaryTextColor),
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
                    hintText: 'Search product name, brand or MRP',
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
    final isOutOfStock = product.stock == 0;
    final selectedUom = _getSelectedUom(product);
    final multiplier = selectedUom.multiplier;
    final baseQty = _quantities[product.id] ?? 0;
    final selectedUomUnits = baseQty ~/ multiplier;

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
                      '${product.brand} · UOM ${product.baseUom}',
                      style: const TextStyle(fontSize: 11.5, color: secondaryTextColor),
                    ),
                  ],
                ),
              ),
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

          // Price Grid Tiers (MRP, PTR, Selling)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(child: _buildPriceCell('MRP', _formatCurrency(product.mrp * multiplier))),
                Expanded(child: _buildPriceCell('PTR', _formatCurrency(product.ptr * multiplier))),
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
                      onTap: (!isOutOfStock && baseQty > 0) ? () => _adjustQuantity(product, -1) : null,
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
                      onTap: (!isOutOfStock && (baseQty + multiplier) <= product.stock) ? () => _adjustQuantity(product, 1) : null,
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
    final sup = _suppliers[_selectedSupplierIndex];
    final adr = _addresses[_selectedAddressIndex];
    final calc = _calculateTotals();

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
                    _buildPreviewKvRow('Supplier', sup.name),
                    _buildPreviewKvRow('Ship to', adr.type, isLast: true),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Selected Items
              ...selectedProductIds.map((id) {
                final product = _products.firstWhere((p) => p.id == id);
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
                              onTap: (baseQty + multiplier <= product.stock) ? () => _adjustQuantity(product, 1) : null,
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
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: calc.totalBaseUnits > 0 ? () => _submitOrder() : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Submit order', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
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
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 16 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valColor ?? primaryDarkBlue,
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
    final String orderRef = res['ref'] as String;
    final List<String> freeRewards = List<String>.from(res['freeRewards'] ?? []);
    final List<String> discountSavings = List<String>.from(res['discountSavings'] ?? []);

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
                hasSavings ? 'Congratulations!' : 'Order placed',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryDarkBlue),
              ),
              const SizedBox(height: 4),
              Text(
                hasSavings ? 'You unlocked scheme benefits on this order' : 'Sent to ${res['supplier']}',
                style: const TextStyle(fontSize: 12.5, color: secondaryTextColor),
              ),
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
                    _buildPreviewKvRow('Order reference', orderRef),
                    _buildPreviewKvRow('Net value', _formatDoubleCurrency(netVal)),
                    _buildPreviewKvRow('Status', 'Submitted', valColor: const Color(0xFF15774A), isLast: true),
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
