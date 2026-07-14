import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 44,
    this.iconSize = 20,
    this.showBadge = false,
    this.badgeColor = AppColors.accentGold,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final bool showBadge;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Material(
                color: AppColors.forestDeep.withValues(alpha: 0.45),
                shape: const CircleBorder(
                  side: BorderSide(color: AppColors.glassBorder),
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPressed,
                  child: Center(
                    child: Icon(icon, size: iconSize, color: AppColors.textPrimary),
                  ),
                ),
              ),
            ),
          ),
          if (showBadge)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.forestDeep, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
