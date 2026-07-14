import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

/// Free OpenStreetMap Nominatim reverse geocoding (no API key).
/// Policy: identify with a valid User-Agent.
class NominatimService {
  NominatimService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<String> reverseGeocode({
    required double lat,
    required double lon,
  }) async {
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lon&format=json',
    );
    final res = await _client
        .get(
          uri,
          headers: {
            'User-Agent': 'GrowSyncControlCenter/1.0 (farm app; contact local)',
            'Accept-Language': 'en',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (res.statusCode != 200) {
      return ApiConfig.defaultLocationLabel;
    }

    final map = jsonDecode(res.body) as Map<String, dynamic>;
    final address = map['address'] as Map<String, dynamic>? ?? {};
    final city = address['city'] ??
        address['town'] ??
        address['village'] ??
        address['state'] ??
        map['name'];
    final country = address['country'];
    if (city != null && country != null) return '$city, $country';
    if (city != null) return '$city';
    return (map['display_name'] as String?)?.split(',').take(2).join(',') ??
        ApiConfig.defaultLocationLabel;
  }
}
