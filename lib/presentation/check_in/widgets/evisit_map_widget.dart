import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class EVisitMapWidget extends StatefulWidget {
  final double? employeeLat;
  final double? employeeLng;
  final double? customerLat;
  final double? customerLng;
  final String customerName;
  final double allowedRadiusM;
  final double height;
  final double borderRadius;

  const EVisitMapWidget({
    super.key,
    this.employeeLat,
    this.employeeLng,
    this.customerLat,
    this.customerLng,
    this.customerName = 'Customer Shop',
    this.allowedRadiusM = 100.0,
    this.height = 200,
    this.borderRadius = 16,
  });

  @override
  State<EVisitMapWidget> createState() => _EVisitMapWidgetState();
}

class _EVisitMapWidgetState extends State<EVisitMapWidget> {
  GoogleMapController? _mapController;
  BitmapDescriptor? _redCustomerUserIcon;
  BitmapDescriptor? _blueEmployeeUserIcon;

  static const LatLng _defaultFallback = LatLng(22.7196, 75.8577);

  @override
  void initState() {
    super.initState();
    _loadCustomUserIcons();
  }

  Future<void> _loadCustomUserIcons() async {
    final redIcon = await _createUserIconBadge(const Color(0xFFE53935), Icons.store);
    final blueIcon = await _createUserIconBadge(const Color(0xFF1E88E5), Icons.person);
    if (mounted) {
      setState(() {
        _redCustomerUserIcon = redIcon;
        _blueEmployeeUserIcon = blueIcon;
      });
    }
  }

  /// Generates a high-DPI sharp circular user/person icon badge with white border
  static Future<BitmapDescriptor> _createUserIconBadge(
      Color backgroundColor, IconData iconData, {double logicalSize = 36.0}) async {
    final double devicePixelRatio = PlatformDispatcher.instance.views.isNotEmpty
        ? PlatformDispatcher.instance.views.first.devicePixelRatio
        : 3.0;
    final double ratio = max(devicePixelRatio, 2.5);

    final int physicalSize = (logicalSize * ratio).round();

    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    canvas.scale(ratio);

    final double center = logicalSize / 2;
    final double radius = (logicalSize - 6) / 2;

    // Drop shadow
    final shadowPaint = Paint()
      ..color = Colors.black26
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawCircle(Offset(center, center + 1.0), radius + 2, shadowPaint);

    // Outer white ring border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center, center), radius + 2, borderPaint);

    // Inner colored background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center, center), radius, bgPaint);

    // Center icon
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(iconData.codePoint),
      style: TextStyle(
        fontSize: 18,
        fontFamily: iconData.fontFamily,
        package: iconData.fontPackage,
        color: Colors.white,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (logicalSize - textPainter.width) / 2,
        (logicalSize - textPainter.height) / 2,
      ),
    );

    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(physicalSize, physicalSize);
    final byteData = await image.toByteData(format: ImageByteFormat.png);
    final Uint8List pngBytes = byteData!.buffer.asUint8List();

    return BitmapDescriptor.bytes(
      pngBytes,
      imagePixelRatio: ratio,
    );
  }

  @override
  void didUpdateWidget(covariant EVisitMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.employeeLat != widget.employeeLat ||
        oldWidget.employeeLng != widget.employeeLng ||
        oldWidget.customerLat != widget.customerLat ||
        oldWidget.customerLng != widget.customerLng ||
        oldWidget.allowedRadiusM != widget.allowedRadiusM) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fitMapBounds();
      });
    }
  }

  /// Calculates geodesic circle points around [center] at [radiusMeters]
  List<LatLng> _generateCirclePoints(LatLng center, double radiusMeters, {int pointsCount = 120}) {
    final points = <LatLng>[];
    const double earthRadius = 6371000.0;
    final double latRad = center.latitude * pi / 180;
    final double lngRad = center.longitude * pi / 180;
    final double d = radiusMeters / earthRadius;

    for (int i = 0; i <= pointsCount; i++) {
      final double bearing = (i * 360 / pointsCount) * pi / 180;
      final double pointLatRad = asin(
        sin(latRad) * cos(d) + cos(latRad) * sin(d) * cos(bearing),
      );
      final double pointLngRad = lngRad + atan2(
        sin(bearing) * sin(d) * cos(latRad),
        cos(d) - sin(latRad) * sin(pointLatRad),
      );
      points.add(LatLng(pointLatRad * 180 / pi, pointLngRad * 180 / pi));
    }
    return points;
  }

  void _fitMapBounds() {
    if (_mapController == null) return;

    final empLatLng = (widget.employeeLat != null && widget.employeeLng != null)
        ? LatLng(widget.employeeLat!, widget.employeeLng!)
        : null;

    final custLatLng = (widget.customerLat != null && widget.customerLng != null)
        ? LatLng(widget.customerLat!, widget.customerLng!)
        : null;

    if (custLatLng != null) {
      final double radiusMeters = widget.allowedRadiusM > 0 ? widget.allowedRadiusM : 100.0;
      final double latDelta = radiusMeters / 111000.0;
      final double cosLat = cos(custLatLng.latitude * pi / 180).abs();
      final double lngDelta = radiusMeters / (111000.0 * (cosLat > 0.01 ? cosLat : 1.0));

      final double southLat = custLatLng.latitude - latDelta;
      final double northLat = custLatLng.latitude + latDelta;
      final double westLng = custLatLng.longitude - lngDelta;
      final double eastLng = custLatLng.longitude + lngDelta;

      double minLat = southLat;
      double maxLat = northLat;
      double minLng = westLng;
      double maxLng = eastLng;

      if (empLatLng != null) {
        minLat = min(minLat, empLatLng.latitude);
        maxLat = max(maxLat, empLatLng.latitude);
        minLng = min(minLng, empLatLng.longitude);
        maxLng = max(maxLng, empLatLng.longitude);
      }

      // Add safety padding margin around outer bounds (0.00035 degrees ~ 40 meters)
      final bounds = LatLngBounds(
        southwest: LatLng(minLat - 0.00035, minLng - 0.00035),
        northeast: LatLng(maxLat + 0.00035, maxLng + 0.00035),
      );

      _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 36));
    } else if (empLatLng != null) {
      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(empLatLng, 16.5));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasEmpLoc = widget.employeeLat != null && widget.employeeLng != null;
    final bool hasCustLoc = widget.customerLat != null && widget.customerLng != null;

    final empLatLng = hasEmpLoc ? LatLng(widget.employeeLat!, widget.employeeLng!) : null;
    final custLatLng = hasCustLoc ? LatLng(widget.customerLat!, widget.customerLng!) : null;

    final initialTarget = empLatLng ?? custLatLng ?? _defaultFallback;

    final markers = <Marker>{};
    if (empLatLng != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('employee_location'),
          position: empLatLng,
          infoWindow: const InfoWindow(
            title: 'Employee (You)',
            snippet: 'Current Location',
          ),
          icon: _blueEmployeeUserIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          anchor: const Offset(0.5, 0.5),
          zIndexInt: 10,
        ),
      );
    }

    if (custLatLng != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('customer_location'),
          position: custLatLng,
          infoWindow: InfoWindow(
            title: widget.customerName,
            snippet: 'Customer Location',
          ),
          icon: _redCustomerUserIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          anchor: const Offset(0.5, 0.5),
          zIndexInt: 10,
        ),
      );
    }

    final circles = <Circle>{};
    final polylines = <Polyline>{};

    if (custLatLng != null && widget.allowedRadiusM > 0) {
      // 1. Google Maps 100-meter geofencing circle matching reference image design
      circles.add(
        Circle(
          circleId: const CircleId('allowed_radius_geofence_fill'),
          center: custLatLng,
          radius: widget.allowedRadiusM,
          fillColor: const Color(0xFFE53935).withValues(alpha: 0.20),
          strokeColor: const Color(0xFFD32F2F),
          strokeWidth: 2,
          zIndex: 1,
        ),
      );

      // 2. RED dashed/dotted perimeter circular border (100m geofencing radius)
      polylines.add(
        Polyline(
          polylineId: const PolylineId('allowed_radius_dashed_border'),
          points: _generateCirclePoints(custLatLng, widget.allowedRadiusM),
          color: const Color(0xFFD32F2F),
          width: 2,
          patterns: [
            PatternItem.dash(12),
            PatternItem.gap(8),
          ],
          zIndex: 2,
        ),
      );
    }

    // 3. Straight BLUE dashed connecting distance line
    if (empLatLng != null && custLatLng != null) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('employee_customer_connecting_line'),
          points: [empLatLng, custLatLng],
          color: const Color(0xFF1E88E5),
          width: 3,
          patterns: [
            PatternItem.dash(12),
            PatternItem.gap(8),
          ],
          zIndex: 3,
        ),
      );
    }

    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: const Color(0xFFE6E8F0)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: initialTarget,
                zoom: 15.5,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _fitMapBounds();
                });
              },
              markers: markers,
              circles: circles,
              polylines: polylines,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasEmpLoc) ...[
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF1E88E5), shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      const Text('You', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(width: 8),
                    ],
                    if (hasCustLoc) ...[
                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFE53935), shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      const Text('Customer', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87)),
                    ],
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: InkWell(
                onTap: _fitMapBounds,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.center_focus_strong_rounded,
                    size: 18,
                    color: Color(0xFF555ABC),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
