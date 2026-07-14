import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/repositories/farm_repository.dart';
import '../../theme/colors.dart';
import '../../widgets/glass/glass_panel.dart';
import '../../widgets/responsive/breakpoints.dart';
import '../devices/devices_home_screen.dart';
import '../settings/api_settings_screen.dart';
import '../shell/main_shell.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({
    super.key,
    required this.repository,
    this.onApisChanged,
  });

  final FarmRepository repository;
  final VoidCallback? onApisChanged;

  @override
  Widget build(BuildContext context) {
    final pad = Breakpoints.pagePadding(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ShellHeader(title: 'Menu'),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 16),
                children: [
                  GlassPanel(
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.glassBorder),
                            image: const DecorationImage(
                              image: AssetImage('assets/GrowSync.png'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'GrowSync Grower',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 17,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Growsync Control Center · v1.0.2',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _MenuTile(
                    icon: LucideIcons.bluetooth,
                    title: 'Controllers / Devices',
                    subtitle: 'BLE local & MQTT cloud control',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DevicesHomeScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  _MenuTile(
                    icon: LucideIcons.key,
                    title: 'API Settings',
                    subtitle: 'OpenWeather, PlantNet, farm coordinates',
                    onTap: () async {
                      final ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => const ApiSettingsScreen(),
                        ),
                      );
                      if (ok == true) onApisChanged?.call();
                    },
                  ),
                  const SizedBox(height: 10),
                  _MenuTile(
                    icon: LucideIcons.info,
                    title: 'About GrowSync',
                    subtitle: 'Techlink360 · support & credits',
                    onTap: () => _showAbout(context),
                  ),
                  const SizedBox(height: 10),
                  _MenuTile(
                    icon: LucideIcons.facebook,
                    title: 'Techlink360 on Facebook',
                    subtitle: 'Community & updates',
                    onTap: () async {
                      final uri = Uri.parse('https://web.facebook.com/tlink360');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.forestDeep,
        title: const Text(
          'About GrowSync',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'GrowSync Control Center uses free OpenWeather weather data, '
          'Open-Meteo growth estimates, PlantNet plant ID, and OSM Nominatim '
          'geocoding — plus real BLE/MQTT controller control.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.accentGold, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(LucideIcons.chevronRight, color: AppColors.textMuted, size: 18),
        ],
      ),
    );
  }
}
