import 'package:flutter/material.dart';
import '../../config/api_config.dart';
import '../utils/shared_prefs_manager.dart';

class AuthenticatedNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AuthenticatedNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _buildError();
    }

    String fullUrl = imageUrl;
    if (!fullUrl.startsWith('http://') && !fullUrl.startsWith('https://')) {
      if (!fullUrl.startsWith('/')) {
        fullUrl = '/$fullUrl';
      }
      fullUrl = '${ApiConfig.baseUrl}$fullUrl';
    }

    final token = SharedPrefsManager.getToken();
    final headers = <String, String>{
      'Accept': 'image/*,application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    return Image.network(
      fullUrl,
      width: width,
      height: height,
      fit: fit,
      headers: headers,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder ??
            Container(
              width: width,
              height: height,
              color: const Color(0xFFF4F3F9),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                    color: const Color(0xFF555ABC),
                  ),
                ),
              ),
            );
      },
      errorBuilder: (context, error, stackTrace) {
        return _buildError();
      },
    );
  }

  Widget _buildError() {
    return errorWidget ??
        Container(
          width: width,
          height: height,
          color: const Color(0xFFF4F3F9),
          child: const Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: Color(0xFF6B6F93),
              size: 28,
            ),
          ),
        );
  }
}
