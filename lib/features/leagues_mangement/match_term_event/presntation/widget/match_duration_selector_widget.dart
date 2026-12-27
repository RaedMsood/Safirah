
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:safirah/core/theme/app_colors.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import 'package:safirah/core/widgets/auto_size_text_widget.dart';

class MatchDurationSelectorWidget extends StatelessWidget {
  const MatchDurationSelectorWidget({
    super.key,
    required this.matchDuration,
    required this.onChanged,
  });

  final int matchDuration;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final accentColor = isDark ? colors.primary : AppColors.secondaryColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AutoSizeTextWidget(
          text: 'مدة الشوط (بالدقائق)',
          fontSize: 12.sp,
          colorText: isDark ? colors.textTitle : AppColors.secondaryColor,
        ),
        12.h.verticalSpace,
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(
              color: isDark ? colors.borderSubtle : Colors.grey.shade300,
            ),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AutoSizeTextWidget(
                text: '$matchDuration دقيقة',
              ),
              Icon(
                Icons.timer_outlined,
                color: isDark ? colors.iconAccent : Colors.black,
              ),
            ],
          ),
        ),
        Slider(
          value: matchDuration.toDouble(),
          min: 1,
          max: 120,
          divisions: 23,
          activeColor: accentColor,
          inactiveColor: isDark ? colors.surfaceElevated : null,
          label: "$matchDuration دقيقة",
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}