import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';

class MatchLineupsCoachRowWidget extends StatelessWidget {
  final String coachName;

  const MatchLineupsCoachRowWidget({
    super.key,
    required this.coachName,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: isDark ? Border.all(color: colors.borderSubtle, width: 1) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.person_pin_rounded,
                color: isDark ? colors.iconAccent : AppColors.secondaryColor,
                size: 24.sp,
              ),
              12.w.horizontalSpace,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AutoSizeTextWidget(
                    text: coachName,
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    colorText: colors.textPrimary,
                  ),
                  2.h.verticalSpace,
                  AutoSizeTextWidget(
                    text: 'المدير الفني',
                    fontSize: 9.sp,
                    fontWeight: FontWeight.w500,
                    colorText: colors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
