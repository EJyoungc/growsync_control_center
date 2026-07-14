import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'colors.dart';
import 'typography.dart';

ThemeData buildGrowSyncTheme() {
  return ThemeData.dark().copyWith(
    scaffoldBackgroundColor: AppColors.forestDeep,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accentEmerald,
      brightness: Brightness.dark,
      primary: AppColors.accentEmerald,
      secondary: AppColors.accentGold,
      surface: AppColors.forestDeep,
    ),
    textTheme: AppTypography.textTheme(),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    dividerColor: AppColors.glassBorder,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.forestDeep.withValues(alpha: 0.95),
      contentTextStyle: const TextStyle(color: AppColors.textPrimary),
    ),
  );
}
