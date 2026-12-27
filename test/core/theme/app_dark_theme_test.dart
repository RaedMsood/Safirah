import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safirah/core/theme/theme.dart';

void main() {
  group('AppDarkColors & AppDarkTheme specification', () {
    test('defines exact 3-layer palette and semantic tokens', () {
      expect(AppDarkColors.background, const Color(0xFF080C14));
      expect(AppDarkColors.surface, const Color(0xFF151E22));
      expect(AppDarkColors.nestedSurface, const Color(0xFF080C14));
      expect(AppDarkColors.primary, const Color(0xFFCA9A2C));
      expect(AppDarkColors.textPrimary, const Color(0xFFFFFFFF));
      expect(AppDarkColors.border, const Color(0xFF757575));
      expect(AppDarkColors.statusWarningBg, const Color(0xFFFFFBEB));
      expect(AppDarkColors.statusWarningBorder, const Color(0xFFFFE8A3));
      expect(AppDarkColors.statusWarningText, const Color(0xFFE5A000));
    });

    test('AppDarkTheme.theme matches Material 3 dark theme requirements', () {
      final theme = AppDarkTheme.theme;

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppDarkColors.background);
      expect(theme.canvasColor, AppDarkColors.background);
      expect(theme.cardColor, AppDarkColors.surface);
      expect(theme.dividerColor, AppDarkColors.border);
      expect(theme.appBarTheme.backgroundColor, AppDarkColors.background);
      expect(theme.appBarTheme.foregroundColor, AppDarkColors.textPrimary);
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.inputDecorationTheme.fillColor, AppDarkColors.surface);
      expect(theme.iconTheme.color, AppDarkColors.primary);
      expect(theme.dividerTheme.color, AppDarkColors.border);
      expect(theme.extension<AppThemeColors>(), AppThemeColors.dark);
    });

    test('lightTheme preserves Light Mode and provides AppThemeColors.light',
        () {
      expect(lightTheme.brightness, Brightness.light);
      expect(lightTheme.extension<AppThemeColors>(), AppThemeColors.light);
    });

    testWidgets('context.appColors resolves light and dark tokens cleanly',
        (tester) async {
      late AppThemeColors resolvedLight;
      late bool lightIsDark;

      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          darkTheme: AppDarkTheme.theme,
          themeMode: ThemeMode.light,
          home: Builder(
            builder: (context) {
              resolvedLight = context.appColors;
              lightIsDark = context.isDarkMode;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(lightIsDark, isFalse);
      expect(resolvedLight.background, AppThemeColors.light.background);
      expect(resolvedLight.surface, AppThemeColors.light.surface);

      late AppThemeColors resolvedDark;
      late bool darkIsDark;

      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          darkTheme: AppDarkTheme.theme,
          themeMode: ThemeMode.dark,
          home: Builder(
            builder: (context) {
              resolvedDark = context.appColors;
              darkIsDark = context.isDarkMode;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(darkIsDark, isTrue);
      expect(resolvedDark.background, AppDarkColors.background);
      expect(resolvedDark.surface, AppDarkColors.surface);
      expect(resolvedDark.nestedSurface, AppDarkColors.nestedSurface);
      expect(resolvedDark.primary, AppDarkColors.primary);
      expect(resolvedDark.textPrimary, AppDarkColors.textPrimary);
      expect(resolvedDark.border, AppDarkColors.border);
    });
  });
}
