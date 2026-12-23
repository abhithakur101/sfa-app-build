import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/app_haptics.dart';
import '../../../core/utils/hero_tags.dart';
import '../../../core/widgets/app_hero.dart';
import '../../../core/widgets/app_scale_button.dart';
import '../../../domain/entities/outlet.dart';
import '../../../routes/route_names.dart';

class TicketCard extends StatefulWidget {
  final Outlet outlet;
  final VoidCallback? onCheckIn;

  const TicketCard({
    super.key,
    required this.outlet,
    this.onCheckIn,
  });

  @override
  State<TicketCard> createState() => _TicketCardState();
}

class _TicketCardState extends State<TicketCard> {
  bool _isExpanded = false;

  // Color palette matching Add Outlet theme & prototype redesign
  static const Color brandColor = Color(0xFF555ABC);
  static const Color deepNavy = Color(0xFF1B1D48);
  static const Color inkColor = Color(0xFF171A40);
  static const Color mutedColor = Color(0xFF62668A);
  static const Color lineColor = Color(0xFFE2E3F0);
  static const Color softBg = Color(0xFFF0F2FD);
  static const Color pinColor = Color(0xFFD32C3F);

  void _onStartVisit() {
    if (widget.onCheckIn != null) {
      widget.onCheckIn!();
    } else {
      Get.toNamed(
        RoutesName.visit_check_in_view,
        arguments: widget.outlet,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final outlet = widget.outlet;
    final String rawName = outlet.firmName.isNotEmpty
        ? outlet.firmName
        : '${outlet.firstName} ${outlet.lastName}'.trim();
    final String name = rawName.isNotEmpty ? rawName : 'Not Available';

    final String areaPart =
        outlet.area?.isNotEmpty == true ? '${outlet.area}, ' : '';
    final String cityPart = outlet.city.isNotEmpty ? outlet.city : '';
    final String locationText = (areaPart.isNotEmpty || cityPart.isNotEmpty)
        ? '$areaPart$cityPart'
        : 'Not Available';

    final String id = outlet.mobileNumber.isNotEmpty
        ? outlet.mobileNumber
        : (outlet.id?.isNotEmpty == true ? outlet.id! : 'Not Available');
    final String outstanding = 'Not Available';

    final performanceList = [
      ['Target', '₹0'],
      ['Achieved', '₹0'],
      ['Balance', '₹0'],
      ['Avg L3M', 'Not Available'],
      ['Coverage', '0'],
      ['Productivity', '0'],
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lineColor),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(27, 29, 72, 0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HEADER (Store avatar, Name, ID & Location on Left; Customer Type Badge Fixed on Right)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Store Avatar Icon (36x36, radius 10)
                AppHero(
                  tag: HeroTags.outletAvatar(outlet.id ?? ''),
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: softBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.storefront_outlined,
                      color: brandColor,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Left Column: Customer Name, ID & Location/Address directly below
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Customer Name
                      AppHero(
                        tag: HeroTags.outletName(outlet.id ?? ''),
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: name == 'Not Available' ? 12.5 : 14.5,
                            fontWeight: name == 'Not Available'
                                ? FontWeight.w500
                                : FontWeight.w600,
                            color: name == 'Not Available' ? pinColor : inkColor,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 3),

                      // ID Pill Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: id == 'Not Available'
                              ? pinColor.withAlpha(25)
                              : softBg,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'ID: ',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: mutedColor,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                id,
                                style: TextStyle(
                                  fontSize: id == 'Not Available' ? 9.5 : 10.5,
                                  fontWeight: id == 'Not Available'
                                      ? FontWeight.w500
                                      : FontWeight.bold,
                                  color: id == 'Not Available' ? pinColor : brandColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Location / Address Row directly below Customer Name
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 13,
                            color: pinColor,
                          ),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              locationText,
                              style: TextStyle(
                                fontSize: locationText == 'Not Available' ? 10.0 : 11.0,
                                color: locationText == 'Not Available' ? pinColor : mutedColor,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Right Side: Fixed Customer Type Badge
                _buildCustomerTypeBadge(
                  outlet.customerTypeCode,
                  outlet.customerTypeLabel,
                ),
              ],
            ),

            // 2. ALWAYS-VISIBLE ACTION BAR (View More Toggle & Start Visit)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // View More / View Less Button
                  AppScaleButton(
                    hapticType: HapticType.selection,
                    onTap: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: softBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: lineColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isExpanded ? 'View Less' : 'View More',
                            style: const TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.bold,
                              color: brandColor,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            _isExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            color: brandColor,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Start Visit / Already Visited Button
                  AppScaleButton(
                    hapticType: HapticType.medium,
                    onTap: _onStartVisit,
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [deepNavy, brandColor],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: brandColor.withAlpha(50),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: brandColor,
                              size: 10,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            outlet.alreadyVisited ? 'Already Visited' : 'Start Visit',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 3. COLLAPSIBLE EXPANDED DETAILS SECTION
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.fastOutSlowIn,
              child: _isExpanded
                  ? Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.only(top: 8),
                      decoration: const BoxDecoration(
                        border:
                            Border(top: BorderSide(color: lineColor, width: 1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Outstanding & Last Order
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildDetailField(
                                  'Outstanding',
                                  outstanding,
                                  valueColor: outstanding == 'Not Available'
                                      ? pinColor
                                      : inkColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildDetailField(
                                  'Last Order',
                                  '12 days ago',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Channel, Group, Class 3-Column Grid
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                  child: _buildDetailField(
                                      'Channel', 'General Trade')),
                              const SizedBox(width: 6),
                              Expanded(
                                  child: _buildDetailField(
                                      'Group', 'Reached W/S')),
                              const SizedBox(width: 6),
                              Expanded(
                                  child: _buildDetailField(
                                      'Class', 'General Trade')),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Performance Metrics Grid
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: softBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: lineColor),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                        child: _buildPerfCell(
                                            performanceList[0][0],
                                            performanceList[0][1])),
                                    Expanded(
                                        child: _buildPerfCell(
                                            performanceList[1][0],
                                            performanceList[1][1])),
                                    Expanded(
                                        child: _buildPerfCell(
                                            performanceList[2][0],
                                            performanceList[2][1])),
                                  ],
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 4),
                                  child: Divider(height: 1, color: lineColor),
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                        child: _buildPerfCell(
                                            performanceList[3][0],
                                            performanceList[3][1])),
                                    Expanded(
                                        child: _buildPerfCell(
                                            performanceList[4][0],
                                            performanceList[4][1])),
                                    Expanded(
                                        child: _buildPerfCell(
                                            performanceList[5][0],
                                            performanceList[5][1])),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailField(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: mutedColor,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: valueColor ?? inkColor,
          ),
        ),
      ],
    );
  }

  Widget _buildPerfCell(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: mutedColor,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: inkColor,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerTypeBadge(String code, String label) {
    Color bg;
    Color fg;
    switch (code.toUpperCase()) {
      case 'DISTRIBUTOR':
        bg = const Color(0xFFF3E8FF);
        fg = const Color(0xFF7E22CE);
        break;
      case 'MECHANIC':
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        break;
      case 'RETAILER':
      default:
        bg = const Color(0xFFE1F2FD);
        fg = const Color(0xFF05679C);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
