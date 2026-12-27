import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/radio_widget.dart';
import '../riverpod/setting_riverpod.dart';

class ThemeModeBottomSheet extends ConsumerWidget {
  const ThemeModeBottomSheet({super.key});

  static String labelFor(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'الوضع الفاتح';
      case ThemeMode.dark:
        return 'الوضع الليلي';
      case ThemeMode.system:
        return 'تلقائي (حسب النظام)';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMode = ref.watch(themeModeProvider);
    final controller = ref.read(themeModeProvider.notifier);
    final colors = context.appColors;

    final options = <(ThemeMode, String, IconData)>[
      (ThemeMode.system, 'تلقائي (حسب النظام)', Icons.brightness_auto_rounded),
      (ThemeMode.light, 'الوضع الفاتح', Icons.light_mode_rounded),
      (ThemeMode.dark, 'الوضع الليلي', Icons.dark_mode_rounded),
    ];

    return Padding(
      padding: EdgeInsets.all(12.sp),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8.h,
        children: options.map((item) {
          final (mode, title, iconData) = item;
          final isSelected = currentMode == mode;

          return InkWell(
            borderRadius: BorderRadius.circular(12.r),
            onTap: () async {
              await controller.setThemeMode(mode);
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: Container(
              height: 48.h,
              decoration: BoxDecoration(
                color: colors.nestedSurface,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isSelected
                      ? colors.primary
                      : (context.isDarkMode
                          ? colors.border.withValues(alpha: 0.45)
                          : Colors.transparent),
                  width: 1,
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        iconData,
                        size: 18.sp,
                        color: isSelected
                            ? colors.primary
                            : (context.isDarkMode
                                ? colors.iconAccent
                                : colors.iconPrimary),
                      ),
                      10.w.horizontalSpace,
                      AutoSizeTextWidget(
                        text: title,
                        fontSize: 12.sp,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        colorText: colors.textTitle,
                      ),
                    ],
                  ),
                  RadioWidget(selected: isSelected),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
