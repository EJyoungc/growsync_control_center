class CultivationHub {
  const CultivationHub({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.areaHa,
    required this.activityCount,
    this.location = 'Anatolia, Türkiye',
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageAsset;
  final double areaHa;
  final int activityCount;
  final String location;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'imageAsset': imageAsset,
        'areaHa': areaHa,
        'activityCount': activityCount,
        'location': location,
      };

  factory CultivationHub.fromJson(Map<String, dynamic> json) => CultivationHub(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        imageAsset: json['imageAsset'] as String? ?? 'assets/hubs/hub_potato.jpg',
        areaHa: (json['areaHa'] as num).toDouble(),
        activityCount: json['activityCount'] as int? ?? 0,
        location: json['location'] as String? ?? 'Anatolia, Türkiye',
      );
}

class TodayActivity {
  const TodayActivity({
    required this.id,
    required this.title,
    required this.done,
  });

  final String id;
  final String title;
  final bool done;
}

class CropProgressCard {
  const CropProgressCard({
    required this.id,
    required this.title,
    required this.statusLabel,
    required this.progress,
  });

  final String id;
  final String title;
  final String statusLabel;
  final double progress;
}

class FarmStats {
  const FarmStats({
    required this.totalLandHa,
    required this.maleWorkerPercent,
    required this.femaleWorkerPercent,
    required this.progressCards,
    required this.todayActivities,
  });

  final double totalLandHa;
  final int maleWorkerPercent;
  final int femaleWorkerPercent;
  final List<CropProgressCard> progressCards;
  final List<TodayActivity> todayActivities;
}

class WeatherPoint {
  const WeatherPoint({
    required this.label,
    required this.temperatureC,
    required this.rainfallMm,
    required this.windKmh,
  });

  final String label;
  final double temperatureC;
  final double rainfallMm;
  final double windKmh;
}

class WeatherInsight {
  const WeatherInsight({
    required this.recommendations,
  });

  final List<String> recommendations;
}

class GrowthPoint {
  const GrowthPoint({
    required this.day,
    required this.heightCm,
  });

  final int day;
  final double heightCm;
}

class GrowthOverview {
  const GrowthOverview({
    required this.plantAgeDays,
    required this.daysToHarvest,
    required this.points,
    required this.highlightDay,
  });

  final int plantAgeDays;
  final int daysToHarvest;
  final List<GrowthPoint> points;
  final int highlightDay;
}

class ScanDetection {
  const ScanDetection({
    required this.title,
    required this.detail,
    required this.iconName,
  });

  final String title;
  final String detail;
  final String iconName;
}

class PlantScanResult {
  const PlantScanResult({
    this.imageAsset,
    this.imagePath,
    required this.detections,
  });

  final String? imageAsset;
  final String? imagePath;
  final List<ScanDetection> detections;
}
