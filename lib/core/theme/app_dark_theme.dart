import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_theme_colors.dart';

/// لوحة ألوان الوضع الليلي (Dark Mode) المعتمدة في التطبيق
class AppDarkColors {
  AppDarkColors._();

  // الألوان الأساسية من التصميم
  static const Color background = Color(0xFF080C14); // خلفية الشاشات (المستوى 0)
  static const Color surface = Color(0xFF151E22); // الكروت والحقول والزر الثانوي (المستوى 1)
  static const Color nestedSurface = Color(0xFF080C14); // الطبقات والأزرار داخل الكروت (المستوى 2)
  static const Color primary = Color(0xFFCA9A2C); // اللون الأساسي الذهبي
  static const Color textPrimary = Color(0xFFFFFFFF); // النصوص والأيقونات الأساسية

  // لون الحدود والخطوط الفاصلة
  static const Color border = Color(0xFF757575); // للحدود والخطوط الفاصلة #757575

  // ألوان شارات الحالة (من توكنز فيقما)
  static const Color statusWarningBg = Color(0xFFFFFBEB);
  static const Color statusWarningBorder = Color(0xFFFFE8A3);
  static const Color statusWarningText = Color(0xFFE5A000);
}

/// إعدادات الثيم الليلي للتطبيق
class AppDarkTheme {
  AppDarkTheme._();

  // مطابق لاسم الخط المسجل في pubspec.yaml
  static const String fontFamily = 'IBMPlexSansArabic';

  /// Cached singleton Dark ThemeData so MaterialApp never rebuilds/re-diffs it.
  static final ThemeData theme = _buildTheme();

  static ThemeData _buildTheme() {
    const colorScheme = ColorScheme.dark(
      primary: AppDarkColors.primary,
      onPrimary: AppDarkColors.textPrimary,
      secondary: AppDarkColors.primary,
      onSecondary: AppDarkColors.textPrimary,
      surface: AppDarkColors.surface,
      onSurface: AppDarkColors.textPrimary,
      outline: AppDarkColors.border,
      outlineVariant: Color(0xFF2A363C),
      surfaceContainerLowest: AppDarkColors.nestedSurface,
      surfaceContainerLow: AppDarkColors.background,
      surfaceContainer: AppDarkColors.surface,
      surfaceContainerHigh: Color(0xFF1B262C),
      surfaceContainerHighest: Color(0xFF233038),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppDarkColors.background,
      canvasColor: AppDarkColors.background,
      cardColor: AppDarkColors.surface,
      dividerColor: AppDarkColors.border,
      splashColor: AppDarkColors.primary.withValues(alpha: 0.12),
      highlightColor: AppDarkColors.primary.withValues(alpha: 0.12),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppDarkColors.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppDarkColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppDarkColors.textPrimary),
        actionsIconTheme: IconThemeData(color: AppDarkColors.textPrimary),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: AppDarkColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: AppDarkColors.background,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppDarkColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppDarkColors.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppDarkColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: Color(0xFFD0D5DD),
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppDarkColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: AppDarkColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppDarkColors.surface,
        surfaceTintColor: Colors.transparent,
        textStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppDarkColors.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppDarkColors.border, width: 0.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppDarkColors.primary,
          foregroundColor: AppDarkColors.textPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppDarkColors.nestedSurface,
          foregroundColor: AppDarkColors.textPrimary,
          side: const BorderSide(color: AppDarkColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppDarkColors.primary,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppDarkColors.surface,
        hintStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppDarkColors.textPrimary,
        ),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppDarkColors.textPrimary,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppDarkColors.primary, width: 1),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelPadding: const EdgeInsets.symmetric(horizontal: 12),
        dividerColor: AppDarkColors.border,
        labelColor: AppDarkColors.primary,
        unselectedLabelColor: AppDarkColors.textPrimary,
        indicatorColor: AppDarkColors.primary,
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) {
            return AppDarkColors.primary.withValues(alpha: 0.12);
          },
        ),
        unselectedLabelStyle: const TextStyle(fontFamily: fontFamily),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
        ),
        indicatorSize: TabBarIndicatorSize.label,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(width: 2, color: AppDarkColors.primary),
          insets: EdgeInsets.symmetric(vertical: 10),
        ),
        dividerHeight: 0.5,
        tabAlignment: TabAlignment.start,
      ),
      iconTheme: const IconThemeData(color: AppDarkColors.primary),
      dividerTheme: const DividerThemeData(
        color: AppDarkColors.border,
        thickness: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppDarkColors.textPrimary;
          }
          return AppDarkColors.border;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppDarkColors.primary;
          }
          return AppDarkColors.nestedSurface;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppDarkColors.primary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppDarkColors.textPrimary),
        side: const BorderSide(color: AppDarkColors.border, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppDarkColors.primary;
          }
          return AppDarkColors.border;
        }),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppThemeColors.dark,
      ],
    );
  }

  /// ستايل جاهز للزر الثانوي (مثل زر "عودة": خلفية #151E22 ونص #CA9A2C)
  static final ButtonStyle secondaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: AppDarkColors.surface,
    foregroundColor: AppDarkColors.primary,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  );
}
