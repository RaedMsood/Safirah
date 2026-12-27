import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';

class MatchEventMinuteBadgeWidget extends StatelessWidget {
  final dynamic minute;

  const MatchEventMinuteBadgeWidget({super.key, required this.minute});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final String cleanMinute = minute.toString().replaceAll("'", "");
    return Container(
      width: 28.w,
      height: 28.h,
      decoration: BoxDecoration(
        color: isDark ? colors.nestedSurface : const Color(0xfff1f1f5),
        shape: BoxShape.circle,
        border: isDark
            ? Border.all(color: colors.borderSubtle, width: 0.8)
            : null,
      ),
      alignment: Alignment.center,
      child: AutoSizeTextWidget(
        text: cleanMinute,
        colorText: isDark ? colors.textPrimary : AppColors.fontColor,
        fontWeight: FontWeight.w600,
        fontSize: 10.sp,
      ),
    );
  }
}
