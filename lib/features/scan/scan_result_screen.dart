import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../data/models/models.dart';
import '../../data/repositories/farm_repository.dart';
import '../../data/services/plantnet_service.dart';
import '../../theme/colors.dart';
import '../../theme/radii.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_panel.dart';
import '../../widgets/glass/outlined_glass_cta.dart';
import '../../widgets/responsive/breakpoints.dart';
import '../settings/api_settings_screen.dart';
import '../shell/main_shell.dart';

class ScanResultScreen extends StatefulWidget {
  const ScanResultScreen({super.key, required this.repository});

  final FarmRepository repository;

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  PlantScanResult? _result;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _result = widget.repository.getScanResultCached();
  }

  Future<void> _rescan() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final result = await widget.repository.identifyFromFile(File(picked.path));
      if (!mounted) return;
      setState(() {
        _result = result;
        _busy = false;
      });
    } on PlantNetException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _analyze() async {
    final result = _result;
    if (result == null || result.detections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Run a plant scan first')),
      );
      return;
    }
    final top = result.detections.first;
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
              'AI Recommendations',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Top match: ${top.title}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              '• Confirm identification against local crop records.\n'
              '• Inspect leaves for spots, insects, and moisture stress.\n'
              '• Adjust irrigation using OpenWeather insight on the crop overview.\n'
              '• Re-scan another leaf if confidence is low (${top.detail}).',
              style: const TextStyle(
                color: AppColors.textPrimary,
                height: 1.45,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result ?? widget.repository.getScanResultCached();
    final pad = Breakpoints.pagePadding(context);
    final wideLayout = Breakpoints.isWide(context);

    final body = [
      if (_error != null) ...[
        GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_error!, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
              TextButton(
                onPressed: () async {
                  final ok = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(builder: (_) => const ApiSettingsScreen()),
                  );
                  if (ok == true) setState(() => _error = null);
                },
                child: const Text('Open API Settings'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
      _ScanVisual(imageAsset: result.imageAsset, imagePath: result.imagePath),
      const SizedBox(height: 14),
      OutlinedGlassCta(
        label: _busy ? 'SCANNING…' : 'Rescan Your Plant',
        icon: LucideIcons.scanLine,
        onPressed: _busy ? null : _rescan,
      ),
      const SizedBox(height: 14),
      _DetectionGrid(detections: result.detections),
      const SizedBox(height: 14),
      _AnalyzeButton(onPressed: _analyze),
    ];

    return Column(
      children: [
        ShellHeader(
          title: 'Scan Result',
          trailing: GlassIconButton(
            icon: LucideIcons.info,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Plant ID via PlantNet free API · pick a leaf photo to rescan'),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              ListView(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 16),
                children: wideLayout
                    ? [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: _ScanVisual(
                                imageAsset: result.imageAsset,
                                imagePath: result.imagePath,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 5,
                              child: Column(
                                children: [
                                  if (_error != null) ...[
                                    GlassPanel(
                                      child: Text(
                                        _error!,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  OutlinedGlassCta(
                                    label: _busy ? 'SCANNING…' : 'Rescan Your Plant',
                                    icon: LucideIcons.scanLine,
                                    onPressed: _busy ? null : _rescan,
                                  ),
                                  const SizedBox(height: 14),
                                  _DetectionGrid(detections: result.detections),
                                  const SizedBox(height: 14),
                                  _AnalyzeButton(onPressed: _analyze),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ]
                    : body,
              ),
              if (_busy)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Color(0x66000000),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScanVisual extends StatelessWidget {
  const _ScanVisual({this.imageAsset, this.imagePath});
  final String? imageAsset;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final ImageProvider provider = imagePath != null
        ? FileImage(File(imagePath!))
        : AssetImage(imageAsset ?? 'assets/scan/scan_leaf.jpg');

    return GlassPanel(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image(image: provider, fit: BoxFit.cover),
              CustomPaint(painter: HexGridPainter()),
              const Positioned(
                top: 36,
                left: 48,
                child: _Pin(icon: LucideIcons.bug, color: AppColors.accentOrange),
              ),
              const Positioned(
                top: 70,
                right: 56,
                child: _Pin(icon: LucideIcons.droplets, color: AppColors.accentBlue),
              ),
              const Positioned(
                bottom: 48,
                left: 72,
                child: _Pin(icon: LucideIcons.biohazard, color: AppColors.accentRed),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 8),
        ],
      ),
      child: Icon(icon, size: 16, color: color),
    );
  }
}

class HexGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    const radius = 16.0;
    final hStep = radius * 1.75;
    final vStep = radius * 1.5;
    for (var row = 0; row * vStep < size.height + radius; row++) {
      final y = row * vStep;
      final xOff = row.isEven ? 0.0 : radius * 0.9;
      for (var col = 0; col * hStep < size.width + radius; col++) {
        final x = col * hStep + xOff;
        final path = Path();
        for (var i = 0; i < 6; i++) {
          final angle = (math.pi / 180) * (60 * i - 30);
          final px = x + radius * math.cos(angle);
          final py = y + radius * math.sin(angle);
          if (i == 0) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        path.close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DetectionGrid extends StatelessWidget {
  const _DetectionGrid({required this.detections});
  final List<ScanDetection> detections;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final d in detections)
        GlassPanel(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                d.iconName == 'bug' ? LucideIcons.bug : LucideIcons.biohazard,
                color: AppColors.textPrimary,
                size: 22,
              ),
              const SizedBox(height: 10),
              Text(
                d.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accentLimePill,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  d.detail,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.accentLime,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
    ];

    if (Breakpoints.detectionColumns(context) == 1 || cards.length == 1) {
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
  }
}

class _AnalyzeButton extends StatelessWidget {
  const _AnalyzeButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.forestDeep.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: AppColors.glassBorderStrong),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.wand2, color: AppColors.accentGold, size: 18),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Analyze The Test & Get Ai Recommendations',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
