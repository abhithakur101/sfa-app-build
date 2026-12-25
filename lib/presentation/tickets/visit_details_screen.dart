import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../domain/entities/outlet.dart';
import '../../data/models/active_visit_response.dart';
import '../../data/models/visit_details_models.dart';
import '../../routes/route_names.dart';
import '../../core/widgets/authenticated_network_image.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/utils/hero_tags.dart';
import '../../core/widgets/app_hero.dart';
import '../explore/widgets/shop_camera_preview_screen.dart';
import '../dashboard/dashboard_viewmodel.dart';
import 'visit_details_viewmodel.dart';

class SuggestedOrderItem {
  final int id;
  final String name;
  final int units;
  final int unitPrice;

  SuggestedOrderItem({
    required this.id,
    required this.name,
    required this.units,
    required this.unitPrice,
  });

  int get totalPrice => units * unitPrice;
}

class VisitDetailsScreen extends StatefulWidget {
  const VisitDetailsScreen({super.key});

  @override
  State<VisitDetailsScreen> createState() => _VisitDetailsScreenState();
}

class _VisitDetailsScreenState extends State<VisitDetailsScreen> {
  int _selectedTab = 0; // 0 = Overview, 1 = Needs
  final Set<int> _addedItemIds = {};

  // Timer for visit duration
  late Timer _timer;
  int _secondsElapsed = 0; // Starts from 0 or calculated elapsed time from checkInTime

  String? _lastSyncedCheckInTime;
  int? _lastSyncedDuration;

  final List<SuggestedOrderItem> _suggestedItems = [
    SuggestedOrderItem(id: 0, name: 'Engine oil 1L', units: 12, unitPrice: 320),
    SuggestedOrderItem(id: 1, name: 'Brake pads set', units: 4, unitPrice: 540),
    SuggestedOrderItem(id: 2, name: 'Air filter', units: 6, unitPrice: 210),
  ];

  // App Theme Blue Color Constants
  static const Color primaryBlue = Color(0xFF555ABC); // Vibrant Primary Theme Blue
  static const Color primaryDarkBlue = Color(0xFF17193F); // Header Dark Blue
  static const Color primaryLightBlue = Color(0xFFEFF6FF); // Light Blue Accent Background
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);

  @override
  void initState() {
    super.initState();
    _initializeTimerFromCheckInTime();
    _startTimer();
  }

  int _calculateElapsedFromCheckInTime(String checkInTimeStr) {
    if (checkInTimeStr.isEmpty) return 0;
    try {
      final trimmed = checkInTimeStr.trim();
      DateTime? checkInDate;

      if (trimmed.endsWith('Z') || trimmed.contains('+') || RegExp(r'-\d{2}:\d{2}$').hasMatch(trimmed)) {
        checkInDate = DateTime.tryParse(trimmed)?.toUtc();
      } else if (trimmed.contains('T')) {
        checkInDate = DateTime.tryParse('${trimmed}Z')?.toUtc();
      } else if (RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}').hasMatch(trimmed)) {
        checkInDate = DateTime.tryParse('${trimmed.replaceAll(' ', 'T')}Z')?.toUtc();
      } else {
        checkInDate = DateTime.tryParse(trimmed)?.toUtc();
      }

      if (checkInDate != null) {
        final nowUtc = DateTime.now().toUtc();
        final diff = nowUtc.difference(checkInDate).inSeconds;
        return diff > 0 ? diff : 0;
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error parsing checkInTime '$checkInTimeStr': $e");
      }
    }
    return 0;
  }

  void _initializeTimerFromCheckInTime() {
    final args = Get.arguments;
    String? checkInTimeStr;
    int? durationSec;

    if (args is Map) {
      if (args['activeVisit'] != null) {
        final active = args['activeVisit'];
        if (active is ActiveVisitInfo) {
          checkInTimeStr = active.checkInTime;
          durationSec = active.durationSeconds;
        } else if (active is Map) {
          checkInTimeStr = active['checkInTime']?.toString();
          durationSec = (active['durationSeconds'] as num?)?.toInt();
        }
      } else {
        if (args['checkInTime'] != null) {
          checkInTimeStr = args['checkInTime'].toString();
        }
        if (args['durationSeconds'] != null) {
          durationSec = (args['durationSeconds'] as num?)?.toInt();
        }
      }
    }

    if (durationSec != null && durationSec > 0) {
      _secondsElapsed = durationSec;
      _lastSyncedDuration = durationSec;
    } else if (checkInTimeStr != null && checkInTimeStr.isNotEmpty) {
      _lastSyncedCheckInTime = checkInTimeStr;
      final elapsed = _calculateElapsedFromCheckInTime(checkInTimeStr);
      if (elapsed > 0) {
        _secondsElapsed = elapsed;
      }
    }
  }

  void _syncTimerFromApiData(VisitDetailsData? apiData) {
    if (apiData == null || apiData.visitDetails == null) return;
    final vd = apiData.visitDetails!;

    final apiCheckInTime = vd.checkInTime;
    final apiDurationSec = vd.durationSeconds;

    if (apiDurationSec != null && apiDurationSec > 0 && apiDurationSec != _lastSyncedDuration) {
      _lastSyncedDuration = apiDurationSec;
      _secondsElapsed = apiDurationSec;
    } else if (apiCheckInTime != null && apiCheckInTime.isNotEmpty && apiCheckInTime != _lastSyncedCheckInTime) {
      _lastSyncedCheckInTime = apiCheckInTime;
      final elapsed = _calculateElapsedFromCheckInTime(apiCheckInTime);
      if (elapsed > 0) {
        _secondsElapsed = elapsed;
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        final viewModel = Get.isRegistered<VisitDetailsViewModel>()
            ? Get.find<VisitDetailsViewModel>()
            : null;
        if (viewModel != null && viewModel.isVisitCompleted.value) {
          timer.cancel();
          return;
        }
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatTimer(int totalSeconds) {
    if (totalSeconds <= 0) return '00:00';
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  int get _calculatedOrderTotal {
    int total = 0;
    for (final item in _suggestedItems) {
      if (_addedItemIds.contains(item.id)) {
        total += item.totalPrice;
      }
    }
    return total;
  }

  String _formatCurrency(int amount) {
    return '₹${NumberFormat('#,##,###', 'en_IN').format(amount)}';
  }

  void _handleBackToHome(BuildContext context) {
    if (Get.isRegistered<DashboardViewModel>()) {
      Get.find<DashboardViewModel>().changeTabIndex(2);
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop('NAVIGATE_TO_HOME');
    } else {
      Get.back(result: 'NAVIGATE_TO_HOME');
    }
  }

  @override
  Widget build(BuildContext context) {
    final VisitDetailsViewModel viewModel = Get.isRegistered<VisitDetailsViewModel>()
        ? Get.find<VisitDetailsViewModel>()
        : Get.put(VisitDetailsViewModel());

    final Outlet? outlet = Get.arguments is Outlet ? Get.arguments as Outlet? : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBackToHome(context);
        }
      },
      child: Obx(() {
        final isLoading = viewModel.isLoading.value;
        final errorMessage = viewModel.errorMessage.value;
        final apiData = viewModel.visitDetailsData.value;
        _syncTimerFromApiData(apiData);
        final cust = apiData?.customerDetails;

        final String firmName = cust?.customerName?.trim().isNotEmpty == true
            ? cust!.customerName!.trim()
            : (outlet?.firmName.trim().isNotEmpty == true
                ? outlet!.firmName.trim()
                : (outlet != null && '${outlet.firstName} ${outlet.lastName}'.trim().isNotEmpty
                    ? '${outlet.firstName} ${outlet.lastName}'.trim()
                    : 'Not Available'));

        final String addressStr = cust?.address?.trim().isNotEmpty == true
            ? cust!.address!.trim()
            : (outlet?.area?.trim().isNotEmpty == true
                ? outlet!.area!.trim()
                : (outlet != null && outlet.city.trim().isNotEmpty
                    ? outlet.city.trim()
                    : 'Not Available'));

        final String codeStr = cust?.customerCode?.trim().isNotEmpty == true
            ? cust!.customerCode!.trim()
            : (outlet?.mobileNumber.trim().isNotEmpty == true && outlet!.mobileNumber.trim() != 'Not Available'
                ? outlet.mobileNumber.trim()
                : (outlet?.id?.trim().isNotEmpty == true
                    ? outlet!.id!.trim()
                    : 'Not Available'));

        final String displayNameWithCode = (codeStr.isNotEmpty && codeStr != 'Not Available')
            ? '$firmName ($codeStr)'
            : firmName;

        final String subDetails = addressStr;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F3F9),
          body: SafeArea(
            child: Column(
              children: [
                // 1. Top Screen Header Bar
                _buildTopHeader(context),

              if (isLoading)
                const LinearProgressIndicator(
                  minHeight: 3,
                  backgroundColor: Color(0xFFEFF6FF),
                  valueColor: AlwaysStoppedAnimation<Color>(primaryBlue),
                ),

              // 2. Main Body Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: isLoading && apiData == null
                      ? const VisitDetailsSkeleton()
                      : errorMessage != null && apiData == null
                      ? Center(
                          child: Container(
                            padding: const EdgeInsets.all(20),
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
                                  viewModel.errorMessage.value!,
                                  style: const TextStyle(fontSize: 13, color: secondaryTextColor),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () => viewModel.retry(),
                                  icon: const Icon(Icons.refresh_rounded, size: 18),
                                  label: const Text('Retry'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryBlue,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            // Outlet Info Card
                            _buildOutletHeaderCard(displayNameWithCode, subDetails, cust?.shopPhotoUrl, outlet?.id),
                            const SizedBox(height: 10),

                            // Segmented Tab Switcher (Overview vs Needs)
                            _buildTabSwitcher(),
                            const SizedBox(height: 10),

                            // Tab Content
                            Expanded(
                              child: SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _selectedTab == 0
                                      ? _buildOverviewTab(outlet, viewModel, codeStr)
                                      : _buildNeedsTab(outlet, viewModel, codeStr),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              // 3. Bottom Action Footer Bar
              _buildBottomFooterBar(outlet, viewModel),
            ],
          ),
        ),
      );
    }));
  }

  // --- 1. Top Screen Header Bar ---
  Widget _buildTopHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryDarkBlue, primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          InkWell(
            onTap: () => _handleBackToHome(context),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              'Visit in progress',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: primaryLightBlue,
              borderRadius: BorderRadius.circular(99),
            ),
            child: const Text(
              '● Live',
              style: TextStyle(
                color: primaryBlue,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Outlet Header Card ---
  Widget _buildOutletHeaderCard(String firmName, String subDetails, [String? shopPhotoUrl, String? outletId]) {
    final String validId = outletId ?? '';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorderColor),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(106, 63, 214, 0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          AppHero(
            tag: HeroTags.outletAvatar(validId),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [primaryDarkBlue, primaryBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: (shopPhotoUrl != null && shopPhotoUrl.isNotEmpty)
                    ? AuthenticatedNetworkImage(
                        imageUrl: shopPhotoUrl,
                        width: 42,
                        height: 42,
                        fit: BoxFit.cover,
                        errorWidget: const Icon(
                          Icons.storefront_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                      )
                    : const Icon(
                        Icons.storefront_outlined,
                        color: Colors.white,
                        size: 22,
                      ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppHero(
                  tag: HeroTags.outletName(validId),
                  child: Text(
                    firmName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: primaryDarkBlue,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subDetails,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: secondaryTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatTimer(_secondsElapsed),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryBlue,
                ),
              ),
              const Text(
                'min on visit',
                style: TextStyle(
                  fontSize: 11,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 3. Segmented Tab Switcher ---
  Widget _buildTabSwitcher() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedTab = 0),
              borderRadius: BorderRadius.circular(9),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: _selectedTab == 0 ? primaryDarkBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: _selectedTab == 0
                      ? const Border(bottom: BorderSide(color: primaryBlue, width: 3))
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: _selectedTab == 0 ? FontWeight.bold : FontWeight.w600,
                    color: _selectedTab == 0 ? Colors.white : secondaryTextColor,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedTab = 1),
              borderRadius: BorderRadius.circular(9),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: _selectedTab == 1 ? primaryDarkBlue : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: _selectedTab == 1
                      ? const Border(bottom: BorderSide(color: primaryBlue, width: 3))
                      : null,
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Needs',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: _selectedTab == 1 ? FontWeight.bold : FontWeight.w600,
                        color: _selectedTab == 1 ? Colors.white : secondaryTextColor,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: primaryBlue,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        '4',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 0: OVERVIEW TAB CONTENT ---
  Widget _buildOverviewTab(Outlet? outlet, [VisitDetailsViewModel? viewModel, String codeStr = 'Not Available']) {
    final apiData = viewModel?.visitDetailsData.value;
    final customer = apiData?.customerDetails;
    final sales = apiData?.salesSummary;
    final lastVisit = apiData?.lastVisit;
    final financial = apiData?.financialSummary;

    // Avg L3M
    String avgL3m = 'Not Available';
    if (sales?.avgL3mMonthlyValue != null) {
      final val = num.tryParse(sales!.avgL3mMonthlyValue.toString());
      if (val != null) avgL3m = '₹${NumberFormat('#,##,###', 'en_IN').format(val)}';
    }

    // MTD
    String mtd = 'Not Available';
    if (sales?.mtdValue != null) {
      final val = num.tryParse(sales!.mtdValue.toString());
      if (val != null) mtd = '₹${NumberFormat('#,##,###', 'en_IN').format(val)}';
    }

    // Class
    String custClass = 'Not Available';
    if (customer?.customerClass != null && customer!.customerClass!.trim().isNotEmpty) {
      custClass = customer.customerClass!.trim();
    }

    // Retailer type pill
    String retailerType = 'Not Available';
    if (customer?.customerTypeName != null && customer!.customerTypeName!.trim().isNotEmpty) {
      retailerType = customer.customerTypeName!.trim();
    } else if (outlet != null && outlet.customerType.trim().isNotEmpty) {
      retailerType = outlet.customerType.trim();
    }

    // Outlet type
    String outletType = 'Not Available';
    if (customer?.channel != null && customer!.channel!.trim().isNotEmpty) {
      outletType = customer.channel!.trim();
    }

    // Last order
    String lastOrderStr = 'Not Available';
    if (sales?.lastOrder != null) {
      final rawDate = sales!.lastOrder!['date']?.toString() ?? sales.lastOrder!['created_at']?.toString();
      final rawVal = sales.lastOrder!['value'] ?? sales.lastOrder!['amount'];
      String? formattedVal;
      if (rawVal != null) {
        final numVal = num.tryParse(rawVal.toString());
        if (numVal != null) {
          formattedVal = '₹${NumberFormat('#,##,###', 'en_IN').format(numVal)}';
        } else if (rawVal.toString().trim().isNotEmpty) {
          formattedVal = rawVal.toString().trim();
        }
      }
      if (rawDate != null && rawDate.trim().isNotEmpty && formattedVal != null) {
        lastOrderStr = '${rawDate.trim()} · $formattedVal';
      } else if (rawDate != null && rawDate.trim().isNotEmpty) {
        lastOrderStr = rawDate.trim();
      } else if (formattedVal != null) {
        lastOrderStr = formattedVal;
      }
    }

    // Pending collection
    String pendingCollection = 'Not Available';
    if (financial?.outstanding != null) {
      final val = num.tryParse(financial!.outstanding.toString());
      if (val != null) pendingCollection = '₹${NumberFormat('#,##,###', 'en_IN').format(val)}';
    }

    // Open scheme
    String openScheme = 'Not Available';

    // Last visit
    String lastVisitDate = 'Not Available';
    if (lastVisit?.date != null && lastVisit!.date!.trim().isNotEmpty) {
      final date = lastVisit.date!.trim();
      final exec = (lastVisit.executiveName != null && lastVisit.executiveName!.trim().isNotEmpty)
          ? ' · by ${lastVisit.executiveName!.trim()}'
          : '';
      lastVisitDate = '$date$exec';
    }

    String lastVisitOutcome = 'Not Available';
    if (lastVisit?.outcome != null && lastVisit!.outcome!.trim().isNotEmpty) {
      lastVisitOutcome = lastVisit.outcome!.trim();
    }

    String lastVisitNote = 'Not Available';
    if (lastVisit?.note != null && lastVisit!.note!.trim().isNotEmpty) {
      lastVisitNote = lastVisit.note!.trim();
    }

    String lastVisitBadge = 'Not Available';
    if (lastVisit?.outcome != null && lastVisit!.outcome!.trim().isNotEmpty) {
      lastVisitBadge = lastVisit.outcome!.trim();
    } else if (lastVisit?.date != null && lastVisit!.date!.trim().isNotEmpty) {
      lastVisitBadge = 'Visited';
    }

    return Column(
      children: [
        // 3 Top Stats Cards
        Row(
          children: [
            Expanded(child: _buildMetricCard('Avg L3M', avgL3m)),
            const SizedBox(width: 8),
            Expanded(child: _buildMetricCard('MTD', mtd)),
            const SizedBox(width: 8),
            Expanded(child: _buildMetricCard('Class', custClass)),
          ],
        ),
        const SizedBox(height: 10),

        // Retailer Info Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 16,
                    decoration: BoxDecoration(
                      color: primaryBlue,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Retailer info',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                    ),
                  ),
                  _buildPillBadge(
                    retailerType,
                    color: primaryBlue,
                    bg: primaryLightBlue,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _buildInfoRow('Customer code', codeStr),
              _buildInfoRow('Outlet type', outletType),
              _buildInfoRow('Last order', lastOrderStr),
              _buildInfoRow('Pending collection', pendingCollection),
              _buildInfoRow('Open scheme', openScheme, isLast: true),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Last Visit Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 16,
                    decoration: BoxDecoration(
                      color: primaryBlue,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Last visit',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                    ),
                  ),
                  _buildPillBadge(
                    lastVisitBadge,
                    color: const Color(0xFF15774A),
                    bg: const Color(0xFFDFF4E9),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _buildInfoRow('Date', lastVisitDate),
              _buildInfoRow('Outcome', lastVisitOutcome),
              _buildInfoRow('Note', lastVisitNote, isLast: true),
            ],
          ),
        ),
      ],
    );
  }

  // --- TAB 1: NEEDS TAB CONTENT (DHRUVA AI) ---
  Widget _buildNeedsTab(Outlet? outlet, [VisitDetailsViewModel? viewModel, String codeStr = 'Not Available']) {
    final apiData = viewModel?.visitDetailsData.value;
    final customer = apiData?.customerDetails;
    String retailerType = 'Not Available';
    if (customer?.customerTypeName != null && customer!.customerTypeName!.trim().isNotEmpty) {
      retailerType = customer.customerTypeName!.trim();
    } else if (outlet != null && outlet.customerType.trim().isNotEmpty) {
      retailerType = outlet.customerType.trim();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Customer Code Info Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cardBorderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primaryLightBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.badge_outlined,
                  color: primaryBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Customer Code',
                      style: TextStyle(
                        fontSize: 11,
                        color: secondaryTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      codeStr,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _buildPillBadge(
                retailerType,
                color: primaryBlue,
                bg: primaryLightBlue,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Dhruva AI Banner (Interactive)
        InkWell(
          onTap: () {
            Get.bottomSheet(
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.auto_awesome_rounded, color: primaryBlue, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'Dhruva AI Insights',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primaryDarkBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Dhruva AI analyzes 3 months of customer ordering history, stock movement, and scheme eligibility to predict today\'s key actions.',
                      style: TextStyle(fontSize: 14, color: secondaryTextColor, height: 1.4),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () => Get.back(),
                        style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
                        child: const Text('Got it', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: primaryLightBlue,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFB4C3E3)),
            ),
            child: Row(
              children: const [
                Icon(Icons.auto_awesome_rounded, color: primaryBlue, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Dhruva AI · what this customer needs today',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: primaryDarkBlue,
                    ),
                  ),
                ),
                Icon(Icons.info_outline_rounded, size: 16, color: primaryBlue),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 4 AI Need Cards with interactive actions
        _buildNeedCard(
          icon: Icons.sync_rounded,
          title: 'Reorder due',
          text: 'Last order 24 days ago; usual cycle is 21 days.',
          bg: primaryLightBlue,
          fg: primaryBlue,
          onTap: () {
            setState(() {
              _addedItemIds.add(0); // Engine oil 1L
              _addedItemIds.add(1); // Brake pads set
            });
            Get.snackbar('Reorder Items Selected', 'Engine oil & Brake pads added to suggested order.');
          },
        ),
        const SizedBox(height: 8),
        _buildNeedCard(
          icon: Icons.inventory_2_outlined,
          title: 'Likely low on stock',
          text: 'Engine oil and brake pads sell fast here.',
          bg: primaryLightBlue,
          fg: primaryBlue,
          onTap: () {
            Get.toNamed(RoutesName.stock_audit_view, arguments: outlet);
          },
        ),
        const SizedBox(height: 8),
        _buildNeedCard(
          icon: Icons.card_giftcard_outlined,
          title: 'Scheme close to unlocking',
          text: 'Add 3 more cartons to get Buy 10 get 1.',
          bg: const Color(0xFFDFF4E9),
          fg: const Color(0xFF15774A),
          onTap: () {
            Get.toNamed(RoutesName.scheme_claims_view, arguments: outlet);
          },
        ),
        const SizedBox(height: 8),
        _buildNeedCard(
          icon: Icons.warning_amber_rounded,
          title: 'Missed this month',
          text: 'Air filter was bought 3 of the last 3 months but not in Oct.',
          bg: const Color(0xFFFBE3E3),
          fg: const Color(0xFFB42F2F),
          onTap: () {
            setState(() {
              _addedItemIds.add(2); // Air filter
            });
            Get.snackbar('Item Selected', 'Air filter added to suggested order.');
          },
        ),

        const SizedBox(height: 14),
        const Text(
          'Suggested order',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: primaryDarkBlue,
          ),
        ),
        const SizedBox(height: 8),

        // Suggested Order List Items
        ..._suggestedItems.map((item) => _buildSuggestedOrderRow(item)),

        const SizedBox(height: 8),
        // Order Total Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cardBorderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Order total',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: primaryDarkBlue,
                ),
              ),
              Text(
                _formatCurrency(_calculatedOrderTotal),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: primaryBlue,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- 4. Bottom Action Footer Bar ---
  Widget _buildBottomFooterBar(Outlet? outlet, VisitDetailsViewModel viewModel) {
    final hasCart = _addedItemIds.isNotEmpty;

    final detailsData = viewModel.visitDetailsData.value;
    final isMechanic = detailsData?.effectiveCustomerTypeCode == 'MECHANIC' ||
        outlet?.customerTypeCode == 'MECHANIC';

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: cardBorderColor)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Quick Action Buttons Grid
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Order',
                  icon: Icons.shopping_cart_outlined,
                  bg: primaryLightBlue,
                  fg: primaryBlue,
                  hasBadge: hasCart,
                  onTap: () => _handleOrderAction(context, outlet, viewModel),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _buildQuickActionButton(
                  label: isMechanic ? 'Scan' : 'Collect',
                  icon: isMechanic
                      ? Icons.qr_code_scanner_rounded
                      : Icons.credit_card_outlined,
                  bg: const Color(0xFFDFF4E9),
                  fg: const Color(0xFF15774A),
                  onTap: () => isMechanic
                      ? Get.toNamed(RoutesName.mechanic_coupon_scanner_view,
                          arguments: outlet)
                      : Get.toNamed(RoutesName.collect_payment_view,
                          arguments: outlet),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Stock',
                  icon: Icons.inventory_2_outlined,
                  bg: primaryLightBlue,
                  fg: primaryBlue,
                  onTap: () =>
                      Get.toNamed(RoutesName.stock_audit_view, arguments: outlet),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Scheme',
                  icon: Icons.card_giftcard_outlined,
                  bg: primaryLightBlue,
                  fg: primaryBlue,
                  onTap: () =>
                      Get.toNamed(RoutesName.scheme_claims_view, arguments: outlet),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: _buildQuickActionButton(
                  label: 'Notes',
                  icon: Icons.description_outlined,
                  bg: primaryLightBlue,
                  fg: primaryBlue,
                  onTap: () =>
                      Get.toNamed(RoutesName.visit_note_view, arguments: outlet),
                ),
              ),
              if (!isMechanic) ...[
                const SizedBox(width: 5),
                Expanded(
                  child: _buildQuickActionButton(
                    label: 'Display',
                    icon: Icons.photo_camera_outlined,
                    bg: const Color(0xFFDFF4E9),
                    fg: const Color(0xFF15774A),
                    onTap: () => Get.toNamed(RoutesName.display_photos_view,
                        arguments: outlet),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),

          // Dynamic Check-Out Button or Visit Completed Banner
          Obx(() {
            final isCompleted = viewModel.isVisitCompleted.value ||
                viewModel.visitDetailsData.value?.visitDetails?.status?.toUpperCase() == 'COMPLETED';

            if (isCompleted) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFDFF4E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFB8E6CE)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_rounded, color: Color(0xFF15774A), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Visit Completed',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF15774A),
                      ),
                    ),
                  ],
                ),
              );
            }

            return SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => _openCheckOutBottomSheet(viewModel, outlet),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Check out',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _openCheckOutBottomSheet(VisitDetailsViewModel viewModel, Outlet? outlet) {
    final notesController = TextEditingController();
    final RxList<String> selectedPhotos = <String>[].obs;
    final RxnString locationStatus = RxnString('Fetching GPS location...');
    final RxBool isFetchingLocation = false.obs;

    Future<void> fetchLocation() async {
      isFetchingLocation.value = true;
      locationStatus.value = 'Acquiring high-accuracy GPS...';
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          locationStatus.value = 'GPS is disabled. Please enable location.';
          isFetchingLocation.value = false;
          return;
        }

        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            locationStatus.value = 'Location permission denied.';
            isFetchingLocation.value = false;
            return;
          }
        }

        if (permission == LocationPermission.deniedForever) {
          locationStatus.value = 'Location permission permanently denied.';
          isFetchingLocation.value = false;
          return;
        }

        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 12),
          ),
        );

        if (pos.accuracy > 50.0) {
          locationStatus.value =
              'Lat: ${pos.latitude.toStringAsFixed(5)}, Lng: ${pos.longitude.toStringAsFixed(5)} (Accuracy low: ±${pos.accuracy.toStringAsFixed(1)}m. Needs <=50m)';
        } else {
          locationStatus.value =
              'Lat: ${pos.latitude.toStringAsFixed(5)}, Lng: ${pos.longitude.toStringAsFixed(5)} (±${pos.accuracy.toStringAsFixed(1)}m ✓)';
        }
      } catch (e) {
        locationStatus.value = 'Error fetching GPS: ${e.toString()}';
      } finally {
        isFetchingLocation.value = false;
      }
    }

    // Auto-fetch location on open
    fetchLocation();

    // Photo Capture helper
    Future<void> pickOrCapturePhoto(String source) async {
      if (selectedPhotos.length >= 3) {
        Get.snackbar(
          'Photo Limit Reached',
          'Maximum 3 photos allowed for check-out.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade800,
          colorText: Colors.white,
        );
        return;
      }

      String? photoPath;

      if (source == 'CAMERA') {
        var status = await Permission.camera.status;
        if (status.isDenied) {
          status = await Permission.camera.request();
        }
        if (status.isGranted) {
          photoPath = await Get.to(() => const ShopCameraPreviewScreen());
        } else {
          Get.snackbar('Permission Denied', 'Camera permission is required to capture photos.');
          return;
        }
      } else {
        final files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['jpg', 'jpeg', 'png'],
        );
        if (files.isNotEmpty) {
          photoPath = files.first.path;
        }
      }

      if (photoPath != null && photoPath.isNotEmpty) {
        final file = File(photoPath);
        if (!file.existsSync()) {
          Get.snackbar('Invalid File', 'Captured file does not exist.');
          return;
        }

        // Validate File Extension (.jpg, .jpeg, .png)
        final ext = photoPath.split('.').last.toLowerCase();
        if (ext != 'jpg' && ext != 'jpeg' && ext != 'png') {
          Get.snackbar('Unsupported Format', 'Please select JPEG or PNG images only.');
          return;
        }

        // Validate File Size (<= 5 MB)
        final bytes = await file.length();
        if (bytes > 5 * 1024 * 1024) {
          Get.snackbar(
            'File Too Large',
            'Image size (${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB) exceeds 5 MB limit.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade800,
            colorText: Colors.white,
          );
          return;
        }

        selectedPhotos.add(photoPath);
      }
    }

    Get.bottomSheet(
      isScrollControlled: true,
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.88),
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Complete Visit Check-Out',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryDarkBlue,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Capture photos and location to finish visit',
                        style: TextStyle(fontSize: 12, color: secondaryTextColor),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: secondaryTextColor),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 1. GPS Location Card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryLightBlue,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFB4C3E3)),
                ),
                child: Obx(() => Row(
                  children: [
                    const Icon(Icons.my_location_rounded, color: primaryBlue, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'GPS Location',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: primaryDarkBlue),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            locationStatus.value ?? 'Location unavailable',
                            style: const TextStyle(fontSize: 11.5, color: primaryDarkBlue),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: isFetchingLocation.value
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: primaryBlue))
                          : const Icon(Icons.refresh_rounded, color: primaryBlue, size: 20),
                      onPressed: isFetchingLocation.value ? null : () => fetchLocation(),
                    ),
                  ],
                )),
              ),
              const SizedBox(height: 16),

              // 2. Photos Section (1 to 3 images required)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Visit Photos * (1 to 3 required)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryDarkBlue,
                    ),
                  ),
                  Obx(() => Text(
                    '${selectedPhotos.length} / 3',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: selectedPhotos.isEmpty ? Colors.red : primaryBlue,
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 10),

              // Photos Grid / Row
              Obx(() => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    ...List.generate(selectedPhotos.length, (index) {
                      final photoPath = selectedPhotos[index];
                      return Stack(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: cardBorderColor),
                              image: DecorationImage(
                                image: FileImage(File(photoPath)),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 2,
                            right: 12,
                            child: InkWell(
                              onTap: () => selectedPhotos.removeAt(index),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: Color(0xB3000000),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),

                    if (selectedPhotos.length < 3)
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: cardBorderColor, style: BorderStyle.solid),
                        ),
                        child: InkWell(
                          onTap: () {
                            Get.bottomSheet(
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                ),
                                 child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.camera_alt_outlined, color: primaryBlue),
                                      title: const Text('Capture with Camera', style: TextStyle(fontWeight: FontWeight.bold)),
                                      onTap: () {
                                        Get.back();
                                        pickOrCapturePhoto('CAMERA');
                                      },
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.photo_library_outlined, color: primaryBlue),
                                      title: const Text('Pick from Gallery', style: TextStyle(fontWeight: FontWeight.bold)),
                                      onTap: () {
                                        Get.back();
                                        pickOrCapturePhoto('GALLERY');
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined, color: primaryBlue, size: 24),
                              SizedBox(height: 4),
                              Text('Add Photo', style: TextStyle(fontSize: 10, color: secondaryTextColor, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              )),
              const SizedBox(height: 16),

              // 3. Optional Notes Field (Max 500 chars)
              const Text(
                'Visit Notes (Optional, max 500 chars)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: primaryDarkBlue,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesController,
                maxLength: 500,
                maxLines: 3,
                style: const TextStyle(fontSize: 13, color: primaryDarkBlue),
                decoration: InputDecoration(
                  hintText: 'Enter any discussion notes, stock observations, or follow-up items...',
                  hintStyle: const TextStyle(fontSize: 12, color: secondaryTextColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: cardBorderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: cardBorderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primaryBlue, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 10),

              // Error display if any
              Obx(() => viewModel.checkOutError.value != null
                  ? Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBE3E3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded, color: Color(0xFFB42F2F), size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              viewModel.checkOutError.value!,
                              style: const TextStyle(fontSize: 12, color: Color(0xFFB42F2F)),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink()),

              // Submit Button
              Obx(() => SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: viewModel.isCheckingOut.value
                      ? null
                      : () async {
                          if (selectedPhotos.isEmpty) {
                            Get.snackbar(
                              'Photo Required',
                              'Please select or capture at least 1 visit photo.',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.red.shade800,
                              colorText: Colors.white,
                            );
                            return;
                          }

                          if (selectedPhotos.length > 3) {
                            Get.snackbar(
                              'Maximum 3 Photos',
                              'Maximum 3 photos allowed.',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.red.shade800,
                              colorText: Colors.white,
                            );
                            return;
                          }

                          final success = await viewModel.performCheckOut(
                            photoPaths: selectedPhotos.toList(),
                            notes: notesController.text,
                          );

                          if (success) {
                            Get.back(); // close bottom sheet
                            _showVisitCompletedDialog(viewModel);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: primaryBlue.withValues(alpha: 0.6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: viewModel.isCheckingOut.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text(
                          'Submit Check-Out',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

  void _showVisitCompletedDialog(VisitDetailsViewModel viewModel) {
    final data = viewModel.checkOutResponse.value;
    final checkOutTime = data?.formattedLocalCheckOutTime ?? DateFormat('hh:mm a').format(DateTime.now());
    final duration = data?.formattedDuration ?? '0 secs';

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFDFF4E9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: Color(0xFF15774A), size: 40),
              ),
              const SizedBox(height: 14),
              const Text(
                'Visit Completed!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryDarkBlue),
              ),
              const SizedBox(height: 4),
              const Text(
                'Your customer visit has been successfully checked out and recorded.',
                style: TextStyle(fontSize: 12.5, color: secondaryTextColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),

              // Summary Info Container
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cardBorderColor),
                ),
                child: Column(
                  children: [
                    _buildInfoRow('Check-Out Time', checkOutTime),
                    _buildInfoRow('Visit Duration', duration),
                    _buildInfoRow('Status', 'COMPLETED', isLast: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Get.back(); // close dialog
                    if (Get.isRegistered<DashboardViewModel>()) {
                      Get.find<DashboardViewModel>().changeTabIndex(2);
                    }
                    if (Get.currentRoute == RoutesName.visit_details_view) {
                      Get.back(result: 'CHECK_OUT_SUCCESS');
                    }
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

  void _handleOrderAction(
      BuildContext context, Outlet? outlet, VisitDetailsViewModel viewModel) {
    final detailsData = viewModel.visitDetailsData.value;
    final isDistributor = detailsData?.isDistributorVisit == true ||
        outlet?.customerTypeCode == 'DISTRIBUTOR';
    final isMechanic = detailsData?.effectiveCustomerTypeCode == 'MECHANIC' ||
        outlet?.customerTypeCode == 'MECHANIC';

    if (isDistributor) {
      final distUuid = (detailsData?.effectivePartyUuid.isNotEmpty == true)
          ? detailsData!.effectivePartyUuid
          : (outlet?.id ?? '');
      final distName =
          detailsData?.partyName ?? outlet?.firmName ?? 'Distributor';

      Get.toNamed(
        RoutesName.take_primary_order_view,
        arguments: {
          'distributorUuid': distUuid,
          'distributorName': distName,
        },
      );
    } else if (isMechanic) {
      Get.snackbar(
        'Mechanic Visit',
        'Mechanic visits use coupon scanning for rewards. Order taking is not applicable.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFEF3C7),
        colorText: const Color(0xFFB45309),
      );
    } else {
      // Pass the visit UUID only while this visit is IN_PROGRESS, the UUID
      // came from the server's visit details, and the customer is known.
      final visitInfo = detailsData?.visitDetails;
      final visitUuid = visitInfo?.visitUuid?.trim() ?? '';
      final visitCustomerUuid =
          detailsData?.customerDetails?.customerUuid?.trim() ?? '';
      final inProgress = (visitInfo?.status ?? '').toUpperCase() == 'IN_PROGRESS' &&
          !viewModel.isVisitCompleted.value;
      if (inProgress && visitUuid.isNotEmpty && visitCustomerUuid.isNotEmpty) {
        Get.toNamed(
          RoutesName.order_view,
          arguments: {
            'outlet': outlet,
            'customerUuid': visitCustomerUuid,
            'visitUuid': visitUuid,
            'visitCustomerUuid': visitCustomerUuid,
          },
        );
      } else {
        Get.toNamed(RoutesName.order_view, arguments: outlet);
      }
    }
  }

  // --- Helper Widget Builders ---
  Widget _buildMetricCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: secondaryTextColor),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: !isLast
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: cardBorderColor, style: BorderStyle.solid, width: 1),
              ),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: secondaryTextColor),
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: primaryDarkBlue,
              ),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillBadge(String label, {required Color color, required Color bg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildNeedCard({
    required IconData icon,
    required String title,
    required String text,
    required Color bg,
    required Color fg,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: fg, size: 21),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: primaryDarkBlue,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        text,
                        style: const TextStyle(
                          fontSize: 12,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: secondaryTextColor.withValues(alpha: 0.6),
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestedOrderRow(SuggestedOrderItem item) {
    final isAdded = _addedItemIds.contains(item.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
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
                  item.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: primaryDarkBlue,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.units} units × ${_formatCurrency(item.unitPrice)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {
              setState(() {
                if (isAdded) {
                  _addedItemIds.remove(item.id);
                } else {
                  _addedItemIds.add(item.id);
                }
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              constraints: const BoxConstraints(minHeight: 40),
              decoration: BoxDecoration(
                color: isAdded ? Colors.white : primaryBlue,
                borderRadius: BorderRadius.circular(12),
                border: isAdded ? Border.all(color: primaryBlue, width: 1.5) : null,
              ),
              child: Text(
                isAdded ? '✓ Added' : 'Add',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isAdded ? primaryBlue : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required String label,
    required IconData icon,
    required Color bg,
    required Color fg,
    required VoidCallback onTap,
    bool hasBadge = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F5FA),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: fg, size: 21),
                ),
                if (hasBadge)
                  const Positioned(
                    top: -3,
                    right: -4,
                    child: Text(
                      '✓',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: primaryBlue,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: primaryDarkBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VisitDetailsSkeleton extends StatelessWidget {
  const VisitDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Top Customer Banner Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E3F0)),
              ),
              child: Row(
                children: [
                  const SkeletonBox(width: 48, height: 48, borderRadius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        SkeletonBox(width: 180, height: 16),
                        SizedBox(height: 6),
                        SkeletonBox(width: 110, height: 12),
                        SizedBox(height: 6),
                        SkeletonBox(width: 140, height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Action Grid
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.4,
              children: List.generate(6, (index) {
                return const SkeletonBox(borderRadius: 14);
              }),
            ),
            const SizedBox(height: 14),

            // History & Orders Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E3F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  SkeletonBox(width: 120, height: 16),
                  SizedBox(height: 12),
                  SkeletonBox(height: 40, borderRadius: 10),
                  SizedBox(height: 10),
                  SkeletonBox(height: 40, borderRadius: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
