import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../theme/colors.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_panel.dart';
import '../../widgets/glass/scenic_background.dart';
import '../../widgets/responsive/breakpoints.dart';
import 'device_screens.dart';

class DevicesHomeScreen extends StatelessWidget {
  const DevicesHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pad = Breakpoints.pagePadding(context);

    return ScenicBackground(
      assetPath: 'assets/bg/forest_mist.jpg',
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
            children: [
              Row(
                children: [
                  GlassIconButton(
                    icon: LucideIcons.arrowLeft,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Controllers',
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
              const SizedBox(height: 12),
              const Text(
                'Connect your GrowSync ESP32 controllers locally over Bluetooth or remotely via MQTT. Available on Windows, macOS, Linux, Android, and iOS.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              GlassPanel(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MainGate()),
                  );
                },
                child: const Row(
                  children: [
                    Icon(LucideIcons.bluetooth, color: AppColors.accentEmerald, size: 28),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Local BLE Control',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Scan, connect, pump & irrigation schedule',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassPanel(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MqttDashboardScreen()),
                  );
                },
                child: const Row(
                  children: [
                    Icon(LucideIcons.cloud, color: AppColors.accentBlue, size: 28),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cloud MQTT Control',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Remote telemetry & pump over HiveMQ',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(LucideIcons.chevronRight, color: AppColors.textMuted),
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
