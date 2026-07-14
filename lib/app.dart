import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'features/shell/main_shell.dart';
import 'features/splash/splash_screen.dart';
import 'theme/theme.dart';

class GrowSyncApp extends StatelessWidget {
  const GrowSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Growsync Control Center',
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      theme: buildGrowSyncTheme(),
      home: const SplashScreen(),
      routes: {
        '/shell': (_) => const MainShell(),
      },
    );
  }
}
