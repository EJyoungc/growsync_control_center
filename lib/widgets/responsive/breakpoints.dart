import 'package:flutter/material.dart';

abstract final class Breakpoints {
  static const double compact = 400;
  static const double mobile = 600;
  static const double tablet = 1100;

  static double widthOf(BuildContext context) => MediaQuery.sizeOf(context).width;

  static bool isCompact(BuildContext context) => widthOf(context) < compact;

  static bool isMobile(BuildContext context) => widthOf(context) < mobile;

  static bool isTablet(BuildContext context) {
    final w = widthOf(context);
    return w >= mobile && w < tablet;
  }

  static bool isDesktop(BuildContext context) => widthOf(context) >= tablet;

  /// Prefer this over ad-hoc `width > 800` checks in feature screens.
  static bool isWide(BuildContext context) => widthOf(context) >= 800;

  static double pagePadding(BuildContext context) {
    final w = widthOf(context);
    if (w >= tablet) return 32;
    if (w >= mobile) return 24;
    if (w >= compact) return 16;
    return 12;
  }

  static double maxContentWidth(BuildContext context) {
    if (isDesktop(context)) return 1400;
    if (isTablet(context)) return 960;
    return double.infinity;
  }

  static int progressCardColumns(BuildContext context) {
    if (isCompact(context)) return 1;
    return 2;
  }

  static int detectionColumns(BuildContext context) {
    if (isCompact(context)) return 1;
    return 2;
  }
}
