import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../demo/demo_data.dart';
import '../models/models.dart';
import '../services/nominatim_service.dart';
import '../services/open_meteo_service.dart';
import '../services/openweather_service.dart';
import '../services/plantnet_service.dart';
import '../services/api_config.dart';
import 'dart:io';

class FarmRepository {
  FarmRepository({
    OpenWeatherService? weather,
    OpenMeteoService? meteo,
    PlantNetService? plantNet,
    NominatimService? nominatim,
  })  : _weather = weather ?? OpenWeatherService(),
        _meteo = meteo ?? OpenMeteoService(),
        _plantNet = plantNet ?? PlantNetService(),
        _nominatim = nominatim ?? NominatimService();

  final OpenWeatherService _weather;
  final OpenMeteoService _meteo;
  final PlantNetService _plantNet;
  final NominatimService _nominatim;

  OpenWeatherBundle? _weatherCache;
  GrowthOverview? _growthCache;
  String? _locationLabel;
  List<CultivationHub>? _hubsCache;
  List<TodayActivity>? _activitiesCache;

  static const _hubsKey = 'cultivation_hubs_v1';
  static const _activitiesKey = 'today_activities_v1';

  Future<List<CultivationHub>> getHubs() async {
    if (_hubsCache != null) return _hubsCache!;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_hubsKey);
    if (raw != null && raw.isNotEmpty) {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _hubsCache = list.map(CultivationHub.fromJson).toList();
    } else {
      _hubsCache = List.of(DemoData.hubs);
      await _persistHubs();
    }
    return _hubsCache!;
  }

  Future<void> addHub(CultivationHub hub) async {
    final hubs = await getHubs();
    hubs.insert(0, hub);
    _hubsCache = hubs;
    await _persistHubs();
  }

  Future<void> _persistHubs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _hubsKey,
      jsonEncode(_hubsCache!.map((h) => h.toJson()).toList()),
    );
  }

  Future<FarmStats> getFarmStats() async {
    final hubs = await getHubs();
    final total = hubs.fold<double>(0, (s, h) => s + h.areaHa);
    final activities = await getTodayActivities();
    return FarmStats(
      totalLandHa: total,
      maleWorkerPercent: DemoData.farmStats.maleWorkerPercent,
      femaleWorkerPercent: DemoData.farmStats.femaleWorkerPercent,
      progressCards: DemoData.farmStats.progressCards,
      todayActivities: activities,
    );
  }

  Future<List<TodayActivity>> getTodayActivities() async {
    if (_activitiesCache != null) return _activitiesCache!;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_activitiesKey);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _activitiesCache = list
          .map(
            (e) => TodayActivity(
              id: e['id'] as String,
              title: e['title'] as String,
              done: e['done'] as bool? ?? false,
            ),
          )
          .toList();
    } else {
      _activitiesCache = List.of(DemoData.farmStats.todayActivities);
    }
    return _activitiesCache!;
  }

  Future<void> setActivityDone(String id, bool done) async {
    final list = await getTodayActivities();
    _activitiesCache = [
      for (final a in list)
        if (a.id == id) TodayActivity(id: a.id, title: a.title, done: done) else a,
    ];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _activitiesKey,
      jsonEncode(
        _activitiesCache!
            .map((a) => {'id': a.id, 'title': a.title, 'done': a.done})
            .toList(),
      ),
    );
  }

  Future<OpenWeatherBundle> loadWeather({bool force = false}) async {
    if (!force && _weatherCache != null) return _weatherCache!;
    _weatherCache = await _weather.fetchFarmWeather();
    _locationLabel = _weatherCache!.locationLabel;
    return _weatherCache!;
  }

  List<WeatherPoint> getWeatherCached({required bool weekly}) {
    final bundle = _weatherCache;
    if (bundle == null) {
      return weekly ? DemoData.weatherWeekly : DemoData.weatherDaily;
    }
    return weekly ? bundle.weekly : bundle.daily;
  }

  WeatherInsight getWeatherInsightCached() =>
      _weatherCache?.insight ?? DemoData.weatherInsight;

  List<String> getAlertsCached() =>
      _weatherCache?.alerts ?? const ['Connect OpenWeather to load alerts'];

  String get locationLabel =>
      _locationLabel ?? ApiConfig.defaultLocationLabel;

  Future<String> refreshLocationLabel() async {
    final loc = await ApiConfig.instance.farmLocation();
    try {
      final label = await _nominatim.reverseGeocode(lat: loc.lat, lon: loc.lon);
      await ApiConfig.instance.setFarmLocation(
        lat: loc.lat,
        lon: loc.lon,
        label: label,
      );
      _locationLabel = label;
      return label;
    } catch (_) {
      return loc.label;
    }
  }

  Future<GrowthOverview> loadGrowth({bool force = false}) async {
    if (!force && _growthCache != null) return _growthCache!;
    try {
      _growthCache = await _meteo.fetchGrowthEstimate();
    } catch (_) {
      _growthCache = DemoData.growth;
    }
    return _growthCache!;
  }

  GrowthOverview getGrowthCached() => _growthCache ?? DemoData.growth;

  PlantScanResult getScanResultCached() => DemoData.scanResult;

  Future<PlantScanResult> identifyFromFile(File file) =>
      _plantNet.identifyPlant(file);

  CultivationHub? hubById(String id) {
    final hubs = _hubsCache ?? DemoData.hubs;
    try {
      return hubs.firstWhere((h) => h.id == id);
    } catch (_) {
      return null;
    }
  }
}
