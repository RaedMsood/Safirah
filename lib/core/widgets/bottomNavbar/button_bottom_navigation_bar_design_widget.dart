import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../theme/app_theme_colors.dart';

class ButtonBottomNavigationBarDesignWidget extends StatelessWidget {
  final Widget child;

  const ButtonBottomNavigationBarDesignWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 14.w,
        ).copyWith(top: 6.h, bottom: 8.h),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(8.r),
            topLeft: Radius.circular(8.r),
          ),
          border: isDark
              ? Border(
                  top: BorderSide(color: colors.borderSubtle, width: 1),
                )
              : null,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .06),
                    blurRadius: 2.r,
                  ),
                ],
        ),
        child: child,
      ),
    );
  }
}
