import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DisplayPhotosScreen extends StatefulWidget {
  const DisplayPhotosScreen({super.key});

  @override
  State<DisplayPhotosScreen> createState() => _DisplayPhotosScreenState();
}

class _DisplayPhotosScreenState extends State<DisplayPhotosScreen> {
  String _selectedPhotoType = 'Branding';

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
            _buildTopHeader(),

            // Main Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildPhotosCard(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Bottom Save Photo Button Bar
            _buildBottomSaveBar(),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Header Bar ---
  Widget _buildTopHeader() {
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
              children: const [
                Text(
                  'Display photos',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Capture branding and stock display proof',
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

  // --- 2. Display Photos Card ---
  Widget _buildPhotosCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(106, 63, 214, 0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Photo type',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.5,
              color: primaryDarkBlue,
            ),
          ),
          const SizedBox(height: 10),

          // Photo Type Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildTypeChip('Branding'),
                const SizedBox(width: 6),
                _buildTypeChip('Stock display'),
                const SizedBox(width: 6),
                _buildTypeChip('Godown'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Camera Photo Box
          _buildPhotoUploader(),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String type) {
    final isSelected = _selectedPhotoType == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPhotoType = type;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? primaryDarkBlue : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? primaryDarkBlue : cardBorderColor,
          ),
        ),
        child: Text(
          type,
          style: TextStyle(
            color: isSelected ? Colors.white : secondaryTextColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoUploader() {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: primaryLightBlue,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primaryBlue.withValues(alpha: 0.6), width: 1.2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.camera_alt_outlined, color: primaryBlue, size: 28),
          SizedBox(height: 8),
          Text(
            'Photo of branding or display',
            style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold, fontSize: 13.5),
          ),
          SizedBox(height: 4),
          Text(
            'Tap to open camera',
            style: TextStyle(color: secondaryTextColor, fontSize: 11.5),
          ),
        ],
      ),
    );
  }

  // --- 3. Bottom Save Photo Bar ---
  Widget _buildBottomSaveBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: cardBorderColor)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () {
            Get.back();
            Get.snackbar('Success', 'Display photo saved successfully!');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.photo_camera_outlined, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Save photo',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
