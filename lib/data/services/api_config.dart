import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// API keys: dart-define > SharedPreferences (Settings) > assets/config/api_keys.json
class ApiConfig {
  ApiConfig._();
  static final ApiConfig instance = ApiConfig._();

  static const _prefsOw = 'api_openweather_key';
  static const _prefsPn = 'api_plantnet_key';
  static const _prefsLat = 'farm_latitude';
  static const _prefsLon = 'farm_longitude';
  static const _prefsLocLabel = 'farm_location_label';

  static const openWeatherFromEnv =
      String.fromEnvironment('OPENWEATHER_API_KEY', defaultValue: '');
  static const plantNetFromEnv =
      String.fromEnvironment('PLANTNET_API_KEY', defaultValue: '');

  /// Default: Central Anatolia (Konya plains) — common grow region matching brand copy.
  static const defaultLat = 37.8746;
  static const defaultLon = 32.4932;
  static const defaultLocationLabel = 'Anatolia, Türkiye';

  String? _assetOw;
  String? _assetPn;
  bool _assetLoaded = false;

  Future<void> _ensureAssetKeys() async {
    if (_assetLoaded) return;
    _assetLoaded = true;
    try {
      final raw = await rootBundle.loadString('assets/config/api_keys.json');
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _assetOw = (map['openWeatherApiKey'] as String?)?.trim();
      _assetPn = (map['plantNetApiKey'] as String?)?.trim();
    } catch (_) {
      _assetOw = null;
      _assetPn = null;
    }
  }

  Future<String?> openWeatherApiKey() async {
    await _ensureAssetKeys();
    final prefs = await SharedPreferences.getInstance();
    final fromPrefs = prefs.getString(_prefsOw)?.trim();
    if (fromPrefs != null && fromPrefs.isNotEmpty) return fromPrefs;
    if (openWeatherFromEnv.isNotEmpty) return openWeatherFromEnv;
    if (_assetOw != null && _assetOw!.isNotEmpty) return _assetOw;
    return null;
  }

  Future<String?> plantNetApiKey() async {
    await _ensureAssetKeys();
    final prefs = await SharedPreferences.getInstance();
    final fromPrefs = prefs.getString(_prefsPn)?.trim();
    if (fromPrefs != null && fromPrefs.isNotEmpty) return fromPrefs;
    if (plantNetFromEnv.isNotEmpty) return plantNetFromEnv;
    if (_assetPn != null && _assetPn!.isNotEmpty) return _assetPn;
    return null;
  }

  Future<void> setOpenWeatherApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsOw, key.trim());
  }

  Future<void> setPlantNetApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsPn, key.trim());
  }

  Future<({double lat, double lon, String label})> farmLocation() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      lat: prefs.getDouble(_prefsLat) ?? defaultLat,
      lon: prefs.getDouble(_prefsLon) ?? defaultLon,
      label: prefs.getString(_prefsLocLabel) ?? defaultLocationLabel,
    );
  }

  Future<void> setFarmLocation({
    required double lat,
    required double lon,
    required String label,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_prefsLat, lat);
    await prefs.setDouble(_prefsLon, lon);
    await prefs.setString(_prefsLocLabel, label);
  }
}
