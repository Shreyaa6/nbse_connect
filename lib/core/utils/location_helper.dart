import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

/// Requests device location permission and resolves the current GPS coordinates
/// into a human-readable address for attendance & consignment logging.
class LocationHelper {
  LocationHelper._();

  static String? _cachedAddress;

  /// Requests location permission if needed and returns the resolved address.
  /// Returns `null` if running in an unsupported test environment or if failed.
  static Future<String?> getCurrentAddress({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedAddress != null && _cachedAddress!.isNotEmpty) {
      return _cachedAddress;
    }

    try {
      if (!kIsWeb) {
        final serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          return 'Location services disabled';
        }
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return 'Location permission denied';
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final address = await _reverseGeocode(
        position.latitude,
        position.longitude,
      );
      _cachedAddress = address;
      return address;
    } catch (e) {
      debugPrint('LocationHelper error: $e');
      return null;
    }
  }

  static Future<String> _reverseGeocode(double lat, double lng) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1',
      );
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'nbse_connect_app/1.0'},
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final addr = data['address'] as Map<String, dynamic>?;
        if (addr != null) {
          final parts = <String>[];
          final road = addr['road'] ?? addr['neighbourhood'] ?? addr['suburb'] ?? addr['village'];
          final city = addr['city'] ?? addr['town'] ?? addr['county'] ?? addr['state_district'];
          final state = addr['state'];
          final postcode = addr['postcode'];
          final country = addr['country'];

          if (road != null && road.toString().isNotEmpty) parts.add(road.toString());
          if (city != null && city.toString().isNotEmpty) parts.add(city.toString());
          final stateLine = [
            if (state != null && state.toString().isNotEmpty) state.toString(),
            if (postcode != null && postcode.toString().isNotEmpty) postcode.toString(),
          ].join(' ');
          if (stateLine.isNotEmpty) parts.add(stateLine);
          if (country != null && country.toString().isNotEmpty) parts.add(country.toString());

          if (parts.isNotEmpty) {
            return parts.join(', ');
          }
        }
        final displayName = data['display_name']?.toString();
        if (displayName != null && displayName.isNotEmpty) {
          return displayName;
        }
      }
    } catch (e) {
      debugPrint('Reverse geocode fallback: $e');
    }
    return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }
}
