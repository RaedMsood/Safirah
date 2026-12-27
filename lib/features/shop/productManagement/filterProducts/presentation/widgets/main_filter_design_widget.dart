import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_theme_colors.dart';
import '../../../../../../core/widgets/auto_size_text_widget.dart';

class MainFilterDesignWidget extends StatelessWidget {
  final String title;
  final String icon;
  final Color? color;
  final GestureTapCallback onTap;
  final bool border;

  const MainFilterDesignWidget({
    super.key,
    required this.title,
    required this.icon,
    this.color,
    required this.onTap,
    this.border = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8.r),
            border: border
                ? Border.all(
                    color: isDark ? colors.primary : AppColors.secondaryColor,
                    width: 0.8.w,
                  )
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: AutoSizeTextWidget(
                  text: title,
                  colorText: colors.textSecondary,
                  fontSize: 10.8.sp,
                  minFontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              2.w.horizontalSpace,
              Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: SvgPicture.asset(
                  icon,
                  colorFilter: ColorFilter.mode(
                    isDark
                        ? colors.iconPrimary
                        : AppColors.fontColor.withValues(alpha: 0.8),
                    BlendMode.srcIn,
                  ),
                  height: 10.h,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
