import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/services/api_config.dart';
import '../../theme/colors.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_panel.dart';
import '../../widgets/glass/outlined_glass_cta.dart';
import '../../widgets/glass/scenic_background.dart';
import '../../widgets/responsive/breakpoints.dart';

class ApiSettingsScreen extends StatefulWidget {
  const ApiSettingsScreen({super.key});

  @override
  State<ApiSettingsScreen> createState() => _ApiSettingsScreenState();
}

class _ApiSettingsScreenState extends State<ApiSettingsScreen> {
  final _owCtrl = TextEditingController();
  final _pnCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lonCtrl = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ow = await ApiConfig.instance.openWeatherApiKey();
    final pn = await ApiConfig.instance.plantNetApiKey();
    final loc = await ApiConfig.instance.farmLocation();
    if (!mounted) return;
    setState(() {
      _owCtrl.text = ow ?? '';
      _pnCtrl.text = pn ?? '';
      _latCtrl.text = loc.lat.toStringAsFixed(4);
      _lonCtrl.text = loc.lon.toStringAsFixed(4);
      _loading = false;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await ApiConfig.instance.setOpenWeatherApiKey(_owCtrl.text);
    await ApiConfig.instance.setPlantNetApiKey(_pnCtrl.text);
    final lat = double.tryParse(_latCtrl.text) ?? ApiConfig.defaultLat;
    final lon = double.tryParse(_lonCtrl.text) ?? ApiConfig.defaultLon;
    final loc = await ApiConfig.instance.farmLocation();
    await ApiConfig.instance.setFarmLocation(
      lat: lat,
      lon: lon,
      label: loc.label,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API settings saved')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _owCtrl.dispose();
    _pnCtrl.dispose();
    _latCtrl.dispose();
    _lonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = Breakpoints.pagePadding(context);
    return ScenicBackground(
      assetPath: 'assets/bg/forest_mist.jpg',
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
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'API Settings',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: EdgeInsets.fromLTRB(pad, 0, pad, 24),
                        children: [
                          GlassPanel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Free API keys power live farm data. Keys stay on this device.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _field(
                                  'OpenWeather API key',
                                  _owCtrl,
                                  hint: 'Required for weather charts & insights',
                                ),
                                TextButton(
                                  onPressed: () => launchUrl(
                                    Uri.parse(
                                      'https://home.openweathermap.org/users/sign_up',
                                    ),
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: const Text('Get free OpenWeather key'),
                                ),
                                const SizedBox(height: 8),
                                _field(
                                  'PlantNet API key',
                                  _pnCtrl,
                                  hint: 'Required for plant leaf scan ID',
                                ),
                                TextButton(
                                  onPressed: () => launchUrl(
                                    Uri.parse('https://my.plantnet.org/'),
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: const Text('Get free PlantNet key'),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _field('Latitude', _latCtrl),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _field('Longitude', _lonCtrl),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedGlassCta(
                            label: _saving ? 'SAVING…' : 'SAVE SETTINGS',
                            onPressed: _saving ? null : _save,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              filled: true,
              fillColor: Colors.black.withValues(alpha: 0.25),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.glassBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.glassBorder),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
