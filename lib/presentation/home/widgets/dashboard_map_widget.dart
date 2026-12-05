import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DashboardMapWidget extends StatefulWidget {
  final double height;
  final double borderRadius;
  final String nextOutletName;
  final String nextOutletArea;
  final String distanceKm;
  final String etaMins;
  final bool showOverlay;
  final VoidCallback? onExpandTap;

  const DashboardMapWidget({
    super.key,
    this.height = 210,
    this.borderRadius = 18,
    this.nextOutletName = 'MSA Auto Parts',
    this.nextOutletArea = 'Near MP Nagar',
    this.distanceKm = '2.3 KM',
    this.etaMins = 'ETA 8 min',
    this.showOverlay = true,
    this.onExpandTap,
  });

  @override
  State<DashboardMapWidget> createState() => _DashboardMapWidgetState();
}

class _DashboardMapWidgetState extends State<DashboardMapWidget> {
  GoogleMapController? _mapController;
  LatLng? _currentLocation;
  bool _isLoading = true;
  String? _errorMessage;
  BitmapDescriptor? _blueEmployeeUserIcon;

  static const LatLng _defaultLocation = LatLng(22.7196, 75.8577); // Default fallback: Indore

  @override
  void initState() {
    super.initState();
    _loadCustomEmployeeIcon();
    _fetchEmployeeLocation();
  }

  Future<void> _loadCustomEmployeeIcon() async {
    final blueIcon = await _createUserIconBadge(const Color(0xFF1E88E5), Icons.person);
    if (mounted) {
      setState(() {
        _blueEmployeeUserIcon = blueIcon;
      });
    }
  }

  /// Generates a high-DPI sharp circular user/person icon badge with white border
  static Future<BitmapDescriptor> _createUserIconBadge(
      Color backgroundColor, IconData iconData, {double logicalSize = 36.0}) async {
    final double devicePixelRatio = ui.PlatformDispatcher.instance.views.isNotEmpty
        ? ui.PlatformDispatcher.instance.views.first.devicePixelRatio
        : 3.0;
    final double ratio = max(devicePixelRatio, 2.5);

    final int physicalSize = (logicalSize * ratio).round();

    final pictureRecorder = ui.PictureRecorder();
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
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List pngBytes = byteData!.buffer.asUint8List();

    return BitmapDescriptor.bytes(
      pngBytes,
      imagePixelRatio: ratio,
    );
  }

  Future<void> _fetchEmployeeLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'GPS Disabled';
            _currentLocation = _defaultLocation;
          });
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            setState(() {
              _isLoading = false;
              _errorMessage = 'Permission Denied';
              _currentLocation = _defaultLocation;
            });
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Location Denied';
            _currentLocation = _defaultLocation;
          });
        }
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final latLng = LatLng(position.latitude, position.longitude);

      if (mounted) {
        setState(() {
          _currentLocation = latLng;
          _isLoading = false;
        });

        _moveCameraToLocation(latLng);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _currentLocation = _defaultLocation;
        });
      }
    }
  }

  void _moveCameraToLocation(LatLng target) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: 15.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final targetPos = _currentLocation ?? _defaultLocation;

    final markers = <Marker>{
      Marker(
        markerId: const MarkerId('employee_location'),
        position: targetPos,
        infoWindow: const InfoWindow(
          title: 'Employee (You)',
          snippet: 'Current Location',
        ),
        icon: _blueEmployeeUserIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        anchor: const Offset(0.5, 0.5),
      ),
    };

    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(color: const Color(0xFFDCDBEA)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: targetPos,
                zoom: 15.5,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
                if (_currentLocation != null) {
                  _moveCameraToLocation(_currentLocation!);
                }
              },
              markers: markers,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
            ),
            if (_isLoading)
              Container(
                color: Colors.white70,
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFF555ABC),
                    ),
                  ),
                ),
              ),
            if (_errorMessage != null)
              Positioned(
                bottom: 6,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            // Top-Left Expand / Fullscreen Button
            Positioned(
              top: 10,
              left: 10,
              child: InkWell(
                onTap: widget.onExpandTap ?? () {
                  if (_currentLocation != null) {
                    _moveCameraToLocation(_currentLocation!);
                  }
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.crop_free_rounded,
                    size: 18,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
            ),
            // Top-Right Location Re-center Button
            Positioned(
              top: 10,
              right: 10,
              child: InkWell(
                onTap: _fetchEmployeeLocation,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.my_location_rounded,
                    size: 18,
                    color: Color(0xFF555ABC),
                  ),
                ),
              ),
            ),
            // Bottom Floating White Overlay Card for NEXT outlet info
            if (widget.showOverlay)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B6B2F),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'NEXT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.nextOutletName,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1F2937),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 1),
                            Text(
                              widget.nextOutletArea,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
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
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.distanceKm,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B6B2F),
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            widget.etaMins,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
