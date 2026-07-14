import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../theme/colors.dart';
import '../../theme/radii.dart';
import '../responsive/breakpoints.dart';

class FloatingGlassNavBar extends StatelessWidget {
  const FloatingGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    LucideIcons.home,
    LucideIcons.sprout,
    LucideIcons.scanLine,
    LucideIcons.layoutGrid,
  ];

  @override
  Widget build(BuildContext context) {
    final compact = Breakpoints.isCompact(context);
    final hPad = compact ? 12.0 : 24.0;
    final itemSize = compact ? 42.0 : 48.0;

    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                height: compact ? 60 : 68,
                constraints: BoxConstraints(
                  maxWidth: Breakpoints.isDesktop(context) ? 420 : 360,
                ),
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18),
                decoration: BoxDecoration(
                  color: AppColors.forestDeep.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(color: AppColors.glassBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(_items.length, (i) {
                    final active = i == currentIndex;
                    return _NavItem(
                      icon: _items[i],
                      active: active,
                      size: itemSize,
                      onTap: () => onTap(i),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.active,
    required this.onTap,
    required this.size,
  });

  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? AppColors.navActiveBg : Colors.transparent,
        ),
        child: Icon(
          icon,
          size: size * 0.46,
          color: active ? AppColors.textPrimary : AppColors.navInactive,
        ),
      ),
    );
  }
}
