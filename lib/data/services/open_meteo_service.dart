import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import 'api_config.dart';

/// Open-Meteo (fully free, no API key) for growth-degree estimates.
class OpenMeteoService {
  OpenMeteoService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<GrowthOverview> fetchGrowthEstimate({
    int plantAgeDays = 83,
    int daysToHarvest = 20,
  }) async {
    final loc = await ApiConfig.instance.farmLocation();
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${loc.lat}&longitude=${loc.lon}'
      '&daily=temperature_2m_max,temperature_2m_min'
      '&past_days=90&forecast_days=1&timezone=auto',
    );

    final res = await _client.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Open-Meteo error ${res.statusCode}');
    }

    final map = jsonDecode(res.body) as Map<String, dynamic>;
    final daily = map['daily'] as Map<String, dynamic>? ?? {};
    final maxes = (daily['temperature_2m_max'] as List?)?.cast<num>() ?? [];
    final mins = (daily['temperature_2m_min'] as List?)?.cast<num>() ?? [];

    // Growing degree days → rough height curve for UI (cm model).
    var gdd = 0.0;
    final points = <GrowthPoint>[];
    final step = 15;
    for (var i = 0; i < maxes.length && i < mins.length; i++) {
      final avg = (maxes[i].toDouble() + mins[i].toDouble()) / 2;
      final dailyGdd = (avg - 5).clamp(0, 30);
      gdd += dailyGdd;
      if (i % step == 0 || i == maxes.length - 1) {
        final height = (gdd * 0.12).clamp(0, 90);
        points.add(GrowthPoint(day: i, heightCm: double.parse(height.toStringAsFixed(1))));
      }
    }

    if (points.isEmpty) {
      points.addAll(const [
        GrowthPoint(day: 0, heightCm: 0),
        GrowthPoint(day: 15, heightCm: 8),
        GrowthPoint(day: 30, heightCm: 18),
        GrowthPoint(day: 45, heightCm: 32),
        GrowthPoint(day: 60, heightCm: 48),
        GrowthPoint(day: 75, heightCm: 62),
        GrowthPoint(day: 83, heightCm: 70),
      ]);
    }

    final highlight = points.length > 1 ? 1 : 0;
    return GrowthOverview(
      plantAgeDays: plantAgeDays,
      daysToHarvest: daysToHarvest,
      points: points,
      highlightDay: points[highlight].day,
    );
  }
}
