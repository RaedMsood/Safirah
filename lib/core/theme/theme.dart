import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_theme_colors.dart';

export 'app_dark_theme.dart';
export 'app_theme_colors.dart';

ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColors.scaffoldColor,
  primarySwatch: AppColors.primarySwatch,
  colorScheme: const ColorScheme.light(
    primary: AppColors.primaryColor,
    onPrimary: Colors.white,
    secondary: Color(0xFF1D1750),
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.mainColorFont,
    outline: Color(0xFFE9E8E8),
  ),
  cardColor: Colors.white,
  dividerColor: AppColors.greySwatch.shade200,
  splashColor: AppColors.primaryColor.withValues(alpha: .1),
  highlightColor: AppColors.primaryColor.withValues(alpha: .1),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    foregroundColor: Colors.black,
    elevation: 0.0,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  ),
  tabBarTheme: TabBarThemeData(
    labelPadding: const EdgeInsets.symmetric(horizontal: 12),
    dividerColor: AppColors.fontColor,
    labelColor: Colors.black,
    unselectedLabelColor: AppColors.fontColor,
    indicatorColor: Colors.black,
    overlayColor: WidgetStateProperty.resolveWith<Color?>(
      (Set<WidgetState> states) {
        return AppColors.primaryColor.withValues(alpha: 0.1);
      },
    ),
    unselectedLabelStyle: const TextStyle(fontFamily: "IBMPlexSansArabic"),
    labelStyle: const TextStyle(fontFamily: "IBMPlexSansArabic"),
    indicatorSize: TabBarIndicatorSize.label,
    indicator: const UnderlineTabIndicator(
      borderSide: BorderSide(width: 1.6, color: Colors.black),
      insets: EdgeInsets.symmetric(vertical: 10),
    ),
    dividerHeight: 0.23,
    tabAlignment: TabAlignment.start,
  ),
  fontFamily: 'IBMPlexSansArabic',
  extensions: const <ThemeExtension<dynamic>>[
    AppThemeColors.light,
  ],
);
