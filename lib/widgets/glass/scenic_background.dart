import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class ScenicBackground extends StatelessWidget {
  const ScenicBackground({
    super.key,
    required this.assetPath,
    required this.child,
    this.scrimOpacity = 0.45,
  });

  final String assetPath;
  final Widget child;
  final double scrimOpacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          assetPath,
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.forestDeep.withValues(alpha: scrimOpacity * 0.7),
                AppColors.forestDeep.withValues(alpha: scrimOpacity + 0.15),
                AppColors.forestDeep.withValues(alpha: 0.75),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
