import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../data/repositories/farm_repository.dart';
import '../../data/services/api_config.dart';
import '../../theme/colors.dart';
import '../../widgets/glass/floating_glass_nav_bar.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/scenic_background.dart';
import '../../widgets/responsive/breakpoints.dart';
import '../hubs/hub_list_screen.dart';
import '../menu/menu_screen.dart';
import '../scan/scan_result_screen.dart';
import '../settings/api_settings_screen.dart';
import '../stats/stats_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final _repo = FarmRepository();
  String _locationLabel = ApiConfig.defaultLocationLabel;
  List<String> _alerts = const [];

  static const _backgrounds = [
    'assets/bg/forest_mist.jpg',
    'assets/bg/potato_field.jpg',
    'assets/bg/potato_field.jpg',
    'assets/bg/forest_mist.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final loc = await _repo.refreshLocationLabel();
    if (mounted) setState(() => _locationLabel = loc);
    try {
      final weather = await _repo.loadWeather();
      if (!mounted) return;
      setState(() {
        _locationLabel = weather.locationLabel;
        _alerts = weather.alerts;
      });
    } catch (_) {
      // Weather key may be missing until Settings are filled.
    }
  }

  void _showAlerts() {
    final alerts = _alerts.isEmpty
        ? ['No alerts yet — open Crop Overview after adding an OpenWeather key']
        : _alerts;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.forestDeep,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notifications',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),
            ...alerts.map(
              (a) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(LucideIcons.bell, size: 16, color: AppColors.accentGold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        a,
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
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ApiSettingsScreen()),
                );
              },
              child: const Text('API Settings'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    final pages = [
      HubListScreen(
        repository: _repo,
        locationLabel: _locationLabel,
        onOpenAlerts: _showAlerts,
      ),
      StatsScreen(repository: _repo),
      ScanResultScreen(repository: _repo),
      MenuScreen(repository: _repo, onApisChanged: _bootstrap),
    ];

    return ScenicBackground(
      assetPath: _backgrounds[_index],
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: desktop
              ? _DesktopShell(
                  index: _index,
                  onIndexChanged: (i) => setState(() => _index = i),
                  pages: pages,
                )
              : Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: 88 + MediaQuery.paddingOf(context).bottom,
                        ),
                        child: IndexedStack(index: _index, children: pages),
                      ),
                    ),
                    FloatingGlassNavBar(
                      currentIndex: _index,
                      onTap: (i) => setState(() => _index = i),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _DesktopShell extends StatelessWidget {
  const _DesktopShell({
    required this.index,
    required this.onIndexChanged,
    required this.pages,
  });

  final int index;
  final ValueChanged<int> onIndexChanged;
  final List<Widget> pages;

  @override
  Widget build(BuildContext context) {
    final pad = Breakpoints.pagePadding(context);
    final showCompanion = index == 0 && Breakpoints.widthOf(context) >= 1300;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Breakpoints.maxContentWidth(context),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 0),
                child: showCompanion
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 5, child: pages[0]),
                          const SizedBox(width: 20),
                          Expanded(flex: 6, child: pages[1]),
                        ],
                      )
                    : pages[index],
              ),
            ),
          ),
        ),
        FloatingGlassNavBar(currentIndex: index, onTap: onIndexChanged),
      ],
    );
  }
}

class ShellHeader extends StatelessWidget {
  const ShellHeader({
    super.key,
    this.title,
    this.showBrand = false,
    this.showBack = false,
    this.onBack,
    this.trailing,
    this.locationLabel,
    this.onBellPressed,
  });

  final String? title;
  final bool showBrand;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final String? locationLabel;
  final VoidCallback? onBellPressed;

  @override
  Widget build(BuildContext context) {
    final compact = Breakpoints.isCompact(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Breakpoints.pagePadding(context),
        8,
        Breakpoints.pagePadding(context),
        12,
      ),
      child: Row(
        children: [
          if (showBack)
            GlassIconButton(
              icon: LucideIcons.arrowLeft,
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            )
          else if (showBrand)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GrowSync',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 22 : 26,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.mapPin,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          locationLabel ?? ApiConfig.defaultLocationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: Text(
                title ?? '',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 16 : 18,
                ),
              ),
            ),
          if (showBack) const Spacer(),
          trailing ??
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassIconButton(
                    icon: LucideIcons.bell,
                    showBadge: true,
                    onPressed: onBellPressed,
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: compact ? 38 : 44,
                    height: compact ? 38 : 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.glassBorder),
                      image: const DecorationImage(
                        image: AssetImage('assets/GrowSync.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}
