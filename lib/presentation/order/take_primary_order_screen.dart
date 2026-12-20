import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/primary_order_models.dart';
import 'primary_order_controller.dart';

class TakePrimaryOrderScreen extends StatelessWidget {
  const TakePrimaryOrderScreen({super.key});

  static const Color primaryNavy = Color(0xFF17193F);
  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PrimaryOrderController());

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Header Bar
            _buildTopHeader(context, controller),

            // 2. Supplier Selection Section
            _buildSupplierSection(context, controller),

            // 3. Product List & Cart
            Expanded(
              child: Obx(() {
                if (controller.isLoadingSuppliers.value) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: primaryBlue),
                        SizedBox(height: 12),
                        Text(
                          'Loading suppliers…',
                          style: TextStyle(
                            fontSize: 13,
                            color: secondaryTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (controller.supplierError.value.isNotEmpty && controller.suppliers.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 44),
                          const SizedBox(height: 12),
                          Text(
                            controller.supplierError.value,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 13, color: secondaryTextColor),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => controller.fetchSuppliers(),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryNavy,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (controller.suppliers.isEmpty) {
                  return _buildEmptySuppliersState(controller);
                }

                return Column(
                  children: [
                    // Search Bar
                    _buildSearchBar(controller),

                    // Products List
                    Expanded(
                      child: _buildProductList(controller),
                    ),
                  ],
                );
              }),
            ),

            // 4. Bottom Order Summary Bar
            _buildBottomOrderBar(context, controller),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context, PrimaryOrderController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryNavy, primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Get.back(),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Take Primary Order',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.5,
                  ),
                ),
                const SizedBox(height: 1),
                Obx(
                  () => Text(
                    controller.distributorName.value,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierSection(
      BuildContext context, PrimaryOrderController controller) {
    return Obx(() {
      if (controller.suppliers.isEmpty) return const SizedBox.shrink();

      final filtered = controller.filteredSuppliers;

      return Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SELECT SUPPLIER',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: secondaryTextColor,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),

            // Supplier Search Field (when multiple suppliers exist or search is active)
            if (controller.suppliers.length > 1 ||
                controller.supplierSearchQuery.value.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardBorderColor),
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Icon(Icons.search_rounded,
                          color: secondaryTextColor, size: 20),
                    ),
                    Expanded(
                      child: TextField(
                        onChanged: (val) => controller.setSupplierSearchQuery(val),
                        style: const TextStyle(fontSize: 13, color: primaryNavy),
                        decoration: const InputDecoration(
                          hintText: 'Search supplier by name or code...',
                          hintStyle: TextStyle(
                              fontSize: 13, color: secondaryTextColor),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                        ),
                      ),
                    ),
                    if (controller.supplierSearchQuery.value.isNotEmpty)
                      GestureDetector(
                        onTap: () => controller.setSupplierSearchQuery(''),
                        child: const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(Icons.close_rounded,
                              size: 18, color: secondaryTextColor),
                        ),
                      ),
                  ],
                ),
              ),

            // Supplier Cards List
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    'No suppliers matching "${controller.supplierSearchQuery.value}"',
                    style: const TextStyle(
                        fontSize: 12.5, color: secondaryTextColor),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: controller.suppliers.length > 2 ? 230 : double.infinity,
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: filtered
                        .map((supplier) =>
                            _buildSupplierCard(supplier, controller))
                        .toList(),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildSupplierCard(
      PrimaryOrderSupplierModel supplier, PrimaryOrderController controller) {
    return Obx(() {
      final isSelected =
          controller.selectedSupplier.value?.supplierUuid == supplier.supplierUuid;
      final code =
          supplier.supplierCode.isNotEmpty ? supplier.supplierCode : 'N/A';
      final addressText = supplier.fullAddress;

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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => controller.onSupplierChanged(supplier),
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
                          color: isSelected
                              ? primaryBlue.withValues(alpha: 0.15)
                              : const Color(0xFFF3F5FA),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.factory_outlined,
                          color: isSelected ? primaryNavy : secondaryTextColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              supplier.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: primaryNavy,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Code: $code',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: secondaryTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: primaryBlue,
                          size: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: cardBorderColor),
                  const SizedBox(height: 6),
                  Text(
                    'Address: $addressText',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: secondaryTextColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildEmptySuppliersState(PrimaryOrderController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFFEF3C7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                size: 40,
                color: Color(0xFFB45309),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No suppliers mapped',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: primaryNavy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'No suppliers are mapped to this distributor yet. Please contact Admin.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: secondaryTextColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => controller.fetchSuppliers(),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryNavy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Retry Suppliers'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(PrimaryOrderController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorderColor),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, size: 20, color: primaryBlue),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                onChanged: (val) => controller.setSearchQuery(val),
                style: const TextStyle(fontSize: 13, color: primaryNavy),
                decoration: const InputDecoration(
                  hintText: 'Search product by name or code…',
                  hintStyle: TextStyle(fontSize: 12.5, color: secondaryTextColor),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            Obx(() {
              if (controller.productSearchQuery.value.isNotEmpty) {
                return GestureDetector(
                  onTap: () => controller.setSearchQuery(''),
                  child: const Icon(Icons.close_rounded,
                      size: 18, color: secondaryTextColor),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildProductList(PrimaryOrderController controller) {
    return Obx(() {
      if (controller.isLoadingProducts.value) {
        return const Center(
          child: CircularProgressIndicator(color: primaryBlue),
        );
      }

      if (controller.products.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.inventory_2_outlined,
                  size: 40, color: secondaryTextColor),
              const SizedBox(height: 8),
              const Text(
                'No orderable products found',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: primaryNavy),
              ),
            ],
          ),
        );
      }

      return NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (scrollInfo.metrics.pixels >=
              scrollInfo.metrics.maxScrollExtent - 200) {
            controller.fetchProducts(refresh: false);
          }
          return false;
        },
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics()),
          itemCount: controller.products.length +
              (controller.isLoadingMoreProducts.value ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == controller.products.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: CircularProgressIndicator(
                      color: primaryBlue, strokeWidth: 2),
                ),
              );
            }
            final product = controller.products[index];
            return _buildProductCard(product, controller);
          },
        ),
      );
    });
  }

  Widget _buildProductCard(
      PrimaryOrderProductModel product, PrimaryOrderController controller) {
    return Obx(() {
      final qty = controller.cartQuantities[product.productUuid] ?? 0;

      final List<String> details = [];
      if (product.brandName != null &&
          product.brandName!.trim().isNotEmpty &&
          product.brandName!.trim() != 'General') {
        details.add(product.brandName!.trim());
      }
      if (product.productCode.trim().isNotEmpty) {
        details.add('Code: ${product.productCode.trim()}');
      }
      if (product.size != null && product.size!.trim().isNotEmpty) {
        details.add('Size: ${product.size!.trim()}');
      }
      if (product.oemPartNumber != null &&
          product.oemPartNumber!.trim().isNotEmpty) {
        details.add('OEM No: ${product.oemPartNumber!.trim()}');
      }
      final subtitleText = details.isNotEmpty
          ? details.join(' · ')
          : 'Code: ${product.productCode}';

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: qty > 0 ? primaryBlue : cardBorderColor,
            width: qty > 0 ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitleText,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: secondaryTextColor,
                    ),
                  ),
                  if (product.purchaseRate != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      "Purchase Rate: ₹${product.purchaseRate!.toStringAsFixed(2)}"
                      "${product.taxRate != null ? ' (Tax: ${product.taxRate}%)' : ''}",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primaryBlue,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Quantity Control Buttons
            Container(
              decoration: BoxDecoration(
                color: qty > 0 ? primaryLightBlue : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cardBorderColor),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: qty > 0
                        ? () => controller.decrementQuantity(product)
                        : null,
                    icon: const Icon(Icons.remove, size: 16),
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                  ),
                  Text(
                    '$qty',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryNavy,
                    ),
                  ),
                  IconButton(
                    onPressed: () => controller.incrementQuantity(product),
                    icon: const Icon(Icons.add, size: 16),
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildBottomOrderBar(
      BuildContext context, PrimaryOrderController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: cardBorderColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Items: ${controller.totalItemCount} | Qty: ${controller.totalQuantity}',
                    style: const TextStyle(fontSize: 12, color: secondaryTextColor),
                  ),
                  if (controller.totalEstimatedAmount > 0)
                    Text(
                      '₹${controller.totalEstimatedAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: primaryNavy,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Obx(
            () => ElevatedButton(
              onPressed: controller.totalItemCount > 0
                  ? () => _showReviewOrderSheet(context, controller)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryNavy,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text('Review Order',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _showReviewOrderSheet(
      BuildContext context, PrimaryOrderController controller) {
    final remarksCtrl = TextEditingController();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cardBorderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Review Primary Order',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Distributor: ${controller.distributorName.value}\nSupplier: ${controller.selectedSupplier.value?.name ?? ''}",
              style: const TextStyle(fontSize: 12.5, color: secondaryTextColor),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: Obx(
                () => ListView(
                  physics: const BouncingScrollPhysics(),
                  children: controller.cartQuantities.entries.map((entry) {
                    final prod = controller.cartProducts[entry.key];
                    final List<String> itemDetails = [];
                    if (prod != null) {
                      if (prod.brandName != null &&
                          prod.brandName!.trim().isNotEmpty &&
                          prod.brandName!.trim() != 'General') {
                        itemDetails.add(prod.brandName!.trim());
                      }
                      if (prod.productCode.trim().isNotEmpty) {
                        itemDetails.add('Code: ${prod.productCode.trim()}');
                      }
                      if (prod.size != null && prod.size!.trim().isNotEmpty) {
                        itemDetails.add('Size: ${prod.size!.trim()}');
                      }
                      if (prod.oemPartNumber != null &&
                          prod.oemPartNumber!.trim().isNotEmpty) {
                        itemDetails.add('OEM No: ${prod.oemPartNumber!.trim()}');
                      }
                    }
                    final itemSubtitle = itemDetails.isNotEmpty
                        ? itemDetails.join(' · ')
                        : (prod?.productCode != null && prod!.productCode.isNotEmpty
                            ? "Code: ${prod.productCode}"
                            : "");

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: cardBorderColor),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(prod?.name ?? 'Product',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: primaryNavy)),
                                if (itemSubtitle.isNotEmpty)
                                  Text(itemSubtitle,
                                      style: const TextStyle(
                                          fontSize: 11, color: secondaryTextColor)),
                              ],
                            ),
                          ),
                          Text("Qty: ${entry.value}",
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: primaryBlue)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 10),
            TextField(
              controller: remarksCtrl,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Order remarks (optional)...',
                hintStyle: const TextStyle(fontSize: 12, color: secondaryTextColor),
                fillColor: const Color(0xFFF8FAFC),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: cardBorderColor),
                ),
              ),
            ),
            const SizedBox(height: 14),

            Obx(
              () => SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () => controller.submitPrimaryOrder(
                          remarks: remarksCtrl.text.trim()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryNavy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: controller.isSubmitting.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Confirm & Submit Primary Order',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
