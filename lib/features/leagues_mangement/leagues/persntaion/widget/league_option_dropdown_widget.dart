import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';

class LeagueDropdownOptionItem {
  const LeagueDropdownOptionItem({
    required this.value,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String value;
  final String title;
  final String subtitle;
  final IconData icon;
}

class LeagueOptionDropdownWidget extends StatelessWidget {
  const LeagueOptionDropdownWidget({
    super.key,
    required this.selectedValue,
    required this.options,
    required this.onChanged,
  });

  final String selectedValue;
  final List<LeagueDropdownOptionItem> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final currentValue = options.any((o) => o.value == selectedValue)
        ? selectedValue
        : options.first.value;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isDark ? colors.borderSubtle : const Color(0xffE2E4EC),
          width: 1,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue,
          isExpanded: true,
          dropdownColor: colors.surface,
          borderRadius: BorderRadius.circular(12.r),
          elevation: 2,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: colors.textSecondary,
            size: 22.sp,
          ),
          selectedItemBuilder: (context) {
            return options.map((opt) {
              return Row(
                children: [
                  Container(
                    width: 30.w,
                    height: 30.w,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      opt.icon,
                      size: 16.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  10.w.horizontalSpace,
                  Expanded(
                    child: AutoSizeTextWidget(
                      text: opt.title,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      colorText: colors.textTitle,
                      maxLines: 1,
                    ),
                  ),
                ],
              );
            }).toList();
          },
          items: options.map((opt) {
            final isSelected = opt.value == currentValue;
            return DropdownMenuItem<String>(
              value: opt.value,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Row(
                  children: [
                    Container(
                      width: 30.w,
                      height: 30.w,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryColor.withValues(alpha: 0.12)
                            : colors.nestedSurface,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        opt.icon,
                        size: 16.sp,
                        color: isSelected
                            ? AppColors.primaryColor
                            : colors.textSecondary,
                      ),
                    ),
                    10.w.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AutoSizeTextWidget(
                            text: opt.title,
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w700,
                            colorText: isSelected
                                ? AppColors.primaryColor
                                : colors.textTitle,
                            maxLines: 1,
                          ),
                          2.h.verticalSpace,
                          AutoSizeTextWidget(
                            text: opt.subtitle,
                            fontSize: 9.5.sp,
                            colorText: colors.textMuted,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_rounded,
                        size: 18.sp,
                        color: AppColors.primaryColor,
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ),
    );
  }
}
