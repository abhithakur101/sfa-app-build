import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/hero_tags.dart';
import '../../core/widgets/app_hero.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../data/models/primary_order_models.dart';
import '../../domain/repositories/primary_order_repository.dart';

class PrimaryOrderDetailController extends GetxController {
  PrimaryOrderRepository get _repository => Get.find<PrimaryOrderRepository>();

  final isLoading = false.obs;
  final orderDetail = Rxn<PrimaryOrderDetailModel>();
  final errorMessage = ''.obs;

  late String orderUuid;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is String) {
      orderUuid = args;
      fetchOrderDetail();
    }
  }

  Future<void> fetchOrderDetail() async {
    if (orderUuid.isEmpty) return;

    isLoading.value = true;
    errorMessage.value = '';
    try {
      final detail = await _repository.getPrimaryOrderDetail(orderUuid);
      orderDetail.value = detail;
    } catch (e) {
      String msg = e.toString();
      if (msg.startsWith("Exception: ")) msg = msg.substring(11);
      errorMessage.value = msg;
    } finally {
      isLoading.value = false;
    }
  }
}

class PrimaryOrderDetailScreen extends StatelessWidget {
  const PrimaryOrderDetailScreen({super.key});

  static const Color primaryNavy = Color(0xFF17193F);
  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PrimaryOrderDetailController());

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),

            Expanded(
              child: Obx(() {
                final isLoading = controller.isLoading.value;
                final errorMessage = controller.errorMessage.value;
                final detail = controller.orderDetail.value;

                if (isLoading && detail == null) {
                  return const PrimaryOrderDetailSkeleton();
                }

                if (errorMessage.isNotEmpty && detail == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              size: 40, color: Colors.red),
                          const SizedBox(height: 8),
                          Text(errorMessage,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13)),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => controller.fetchOrderDetail(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final order = controller.orderDetail.value;
                if (order == null) {
                  return const Center(
                      child: Text('Order details could not be loaded.'));
                }

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card
                      _buildHeaderCard(order),
                      const SizedBox(height: 12),

                      // Order Items
                      _buildItemsCard(order),
                      const SizedBox(height: 12),

                      // Order Summary Card
                      _buildSummaryCard(order),
                      const SizedBox(height: 12),

                      // Status History
                      if (order.statusHistory.isNotEmpty) ...[
                        _buildStatusHistoryCard(order),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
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
          const Expanded(
            child: Text(
              'Primary Order Detail',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(PrimaryOrderDetailModel order) {
    return AppHero(
      tag: HeroTags.orderCard(order.orderUuid),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorderColor),
        ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                order.orderNumber.isNotEmpty ? order.orderNumber : 'Primary Order',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: primaryNavy,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryLightBlue,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  (order.status ?? 'SUBMITTED').replaceAll('_', ' '),
                  style: const TextStyle(
                    color: primaryBlue,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text("Distributor: ${order.distributorName}",
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold, color: primaryNavy)),
          Text("Supplier: ${order.supplierName}",
              style: const TextStyle(fontSize: 12.5, color: secondaryTextColor)),
          if (order.orderDate.isNotEmpty)
            Text("Date: ${order.orderDate}",
                style: const TextStyle(fontSize: 12, color: secondaryTextColor)),
          if (order.sapOrderReference != null)
            Text("SAP Order Ref: ${order.sapOrderReference}",
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: primaryBlue)),
          if (order.remarks != null && order.remarks!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text("Remarks: ${order.remarks}",
                style: const TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: primaryNavy)),
          ],
        ],
      ),
    ),
  );
}

  Widget _buildItemsCard(PrimaryOrderDetailModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Order Items (${order.items.length})",
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: primaryNavy),
          ),
          const SizedBox(height: 8),
          ...order.items.map((item) {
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
                        Text(
                          item.productName,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: primaryNavy),
                        ),
                        Text(
                          "Code: ${item.productCode}",
                          style: const TextStyle(
                              fontSize: 11, color: secondaryTextColor),
                        ),
                        if (item.unitPrice != null)
                          Text(
                            "Unit Price: ₹${item.unitPrice!.toStringAsFixed(2)}",
                            style: const TextStyle(
                                fontSize: 11, color: primaryBlue),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "Qty: ${item.orderedQuantity}",
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: primaryNavy),
                      ),
                      if (item.lineTotal != null)
                        Text(
                          "₹${item.lineTotal!.toStringAsFixed(2)}",
                          style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: primaryBlue),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(PrimaryOrderDetailModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        children: [
          _buildSummaryRow("Total Items", "${order.itemCount}"),
          _buildSummaryRow("Total Quantity", "${order.totalQuantity}"),
          if (order.grossAmount != null)
            _buildSummaryRow(
                "Gross Amount", "₹${order.grossAmount!.toStringAsFixed(2)}"),
          if (order.discountAmount != null)
            _buildSummaryRow(
                "Discount", "-₹${order.discountAmount!.toStringAsFixed(2)}"),
          if (order.taxAmount != null)
            _buildSummaryRow(
                "Tax Amount", "₹${order.taxAmount!.toStringAsFixed(2)}"),
          const Divider(height: 16, color: cardBorderColor),
          _buildSummaryRow(
            "Total Amount (incl. Tax)",
            "₹${order.totalAmount.toStringAsFixed(2)}",
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String val, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                fontSize: 12.5,
                color: isBold ? primaryNavy : secondaryTextColor,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              )),
          Text(val,
              style: TextStyle(
                fontSize: 13,
                color: primaryNavy,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              )),
        ],
      ),
    );
  }

  Widget _buildStatusHistoryCard(PrimaryOrderDetailModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Status History",
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: primaryNavy)),
          const SizedBox(height: 8),
          ...order.statusHistory.map((h) {
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: cardBorderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${h.previousStatus ?? 'Start'} ➔ ${h.currentStatus ?? ''}",
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: primaryNavy),
                      ),
                      if (h.changedAt != null)
                        Text(h.changedAt!,
                            style: const TextStyle(
                                fontSize: 10, color: secondaryTextColor)),
                    ],
                  ),
                  if (h.changedBy != null)
                    Text("By: ${h.changedBy}",
                        style: const TextStyle(
                            fontSize: 11, color: secondaryTextColor)),
                  if (h.reason != null && h.reason!.isNotEmpty)
                    Text("Reason: ${h.reason}",
                        style: const TextStyle(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                            color: primaryNavy)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class PrimaryOrderDetailSkeleton extends StatelessWidget {
  const PrimaryOrderDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonBox(width: 140, height: 18),
                  SizedBox(height: 10),
                  SkeletonBox(width: 200, height: 14),
                  SizedBox(height: 6),
                  SkeletonBox(width: 160, height: 12),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE6E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(3, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        SkeletonBox(width: 150, height: 14),
                        SkeletonBox(width: 60, height: 14),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
