import '../models/models.dart';

abstract final class DemoData {
  static const location = 'Anatolia, Türkiye';

  static const hubs = <CultivationHub>[
    CultivationHub(
      id: 'paddy',
      title: 'Paddy Seeding Plot',
      subtitle: 'Expected sowing date is April 20, 2026.',
      imageAsset: 'assets/hubs/hub_paddy.jpg',
      areaHa: 3.6,
      activityCount: 13,
    ),
    CultivationHub(
      id: 'apple',
      title: 'Organic Apple Plant',
      subtitle: 'Harvest window opens mid-September.',
      imageAsset: 'assets/hubs/hub_apple.jpg',
      areaHa: 8.2,
      activityCount: 21,
    ),
    CultivationHub(
      id: 'potato',
      title: 'Potato Field Zone',
      subtitle: 'Sowing nearly complete — monitor moisture.',
      imageAsset: 'assets/hubs/hub_potato.jpg',
      areaHa: 14.2,
      activityCount: 18,
    ),
  ];

  static const farmStats = FarmStats(
    totalLandHa: 26,
    maleWorkerPercent: 39,
    femaleWorkerPercent: 61,
    progressCards: [
      CropProgressCard(
        id: 'apple',
        title: 'ORGANIC APPLE PLANT',
        statusLabel: 'Harvest 80% Completed',
        progress: 0.80,
      ),
      CropProgressCard(
        id: 'potato',
        title: 'POTATO FIELD ZONE',
        statusLabel: 'Sowing 90% Completed',
        progress: 0.90,
      ),
    ],
    todayActivities: [
      TodayActivity(
        id: '1',
        title: 'Give water to Tomato at 8:00 AM',
        done: true,
      ),
      TodayActivity(
        id: '2',
        title: 'Spray Neem oil at 10 AM',
        done: false,
      ),
      TodayActivity(
        id: '3',
        title: 'Check soil moisture at 11 AM',
        done: false,
      ),
    ],
  );

  static const weatherDaily = <WeatherPoint>[
    WeatherPoint(label: '9AM', temperatureC: 24, rainfallMm: 1.2, windKmh: 10),
    WeatherPoint(label: '10AM', temperatureC: 26, rainfallMm: 0.5, windKmh: 12),
    WeatherPoint(label: '11AM', temperatureC: 28, rainfallMm: 0.0, windKmh: 14),
    WeatherPoint(label: '12PM', temperatureC: 30, rainfallMm: 2.1, windKmh: 15),
    WeatherPoint(label: '1PM', temperatureC: 31, rainfallMm: 3.0, windKmh: 16),
    WeatherPoint(label: '2PM', temperatureC: 32, rainfallMm: 6.8, windKmh: 18),
    WeatherPoint(label: '3PM', temperatureC: 31, rainfallMm: 4.2, windKmh: 17),
    WeatherPoint(label: '4PM', temperatureC: 29, rainfallMm: 2.0, windKmh: 14),
  ];

  static const weatherWeekly = <WeatherPoint>[
    WeatherPoint(label: 'Mon', temperatureC: 27, rainfallMm: 2.0, windKmh: 12),
    WeatherPoint(label: 'Tue', temperatureC: 28, rainfallMm: 1.5, windKmh: 11),
    WeatherPoint(label: 'Wed', temperatureC: 29, rainfallMm: 0.8, windKmh: 13),
    WeatherPoint(label: 'Thu', temperatureC: 30, rainfallMm: 3.2, windKmh: 15),
    WeatherPoint(label: 'Fri', temperatureC: 31, rainfallMm: 4.0, windKmh: 16),
    WeatherPoint(label: 'Sat', temperatureC: 32, rainfallMm: 6.8, windKmh: 18),
    WeatherPoint(label: 'Sun', temperatureC: 30, rainfallMm: 2.5, windKmh: 14),
  ];

  static const weatherInsight = WeatherInsight(
    recommendations: [
      "Increase irrigation before Saturday's heat wave",
      'Delay foliar spray until rainfall drops below 3 mm',
      'Secure young transplants against afternoon wind gusts',
    ],
  );

  static const growth = GrowthOverview(
    plantAgeDays: 83,
    daysToHarvest: 20,
    highlightDay: 15,
    points: [
      GrowthPoint(day: 0, heightCm: 0),
      GrowthPoint(day: 15, heightCm: 8),
      GrowthPoint(day: 30, heightCm: 18),
      GrowthPoint(day: 45, heightCm: 32),
      GrowthPoint(day: 60, heightCm: 48),
      GrowthPoint(day: 75, heightCm: 62),
      GrowthPoint(day: 83, heightCm: 70),
    ],
  );

  static const scanResult = PlantScanResult(
    imageAsset: 'assets/scan/scan_leaf.jpg',
    detections: [
      ScanDetection(
        title: 'BUG INFECTED',
        detail: 'Bug Spread 80% of Plants',
        iconName: 'bug',
      ),
      ScanDetection(
        title: 'BACTERIAL BLIGHT',
        detail: '35% Bacterial leaf blight',
        iconName: 'bacteria',
      ),
    ],
  );
}
