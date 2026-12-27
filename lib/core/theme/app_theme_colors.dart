import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_dark_theme.dart';

/// Semantic adaptive color tokens supporting both Light Mode and Dark Mode
/// with the 3-layer visual hierarchy (Level 0 background -> Level 1 surface -> Level 2 nestedSurface).
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  /// Level 0: Scaffold / Screen / AppBar background
  final Color background;

  /// Level 1: Elevated cards, sheets, inputs, secondary buttons
  final Color surface;

  /// Level 2: Nested containers and action buttons placed inside Level 1 cards
  final Color nestedSurface;

  /// Subtle elevated surface for chips, hover states, or pill containers
  final Color surfaceElevated;

  /// Primary brand & active accent color (#CA9A2C)
  final Color primary;

  /// Primary button background (Light: navy #1D1750, Dark: gold #CA9A2C)
  final Color primaryButtonBg;

  /// Primary button foreground text/icon (#FFFFFF)
  final Color primaryButtonFg;

  /// Secondary button background (Light: #FFFFFF, Dark: #151E22)
  final Color secondaryButtonBg;

  /// Secondary button foreground text/icon (Light: #1D1750, Dark: #CA9A2C)
  final Color secondaryButtonFg;

  /// Card action button background (Light: #FFFFFF, Dark: #080C14)
  final Color cardActionBg;

  /// Card action button foreground (Light: #1D1750, Dark: #FFFFFF)
  final Color cardActionFg;

  /// Card action button border (Light: #E9E8E8, Dark: #757575)
  final Color cardActionBorder;

  /// Primary foreground / body text
  final Color textPrimary;

  /// Strongest headline / title text
  final Color textTitle;

  /// Secondary body / subtitle text
  final Color textSecondary;

  /// Muted / caption / placeholder text
  final Color textMuted;

  /// Primary navigation / structural icon color
  final Color iconPrimary;

  /// Metadata / feature accent icon color (#CA9A2C)
  final Color iconAccent;

  /// Muted / inactive icon color
  final Color iconMuted;

  /// Standard border / outline color
  final Color border;

  /// Subtle inner divider / hairline border
  final Color borderSubtle;

  /// Divider line color
  final Color divider;

  /// Card shadow color (transparent in Dark Mode — relies on 3-layer hierarchy)
  final Color shadow;

  /// Active tab / pill / segmented control background
  final Color activeTabBg;

  /// Active tab / pill / segmented control text
  final Color activeTabFg;

  /// Inactive tab / pill background
  final Color inactiveTabBg;

  /// Inactive tab / pill text
  final Color inactiveTabFg;

  /// Default TextField fill color (on Level 0 screen)
  final Color inputFill;

  /// Nested TextField fill color (inside Level 1 card)
  final Color inputFillNested;

  /// Input hint & label color
  final Color inputHint;

  /// Shimmer base color
  final Color shimmerBase;

  /// Shimmer highlight color
  final Color shimmerHighlight;

  /// Status warning pill colors (from Figma tokens)
  final Color statusWarningBg;
  final Color statusWarningBorder;
  final Color statusWarningText;

  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.nestedSurface,
    required this.surfaceElevated,
    required this.primary,
    required this.primaryButtonBg,
    required this.primaryButtonFg,
    required this.secondaryButtonBg,
    required this.secondaryButtonFg,
    required this.cardActionBg,
    required this.cardActionFg,
    required this.cardActionBorder,
    required this.textPrimary,
    required this.textTitle,
    required this.textSecondary,
    required this.textMuted,
    required this.iconPrimary,
    required this.iconAccent,
    required this.iconMuted,
    required this.border,
    required this.borderSubtle,
    required this.divider,
    required this.shadow,
    required this.activeTabBg,
    required this.activeTabFg,
    required this.inactiveTabBg,
    required this.inactiveTabFg,
    required this.inputFill,
    required this.inputFillNested,
    required this.inputHint,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.statusWarningBg,
    required this.statusWarningBorder,
    required this.statusWarningText,
  });

  static const AppThemeColors light = AppThemeColors(
    background: AppColors.scaffoldColor,
    surface: AppColors.whiteColor,
    nestedSurface: Color(0xFFF6F7F9),
    surfaceElevated: Color(0xFFF0EFEF),
    primary: AppColors.primaryColor,
    primaryButtonBg: Color(0xFF1D1750),
    primaryButtonFg: Colors.white,
    secondaryButtonBg: Colors.white,
    secondaryButtonFg: Color(0xFF1D1750),
    cardActionBg: Colors.white,
    cardActionFg: Color(0xFF1D1750),
    cardActionBorder: Color(0xFFE9E8E8),
    textPrimary: AppColors.mainColorFont,
    textTitle: Colors.black,
    textSecondary: AppColors.fontColor,
    textMuted: AppColors.fontColor2,
    iconPrimary: Color(0xFF1D1750),
    iconAccent: AppColors.primaryColor,
    iconMuted: AppColors.fontColor3,
    border: Color(0xFFE9E8E8),
    borderSubtle: Color(0xFFF0EFEF),
    divider: Color(0xFFE9E8E8),
    shadow: Color(0x0F000000),
    activeTabBg: Color(0xFF1D1750),
    activeTabFg: Colors.white,
    inactiveTabBg: Colors.white,
    inactiveTabFg: AppColors.fontColor,
    inputFill: Colors.white,
    inputFillNested: Color(0xFFF8F8F8),
    inputHint: AppColors.fontColor2,
    shimmerBase: Color(0xFFF0EFEF),
    shimmerHighlight: Color(0xFFF8F8F8),
    statusWarningBg: AppDarkColors.statusWarningBg,
    statusWarningBorder: AppDarkColors.statusWarningBorder,
    statusWarningText: AppDarkColors.statusWarningText,
  );

  static const AppThemeColors dark = AppThemeColors(
    background: AppDarkColors.background,
    surface: AppDarkColors.surface,
    nestedSurface: AppDarkColors.nestedSurface,
    surfaceElevated: Color(0xFF1D282E),
    primary: AppDarkColors.primary,
    primaryButtonBg: AppDarkColors.primary,
    primaryButtonFg: AppDarkColors.textPrimary,
    secondaryButtonBg: AppDarkColors.surface,
    secondaryButtonFg: AppDarkColors.primary,
    cardActionBg: AppDarkColors.nestedSurface,
    cardActionFg: AppDarkColors.textPrimary,
    cardActionBorder: AppDarkColors.border,
    textPrimary: AppDarkColors.textPrimary,
    textTitle: AppDarkColors.textPrimary,
    textSecondary: Color(0xFFD0D5DD),
    textMuted: Color(0xFF9CA3AF),
    iconPrimary: AppDarkColors.textPrimary,
    iconAccent: AppDarkColors.primary,
    iconMuted: Color(0xFF9CA3AF),
    border: AppDarkColors.border,
    borderSubtle: Color(0xFF2A363C),
    divider: AppDarkColors.border,
    shadow: Colors.transparent,
    activeTabBg: AppDarkColors.primary,
    activeTabFg: AppDarkColors.textPrimary,
    inactiveTabBg: AppDarkColors.surface,
    inactiveTabFg: AppDarkColors.textPrimary,
    inputFill: AppDarkColors.surface,
    inputFillNested: AppDarkColors.nestedSurface,
    inputHint: Color(0xFF9CA3AF),
    shimmerBase: AppDarkColors.surface,
    shimmerHighlight: Color(0xFF233038),
    statusWarningBg: AppDarkColors.statusWarningBg,
    statusWarningBorder: AppDarkColors.statusWarningBorder,
    statusWarningText: AppDarkColors.statusWarningText,
  );

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? nestedSurface,
    Color? surfaceElevated,
    Color? primary,
    Color? primaryButtonBg,
    Color? primaryButtonFg,
    Color? secondaryButtonBg,
    Color? secondaryButtonFg,
    Color? cardActionBg,
    Color? cardActionFg,
    Color? cardActionBorder,
    Color? textPrimary,
    Color? textTitle,
    Color? textSecondary,
    Color? textMuted,
    Color? iconPrimary,
    Color? iconAccent,
    Color? iconMuted,
    Color? border,
    Color? borderSubtle,
    Color? divider,
    Color? shadow,
    Color? activeTabBg,
    Color? activeTabFg,
    Color? inactiveTabBg,
    Color? inactiveTabFg,
    Color? inputFill,
    Color? inputFillNested,
    Color? inputHint,
    Color? shimmerBase,
    Color? shimmerHighlight,
    Color? statusWarningBg,
    Color? statusWarningBorder,
    Color? statusWarningText,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      nestedSurface: nestedSurface ?? this.nestedSurface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      primary: primary ?? this.primary,
      primaryButtonBg: primaryButtonBg ?? this.primaryButtonBg,
      primaryButtonFg: primaryButtonFg ?? this.primaryButtonFg,
      secondaryButtonBg: secondaryButtonBg ?? this.secondaryButtonBg,
      secondaryButtonFg: secondaryButtonFg ?? this.secondaryButtonFg,
      cardActionBg: cardActionBg ?? this.cardActionBg,
      cardActionFg: cardActionFg ?? this.cardActionFg,
      cardActionBorder: cardActionBorder ?? this.cardActionBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textTitle: textTitle ?? this.textTitle,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconAccent: iconAccent ?? this.iconAccent,
      iconMuted: iconMuted ?? this.iconMuted,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      divider: divider ?? this.divider,
      shadow: shadow ?? this.shadow,
      activeTabBg: activeTabBg ?? this.activeTabBg,
      activeTabFg: activeTabFg ?? this.activeTabFg,
      inactiveTabBg: inactiveTabBg ?? this.inactiveTabBg,
      inactiveTabFg: inactiveTabFg ?? this.inactiveTabFg,
      inputFill: inputFill ?? this.inputFill,
      inputFillNested: inputFillNested ?? this.inputFillNested,
      inputHint: inputHint ?? this.inputHint,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
      statusWarningBg: statusWarningBg ?? this.statusWarningBg,
      statusWarningBorder: statusWarningBorder ?? this.statusWarningBorder,
      statusWarningText: statusWarningText ?? this.statusWarningText,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      nestedSurface: Color.lerp(nestedSurface, other.nestedSurface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryButtonBg: Color.lerp(primaryButtonBg, other.primaryButtonBg, t)!,
      primaryButtonFg: Color.lerp(primaryButtonFg, other.primaryButtonFg, t)!,
      secondaryButtonBg:
          Color.lerp(secondaryButtonBg, other.secondaryButtonBg, t)!,
      secondaryButtonFg:
          Color.lerp(secondaryButtonFg, other.secondaryButtonFg, t)!,
      cardActionBg: Color.lerp(cardActionBg, other.cardActionBg, t)!,
      cardActionFg: Color.lerp(cardActionFg, other.cardActionFg, t)!,
      cardActionBorder:
          Color.lerp(cardActionBorder, other.cardActionBorder, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textTitle: Color.lerp(textTitle, other.textTitle, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconAccent: Color.lerp(iconAccent, other.iconAccent, t)!,
      iconMuted: Color.lerp(iconMuted, other.iconMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      activeTabBg: Color.lerp(activeTabBg, other.activeTabBg, t)!,
      activeTabFg: Color.lerp(activeTabFg, other.activeTabFg, t)!,
      inactiveTabBg: Color.lerp(inactiveTabBg, other.inactiveTabBg, t)!,
      inactiveTabFg: Color.lerp(inactiveTabFg, other.inactiveTabFg, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      inputFillNested: Color.lerp(inputFillNested, other.inputFillNested, t)!,
      inputHint: Color.lerp(inputHint, other.inputHint, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight:
          Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
      statusWarningBg: Color.lerp(statusWarningBg, other.statusWarningBg, t)!,
      statusWarningBorder:
          Color.lerp(statusWarningBorder, other.statusWarningBorder, t)!,
      statusWarningText:
          Color.lerp(statusWarningText, other.statusWarningText, t)!,
    );
  }
}

extension AppThemeColorsContext on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  AppThemeColors get appColors {
    final theme = Theme.of(this);
    return theme.extension<AppThemeColors>() ??
        (theme.brightness == Brightness.dark
            ? AppThemeColors.dark
            : AppThemeColors.light);
  }

  Color adaptiveColor(Color light, Color dark) => isDarkMode ? dark : light;
}
