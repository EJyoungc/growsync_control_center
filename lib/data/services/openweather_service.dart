import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import 'api_config.dart';

class OpenWeatherException implements Exception {
  OpenWeatherException(this.message);
  final String message;
  @override
  String toString() => message;
}

class OpenWeatherBundle {
  const OpenWeatherBundle({
    required this.daily,
    required this.weekly,
    required this.insight,
    required this.locationLabel,
    required this.alerts,
  });

  final List<WeatherPoint> daily;
  final List<WeatherPoint> weekly;
  final WeatherInsight insight;
  final String locationLabel;
  final List<String> alerts;
}

class OpenWeatherService {
  OpenWeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _owBase = 'https://api.openweathermap.org';
  static const _rapidHost = 'community-open-weather-map.p.rapidapi.com';
  static const _rapidBase = 'https://$_rapidHost';

  bool _isRapidApiKey(String key) =>
      key.contains('msh') || key.toLowerCase().startsWith('rapid');

  Future<http.Response> _get(Uri uri, String key) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (_isRapidApiKey(key)) {
      headers['X-RapidAPI-Key'] = key;
      headers['X-RapidAPI-Host'] = _rapidHost;
    }
    return _client.get(uri, headers: headers).timeout(const Duration(seconds: 20));
  }

  Future<OpenWeatherBundle> fetchFarmWeather() async {
    final key = await ApiConfig.instance.openWeatherApiKey();
    if (key == null || key.isEmpty) {
      throw OpenWeatherException(
        'OpenWeather API key missing. Add it in Menu → API Settings '
        '(openweathermap.org free key, or a RapidAPI OpenWeather key).',
      );
    }

    final loc = await ApiConfig.instance.farmLocation();
    final rapid = _isRapidApiKey(key);

    late final Uri forecastUri;
    late final Uri currentUri;
    late final Uri? geoUri;

    if (rapid) {
      // RapidAPI OpenWeatherMap proxy (same 2.5 JSON shape).
      forecastUri = Uri.parse(
        '$_rapidBase/forecast?lat=${loc.lat}&lon=${loc.lon}&units=metric',
      );
      currentUri = Uri.parse(
        '$_rapidBase/weather?lat=${loc.lat}&lon=${loc.lon}&units=metric',
      );
      geoUri = null;
    } else {
      forecastUri = Uri.parse(
        '$_owBase/data/2.5/forecast?lat=${loc.lat}&lon=${loc.lon}&units=metric&appid=$key',
      );
      currentUri = Uri.parse(
        '$_owBase/data/2.5/weather?lat=${loc.lat}&lon=${loc.lon}&units=metric&appid=$key',
      );
      geoUri = Uri.parse(
        '$_owBase/geo/1.0/reverse?lat=${loc.lat}&lon=${loc.lon}&limit=1&appid=$key',
      );
    }

    final forecastRes = await _get(forecastUri, key);
    final currentRes = await _get(currentUri, key);
    http.Response? geoRes;
    if (geoUri != null) {
      geoRes = await _get(geoUri, key);
    }

    for (final res in [forecastRes, currentRes, if (geoRes != null) geoRes]) {
      if (res.statusCode == 401 || res.statusCode == 403) {
        throw OpenWeatherException(
          'Invalid weather API key (HTTP ${res.statusCode}). '
          'Use OPENWEATHER_API_KEY=... for OpenWeather, or a RapidAPI key.',
        );
      }
      if (res.statusCode != 200) {
        throw OpenWeatherException(
          'Weather API error ${res.statusCode}: ${res.body}',
        );
      }
    }

    final forecast = jsonDecode(forecastRes.body) as Map<String, dynamic>;
    final current = jsonDecode(currentRes.body) as Map<String, dynamic>;

    var label = loc.label;
    if (geoRes != null) {
      final geo = jsonDecode(geoRes.body) as List<dynamic>;
      if (geo.isNotEmpty) {
        final g = geo.first as Map<String, dynamic>;
        final name = g['name'] as String? ?? '';
        final country = g['country'] as String? ?? '';
        if (name.isNotEmpty) {
          label = country.isNotEmpty ? '$name, $country' : name;
          await ApiConfig.instance.setFarmLocation(
            lat: loc.lat,
            lon: loc.lon,
            label: label,
          );
        }
      }
    } else {
      // RapidAPI weather payload often includes name/sys.country
      final name = current['name'] as String?;
      final sys = current['sys'] as Map<String, dynamic>?;
      final country = sys?['country'] as String?;
      if (name != null && name.isNotEmpty) {
        label = (country != null && country.isNotEmpty) ? '$name, $country' : name;
        await ApiConfig.instance.setFarmLocation(
          lat: loc.lat,
          lon: loc.lon,
          label: label,
        );
      }
    }

    final list = (forecast['list'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    return OpenWeatherBundle(
      daily: _buildDaily(list),
      weekly: _buildWeekly(list),
      insight: _buildInsight(current, list),
      locationLabel: label,
      alerts: _buildAlerts(current, list),
    );
  }

  List<WeatherPoint> _buildDaily(List<Map<String, dynamic>> list) {
    final today = DateTime.now();
    final todayItems = list.where((e) {
      final dt = DateTime.fromMillisecondsSinceEpoch((e['dt'] as int) * 1000);
      return dt.year == today.year &&
          dt.month == today.month &&
          dt.day == today.day;
    }).toList();

    final source = todayItems.isNotEmpty
        ? todayItems.take(8).toList()
        : list.take(8).toList();

    return source.map((e) {
      final main = e['main'] as Map<String, dynamic>? ?? {};
      final wind = e['wind'] as Map<String, dynamic>? ?? {};
      final rain = e['rain'] as Map<String, dynamic>?;
      final dt = DateTime.fromMillisecondsSinceEpoch((e['dt'] as int) * 1000);
      final hour = dt.hour;
      final label = hour == 0
          ? '12AM'
          : hour < 12
              ? '${hour}AM'
              : hour == 12
                  ? '12PM'
                  : '${hour - 12}PM';
      return WeatherPoint(
        label: label,
        temperatureC: (main['temp'] as num?)?.toDouble() ?? 0,
        rainfallMm: (rain?['3h'] as num?)?.toDouble() ?? 0,
        windKmh: ((wind['speed'] as num?)?.toDouble() ?? 0) * 3.6,
      );
    }).toList();
  }

  List<WeatherPoint> _buildWeekly(List<Map<String, dynamic>> list) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final byDay = <int, List<Map<String, dynamic>>>{};
    for (final e in list) {
      final dt = DateTime.fromMillisecondsSinceEpoch((e['dt'] as int) * 1000);
      byDay.putIfAbsent(dt.weekday, () => []).add(e);
    }

    final points = <WeatherPoint>[];
    for (var weekday = 1; weekday <= 7; weekday++) {
      final items = byDay[weekday];
      if (items == null || items.isEmpty) continue;
      var tempSum = 0.0;
      var rainSum = 0.0;
      var windSum = 0.0;
      for (final e in items) {
        final main = e['main'] as Map<String, dynamic>? ?? {};
        final wind = e['wind'] as Map<String, dynamic>? ?? {};
        final rain = e['rain'] as Map<String, dynamic>?;
        tempSum += (main['temp'] as num?)?.toDouble() ?? 0;
        rainSum += (rain?['3h'] as num?)?.toDouble() ?? 0;
        windSum += ((wind['speed'] as num?)?.toDouble() ?? 0) * 3.6;
      }
      final n = items.length;
      points.add(
        WeatherPoint(
          label: days[weekday - 1],
          temperatureC: tempSum / n,
          rainfallMm: rainSum,
          windKmh: windSum / n,
        ),
      );
    }
    return points;
  }

  WeatherInsight _buildInsight(
    Map<String, dynamic> current,
    List<Map<String, dynamic>> forecast,
  ) {
    final recs = <String>[];
    final main = current['main'] as Map<String, dynamic>? ?? {};
    final wind = current['wind'] as Map<String, dynamic>? ?? {};
    final weather =
        (current['weather'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final temp = (main['temp'] as num?)?.toDouble() ?? 0;
    final humidity = (main['humidity'] as num?)?.toDouble() ?? 0;
    final windKmh = ((wind['speed'] as num?)?.toDouble() ?? 0) * 3.6;
    final desc = weather.isNotEmpty
        ? (weather.first['description'] as String? ?? '')
        : '';

    var maxTemp = temp;
    var maxRain = 0.0;
    DateTime? hotWhen;
    for (final e in forecast.take(16)) {
      final m = e['main'] as Map<String, dynamic>? ?? {};
      final r = e['rain'] as Map<String, dynamic>?;
      final t = (m['temp'] as num?)?.toDouble() ?? 0;
      final rain = (r?['3h'] as num?)?.toDouble() ?? 0;
      if (t > maxTemp) {
        maxTemp = t;
        hotWhen = DateTime.fromMillisecondsSinceEpoch((e['dt'] as int) * 1000);
      }
      if (rain > maxRain) maxRain = rain;
    }

    if (maxTemp >= 32 && hotWhen != null) {
      final day = _weekdayName(hotWhen.weekday);
      recs.add(
        "Increase irrigation before $day's heat (${maxTemp.toStringAsFixed(0)}°C).",
      );
    } else if (temp >= 30) {
      recs.add(
        'High temperature now (${temp.toStringAsFixed(0)}°C) — irrigate early morning.',
      );
    }

    if (maxRain >= 3) {
      recs.add(
        'Delay foliar spray until rainfall drops below 3 mm (peak ${maxRain.toStringAsFixed(1)} mm).',
      );
    }

    if (windKmh >= 25) {
      recs.add(
        'Secure young transplants against wind gusts (${windKmh.toStringAsFixed(0)} km/h).',
      );
    }

    if (humidity >= 80) {
      recs.add(
        'High humidity (${humidity.toStringAsFixed(0)}%) — monitor fungal disease risk.',
      );
    }

    if (desc.contains('storm') || desc.contains('thunder')) {
      recs.add('Storm conditions reported — pause field work and check drainage.');
    }

    if (recs.isEmpty) {
      recs.add('Conditions look stable — maintain regular irrigation schedule.');
      recs.add('Monitor soil moisture after the next forecast window.');
    }

    return WeatherInsight(recommendations: recs.take(4).toList());
  }

  List<String> _buildAlerts(
    Map<String, dynamic> current,
    List<Map<String, dynamic>> forecast,
  ) {
    final alerts = <String>[];
    final main = current['main'] as Map<String, dynamic>? ?? {};
    final temp = (main['temp'] as num?)?.toDouble() ?? 0;
    if (temp >= 35) {
      alerts.add('Heat advisory: ${temp.toStringAsFixed(0)}°C now');
    }
    for (final e in forecast.take(8)) {
      final r = e['rain'] as Map<String, dynamic>?;
      final rain = (r?['3h'] as num?)?.toDouble() ?? 0;
      if (rain >= 5) {
        final dt = DateTime.fromMillisecondsSinceEpoch((e['dt'] as int) * 1000);
        alerts.add(
          'Heavy rain ${rain.toStringAsFixed(1)} mm around ${dt.hour.toString().padLeft(2, '0')}:00',
        );
        break;
      }
    }
    if (alerts.isEmpty) {
      alerts.add('No severe weather alerts for your farm location');
    }
    return alerts;
  }

  String _weekdayName(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(weekday - 1).clamp(0, 6)];
  }
}
