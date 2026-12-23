import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/hero_tags.dart';
import '../../core/widgets/app_hero.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../data/models/primary_order_models.dart';
import '../../domain/repositories/primary_order_repository.dart';
import '../../routes/route_names.dart';

class PrimaryOrderListController extends GetxController {
  PrimaryOrderRepository get _repository => Get.find<PrimaryOrderRepository>();

  final orders = <PrimaryOrderSummaryModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isError = false.obs;
  final errorMessage = ''.obs;

  int page = 0;
  final int size = 20;
  bool hasMore = true;

  @override
  void onInit() {
    super.onInit();
    fetchOrders(refresh: true);
  }

  Future<void> fetchOrders({bool refresh = false}) async {
    if (refresh) {
      page = 0;
      hasMore = true;
      isLoading.value = true;
      isError.value = false;
      errorMessage.value = '';
    } else {
      if (!hasMore || isLoadingMore.value || isLoading.value) return;
      isLoadingMore.value = true;
    }

    try {
      final listData = await _repository.getPrimaryOrders(page: page, size: size);

      if (refresh) {
        orders.assignAll(listData.content);
      } else {
        orders.addAll(listData.content);
      }

      hasMore = (page + 1 < listData.totalPages) && (listData.content.length >= size);
      if (hasMore) page++;
    } catch (e) {
      isError.value = true;
      String msg = e.toString();
      if (msg.startsWith("Exception: ")) msg = msg.substring(11);
      errorMessage.value = msg;
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }
}

class PrimaryOrderListScreen extends StatelessWidget {
  const PrimaryOrderListScreen({super.key});

  static const Color primaryNavy = Color(0xFF17193F);
  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PrimaryOrderListController());

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
            _buildTopHeader(),

            // List
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const PrimaryOrderSkeletonList();
                }

                if (controller.isError.value && controller.orders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            size: 40, color: Colors.red),
                        const SizedBox(height: 8),
                        Text(controller.errorMessage.value,
                            style: const TextStyle(fontSize: 13)),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => controller.fetchOrders(refresh: true),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (controller.orders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.inventory_outlined,
                            size: 44, color: secondaryTextColor),
                        SizedBox(height: 10),
                        Text('No Primary Orders Found',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryNavy)),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => controller.fetchOrders(refresh: true),
                  color: primaryBlue,
                  child: ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics()),
                    itemCount: controller.orders.length +
                        (controller.isLoadingMore.value ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == controller.orders.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: AppShimmer(
                            child: SkeletonBox(height: 80, borderRadius: 14),
                          ),
                        );
                      }
                      final order = controller.orders[index];
                      return _buildOrderCard(context, order);
                    },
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Primary Orders',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16.5,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Distributor order records',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, PrimaryOrderSummaryModel order) {
    final statusColor = _getStatusColor(order.status);
    final statusBg = _getStatusBg(order.status);

    return AppHero(
      tag: HeroTags.orderCard(order.orderUuid),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorderColor),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(20, 22, 58, 0.04),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          onTap: () => Get.toNamed(
            RoutesName.primary_order_detail_view,
            arguments: order.orderUuid,
          ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.orderNumber.isNotEmpty ? order.orderNumber : 'Order',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: primaryNavy,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      order.status.replaceAll('_', ' '),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                "Distributor: ${order.distributorName}",
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w600, color: primaryNavy),
              ),
              Text(
                "Supplier: ${order.supplierName}",
                style: const TextStyle(fontSize: 12, color: secondaryTextColor),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: cardBorderColor),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Items: ${order.itemCount} | Qty: ${order.totalQuantity}",
                    style: const TextStyle(fontSize: 11.5, color: secondaryTextColor),
                  ),
                  if (order.totalAmount > 0)
                    Text(
                      "₹${order.totalAmount.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryNavy,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'SUBMITTED':
      case 'CONFIRMED':
      case 'SYNCED':
        return const Color(0xFF15803D);
      case 'CANCELLED':
      case 'REJECTED':
        return const Color(0xFFB91C1C);
      case 'UNDER_PROCESSING':
      case 'PARTIALLY_FULFILLED':
        return const Color(0xFFB45309);
      default:
        return primaryBlue;
    }
  }

  Color _getStatusBg(String status) {
    switch (status.toUpperCase()) {
      case 'SUBMITTED':
      case 'CONFIRMED':
      case 'SYNCED':
        return const Color(0xFFDCFCE7);
      case 'CANCELLED':
      case 'REJECTED':
        return const Color(0xFFFEE2E2);
      case 'UNDER_PROCESSING':
      case 'PARTIALLY_FULFILLED':
        return const Color(0xFFFEF3C7);
      default:
        return primaryLightBlue;
    }
  }
}

class PrimaryOrderSkeletonList extends StatelessWidget {
  const PrimaryOrderSkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE6E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    SkeletonBox(width: 110, height: 16),
                    SkeletonBox(width: 70, height: 20, borderRadius: 50),
                  ],
                ),
                const SizedBox(height: 8),
                const SkeletonBox(width: 180, height: 14),
                const SizedBox(height: 4),
                const SkeletonBox(width: 130, height: 12),
                const SizedBox(height: 8),
                const SkeletonBox(height: 1),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    SkeletonBox(width: 120, height: 12),
                    SkeletonBox(width: 80, height: 16),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
