import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../data/models/models.dart';
import '../../data/repositories/farm_repository.dart';
import '../../data/services/openweather_service.dart';
import '../../theme/colors.dart';
import '../../widgets/charts/glass_bar_chart.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_panel.dart';
import '../../widgets/glass/progress_ring.dart';
import '../../widgets/glass/scenic_background.dart';
import '../../widgets/glass/segmented_toggle.dart';
import '../../widgets/responsive/breakpoints.dart';
import '../scan/scan_result_screen.dart';
import '../settings/api_settings_screen.dart';

class CropOverviewScreen extends StatefulWidget {
  const CropOverviewScreen({
    super.key,
    required this.repository,
    required this.hubId,
    required this.title,
  });

  final FarmRepository repository;
  final String hubId;
  final String title;

  @override
  State<CropOverviewScreen> createState() => _CropOverviewScreenState();
}

class _CropOverviewScreenState extends State<CropOverviewScreen> {
  int _topSegment = 0;
  int _weatherMode = 1;
  bool _loading = true;
  String? _error;
  List<WeatherPoint> _daily = const [];
  List<WeatherPoint> _weekly = const [];
  WeatherInsight _insight = const WeatherInsight(recommendations: []);
  GrowthOverview? _growth;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final weather = await widget.repository.loadWeather(force: true);
      final growth = await widget.repository.loadGrowth(force: true);
      if (!mounted) return;
      setState(() {
        _daily = weather.daily;
        _weekly = weather.weekly;
        _insight = weather.insight;
        _growth = growth;
        _loading = false;
      });
    } on OpenWeatherException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
        _daily = widget.repository.getWeatherCached(weekly: false);
        _weekly = widget.repository.getWeatherCached(weekly: true);
        _insight = widget.repository.getWeatherInsightCached();
        _growth = widget.repository.getGrowthCached();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
        _growth = widget.repository.getGrowthCached();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = Breakpoints.pagePadding(context);
    final desktop = Breakpoints.isDesktop(context);
    final weather = _weatherMode == 0 ? _weekly : _daily;
    final highlight = weather.isEmpty
        ? 0
        : weather.indexWhere((p) => p.temperatureC ==
            weather.map((e) => e.temperatureC).reduce((a, b) => a > b ? a : b));
    final hi = highlight < 0 ? 0 : highlight;
    final growth = _growth ?? widget.repository.getGrowthCached();

    return ScenicBackground(
      assetPath: 'assets/bg/potato_field.jpg',
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 8),
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: LucideIcons.arrowLeft,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    GlassIconButton(
                      icon: LucideIcons.refreshCw,
                      onPressed: _loading ? null : _load,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: pad),
                child: SegmentedToggle(
                  labels: const ['Overview Stats', 'Scan Overview'],
                  selectedIndex: _topSegment,
                  onChanged: (i) {
                    if (i == 1) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ScanResultScreen(
                            repository: widget.repository,
                          ),
                        ),
                      );
                      return;
                    }
                    setState(() => _topSegment = i);
                  },
                ),
              ),
              if (_error != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, 10, pad, 0),
                  child: GlassPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _error!,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () async {
                            final ok = await Navigator.of(context).push<bool>(
                              MaterialPageRoute(
                                builder: (_) => const ApiSettingsScreen(),
                              ),
                            );
                            if (ok == true) _load();
                          },
                          child: const Text('Open API Settings'),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : desktop
                        ? Padding(
                            padding: EdgeInsets.symmetric(horizontal: pad),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ListView(
                                    children: [
                                      _WeatherCard(
                                        weatherMode: _weatherMode,
                                        onModeChanged: (v) =>
                                            setState(() => _weatherMode = v),
                                        labels: weather.map((e) => e.label).toList(),
                                        values: weather
                                            .map((e) => e.temperatureC)
                                            .toList(),
                                        highlight: weather.isEmpty ? null : hi,
                                        tooltipLines: weather.isEmpty
                                            ? const []
                                            : [
                                                weather[hi].label,
                                                'Temp ${weather[hi].temperatureC.toStringAsFixed(1)}°C',
                                                'Rain ${weather[hi].rainfallMm.toStringAsFixed(1)} mm',
                                                'Wind ${weather[hi].windKmh.toStringAsFixed(0)} km/h',
                                              ],
                                      ),
                                      const SizedBox(height: 12),
                                      _InsightCard(
                                        recommendations: _insight.recommendations,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ListView(
                                    children: [
                                      _GrowthCard(growth: growth),
                                      const SizedBox(height: 12),
                                      _HealthTimelineCard(growth: growth),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView(
                            padding: EdgeInsets.fromLTRB(pad, 0, pad, 24),
                            children: [
                              _WeatherCard(
                                weatherMode: _weatherMode,
                                onModeChanged: (v) =>
                                    setState(() => _weatherMode = v),
                                labels: weather.map((e) => e.label).toList(),
                                values:
                                    weather.map((e) => e.temperatureC).toList(),
                                highlight: weather.isEmpty ? null : hi,
                                tooltipLines: weather.isEmpty
                                    ? const []
                                    : [
                                        weather[hi].label,
                                        'Temp ${weather[hi].temperatureC.toStringAsFixed(1)}°C',
                                        'Rain ${weather[hi].rainfallMm.toStringAsFixed(1)} mm',
                                        'Wind ${weather[hi].windKmh.toStringAsFixed(0)} km/h',
                                      ],
                              ),
                              const SizedBox(height: 12),
                              _InsightCard(
                                recommendations: _insight.recommendations,
                              ),
                              const SizedBox(height: 12),
                              _GrowthCard(growth: growth),
                              const SizedBox(height: 12),
                              _HealthTimelineCard(growth: growth),
                            ],
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.weatherMode,
    required this.onModeChanged,
    required this.labels,
    required this.values,
    required this.highlight,
    required this.tooltipLines,
  });

  final int weatherMode;
  final ValueChanged<int> onModeChanged;
  final List<String> labels;
  final List<double> values;
  final int? highlight;
  final List<String> tooltipLines;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Weather Analysis',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              Flexible(
                child: MiniSegmentedToggle(
                  labels: const ['Weekly', 'Daily'],
                  selectedIndex: weatherMode,
                  onChanged: onModeChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Powered by OpenWeather',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: const [
              _LegendDot(color: AppColors.accentGold, label: 'Temperature'),
              _LegendDot(color: AppColors.accentRed, label: 'Rainfall'),
              _LegendDot(color: AppColors.accentBlue, label: 'Wind Speed'),
            ],
          ),
          const SizedBox(height: 12),
          if (values.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No forecast data yet',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            GlassBarChart(
              values: values,
              labels: labels,
              highlightIndex: highlight,
              tooltipBuilder: tooltipLines.isEmpty
                  ? null
                  : (_) => ChartTooltipCard(lines: tooltipLines),
            ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
        ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.recommendations});
  final List<String> recommendations;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Flexible(
                child: Text(
                  'AI Weather Insight',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Icon(LucideIcons.cloudSun, size: 18, color: AppColors.accentGold),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Action Recommendations:',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          if (recommendations.isEmpty)
            const Text(
              'Load OpenWeather data to generate recommendations.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            )
          else
            ...recommendations.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  ', style: TextStyle(color: AppColors.accentLime)),
                    Expanded(
                      child: Text(
                        r,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GrowthCard extends StatelessWidget {
  const _GrowthCard({required this.growth});
  final GrowthOverview growth;

  @override
  Widget build(BuildContext context) {
    final points = growth.points;
    final highlight = points.indexWhere((p) => p.day == growth.highlightDay);
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Growth Rate',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          Text(
            'Day 01 - ${growth.plantAgeDays} Plant Age · Open-Meteo',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const _LegendDot(
                color: AppColors.accentGold,
                label: 'Plant Height (cm)',
              ),
              Text(
                '${growth.plantAgeDays} Days',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GlassBarChart(
            values: points.map((p) => p.heightCm).toList(),
            labels: points.map((p) => '${p.day}').toList(),
            highlightIndex: highlight < 0 ? null : highlight,
            height: 160,
            tooltipBuilder: highlight < 0
                ? null
                : (_) => ChartTooltipCard(
                      lines: [
                        'Day ${points[highlight].day}',
                        'Plant Height: ${points[highlight].heightCm.toStringAsFixed(0)}cm',
                      ],
                    ),
          ),
        ],
      ),
    );
  }
}

class _HealthTimelineCard extends StatelessWidget {
  const _HealthTimelineCard({required this.growth});
  final GrowthOverview growth;

  @override
  Widget build(BuildContext context) {
    final progressed = growth.plantAgeDays;
    return GlassPanel(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '$progressed',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                    const Text(
                      'Days Since Planting',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${growth.daysToHarvest}',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                    const Text(
                      'To Harvest in Days',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SegmentedHealthRing(
            centerLabel: '$progressed Days',
            size: Breakpoints.isCompact(context) ? 120 : 150,
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 14,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _LegendDot(color: AppColors.accentLime, label: 'Seeding'),
              _LegendDot(color: AppColors.accentGold, label: 'Sprout'),
              _LegendDot(color: AppColors.accentOrange, label: 'Maturity'),
              _LegendDot(color: AppColors.textMuted, label: 'Harvest'),
            ],
          ),
        ],
      ),
    );
  }
}
