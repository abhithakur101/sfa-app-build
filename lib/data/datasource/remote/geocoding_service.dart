import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';

class GeocodingService {
  static final Map<String, String> _addressCache = {};

  static void clearCache() {
    _addressCache.clear();
  }

  String? getCachedAddress(double? lat, double? lon) {
    if (lat == null || lon == null || (lat == 0 && lon == 0)) {
      return null;
    }
    final key = "${lat.toStringAsFixed(5)},${lon.toStringAsFixed(5)}";
    return _addressCache[key];
  }

  Future<String> getAddressFromCoordinates(double lat, double lon) async {
    if (lat == 0 && lon == 0) {
      return "Location not available";
    }

    final key = "${lat.toStringAsFixed(5)},${lon.toStringAsFixed(5)}";
    if (_addressCache.containsKey(key)) {
      return _addressCache[key]!;
    }

    try {
      final List<Placemark> placemarks =
          await Geocoding().placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;

        // Collect raw components in geographical hierarchy order
        final rawComponents = [
          p.name,
          p.street,
          p.subLocality,
          p.locality,
          p.subAdministrativeArea,
          p.administrativeArea,
          p.postalCode,
        ];

        final List<String> uniqueParts = [];

        for (var raw in rawComponents) {
          if (raw == null) continue;
          final trimmed = raw.trim();
          if (trimmed.isEmpty) continue;

          // Split sub-tokens if comma-separated
          final subTokens = trimmed.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty);

          for (var token in subTokens) {
            final tokenLower = token.toLowerCase();

            // Ignore pure numeric name tokens if identical to street or house number noise
            if (tokenLower.length == 1) continue;

            bool isDuplicate = uniqueParts.any((part) {
              final partLower = part.toLowerCase();
              return partLower == tokenLower ||
                  partLower.contains(tokenLower) ||
                  tokenLower.contains(partLower);
            });

            if (!isDuplicate) {
              uniqueParts.add(token);
            }
          }
        }

        if (uniqueParts.isNotEmpty) {
          final formattedAddress = uniqueParts.join(', ');
          _addressCache[key] = formattedAddress;
          return formattedAddress;
        }
      }
      return "Location details unavailable";
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Reverse geocoding failed for ($lat, $lon): $e");
      }
      return "Location details unavailable";
    }
  }
}
