import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../data/models/models.dart';
import '../../data/repositories/farm_repository.dart';
import '../../theme/colors.dart';
import '../../widgets/glass/glass_list_card.dart';
import '../../widgets/glass/outlined_glass_cta.dart';
import '../../widgets/responsive/breakpoints.dart';
import '../crop_overview/crop_overview_screen.dart';
import '../shell/main_shell.dart';

class HubListScreen extends StatefulWidget {
  const HubListScreen({
    super.key,
    required this.repository,
    this.locationLabel,
    this.onOpenAlerts,
  });

  final FarmRepository repository;
  final String? locationLabel;
  final VoidCallback? onOpenAlerts;

  @override
  State<HubListScreen> createState() => _HubListScreenState();
}

class _HubListScreenState extends State<HubListScreen> {
  List<CultivationHub> _hubs = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hubs = await widget.repository.getHubs();
    if (!mounted) return;
    setState(() {
      _hubs = hubs;
      _loading = false;
    });
  }

  Future<void> _addHub() async {
    final titleCtrl = TextEditingController();
    final areaCtrl = TextEditingController(text: '1.0');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0A1F10),
        title: const Text('Add Cultivation Hub', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Hub name',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              TextField(
                controller: areaCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Area (ha)',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final title = titleCtrl.text.trim();
    if (title.isEmpty) return;
    final area = double.tryParse(areaCtrl.text) ?? 1;
    await widget.repository.addHub(
      CultivationHub(
        id: 'hub_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        subtitle: 'Created ${DateTime.now().toLocal().toString().split('.').first}',
        imageAsset: 'assets/hubs/hub_potato.jpg',
        areaHa: area,
        activityCount: 0,
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final pad = Breakpoints.pagePadding(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShellHeader(
          showBrand: true,
          locationLabel: widget.locationLabel,
          onBellPressed: widget.onOpenAlerts,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'My Cultivation Hub',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
                ),
              ),
              IconButton(
                onPressed: _load,
                icon: const Icon(
                  LucideIcons.refreshCw,
                  color: AppColors.textPrimary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(pad, 4, pad, 16),
                  itemCount: _hubs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final hub = _hubs[i];
                    return GlassListCard(
                      imageAsset: hub.imageAsset,
                      title: hub.title,
                      subtitle: hub.subtitle,
                      areaLabel: '${hub.areaHa} ha',
                      activityLabel: '${hub.activityCount} Activity',
                      onTap: () {
                        final overviewTitle = switch (hub.id) {
                          'potato' => 'Potato Crop Overview',
                          'apple' => 'Apple Crop Overview',
                          _ => '${hub.title} Overview',
                        };
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CropOverviewScreen(
                              repository: widget.repository,
                              hubId: hub.id,
                              title: overviewTitle,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(pad, 0, pad, 8),
          child: OutlinedGlassCta(
            label: 'ADD CULTIVATION HUB',
            onPressed: _addHub,
          ),
        ),
      ],
    );
  }
}
