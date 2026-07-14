import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../data/models/models.dart';
import '../../data/repositories/farm_repository.dart';
import '../../theme/colors.dart';
import '../../theme/radii.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_panel.dart';
import '../../widgets/glass/progress_ring.dart';
import '../../widgets/responsive/breakpoints.dart';
import '../crop_overview/crop_overview_screen.dart';
import '../shell/main_shell.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.repository});

  final FarmRepository repository;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  FarmStats? _stats;
  List<TodayActivity> _activities = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stats = await widget.repository.getFarmStats();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _activities = List.of(stats.todayActivities);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    final pad = Breakpoints.pagePadding(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShellHeader(
          title: 'Farm Stats',
          trailing: GlassIconButton(
            icon: LucideIcons.refreshCw,
            onPressed: _load,
          ),
        ),
        Expanded(
          child: _loading || stats == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: EdgeInsets.fromLTRB(pad, 0, pad, 16),
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final narrow = Breakpoints.isCompact(context) ||
                            constraints.maxWidth < 420;
                        final landBlock = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Farming Land',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${stats.totalLandHa.toStringAsFixed(1)} Ha.',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: narrow ? 32 : 40,
                                ),
                              ),
                            ),
                          ],
                        );
                        final workers = GlassPanel(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                LucideIcons.user,
                                size: 14,
                                color: AppColors.accentBlue,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${stats.maleWorkerPercent}%',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(
                                LucideIcons.user,
                                size: 14,
                                color: AppColors.accentOrange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${stats.femaleWorkerPercent}%',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                        if (narrow) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              landBlock,
                              const SizedBox(height: 12),
                              workers,
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: landBlock),
                            workers,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final stack =
                            Breakpoints.progressCardColumns(context) == 1 ||
                                constraints.maxWidth < 520;
                        final cards = [
                          for (final c in stats.progressCards)
                            _ProgressCard(
                              title: c.title,
                              status: c.statusLabel,
                              progress: c.progress,
                              onDetails: () => _openCrop(c.id),
                            ),
                        ];
                        if (stack) {
                          return Column(
                            children: [
                              for (var i = 0; i < cards.length; i++) ...[
                                if (i > 0) const SizedBox(height: 12),
                                cards[i],
                              ],
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < cards.length; i++) ...[
                              if (i > 0) const SizedBox(width: 12),
                              Expanded(child: cards[i]),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Today Activities',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlassPanel(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      child: Column(
                        children: List.generate(_activities.length, (i) {
                          final a = _activities[i];
                          return InkWell(
                            onTap: () async {
                              await widget.repository
                                  .setActivityDone(a.id, !a.done);
                              await _load();
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  Icon(
                                    a.done
                                        ? LucideIcons.checkSquare
                                        : LucideIcons.square,
                                    color: a.done
                                        ? AppColors.accentGold
                                        : AppColors.textSecondary,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      a.title,
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 14,
                                        decoration: a.done
                                            ? TextDecoration.lineThrough
                                            : null,
                                        decorationColor: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  void _openCrop(String hubId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CropOverviewScreen(
          repository: widget.repository,
          hubId: hubId,
          title: 'Potato Crop Overview',
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.title,
    required this.status,
    required this.progress,
    required this.onDetails,
  });

  final String title;
  final String status;
  final double progress;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: YellowProgressRing(
              progress: progress,
              size: Breakpoints.isCompact(context) ? 64 : 78,
              child: Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.accentGold,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            status,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Flexible(
                child: Text(
                  'See Details',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              GlassIconButton(
                icon: LucideIcons.arrowRight,
                size: 34,
                iconSize: 16,
                onPressed: onDetails,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
