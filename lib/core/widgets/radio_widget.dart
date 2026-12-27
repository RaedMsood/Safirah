import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme_colors.dart';

class RadioWidget extends StatelessWidget {
  final bool selected;
  final Color? selectedColor;
  final Color? notSelectedColor;
  final double width;
  final double height;

  final bool border;

  const RadioWidget({
    super.key,
    required this.selected,
    this.selectedColor,
    this.border = true,
    this.notSelectedColor,
    this.width = 15.5,
    this.height = 15.5,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final effectiveSelectedColor = selectedColor == null
        ? AppColors.primaryColor
        : (isDark && selectedColor == AppColors.secondaryColor
            ? colors.primary
            : selectedColor!);
    final effectiveNotSelectedColor = notSelectedColor == null
        ? (isDark ? colors.nestedSurface : AppColors.whiteColor)
        : (isDark &&
                (notSelectedColor == Colors.white ||
                    notSelectedColor == AppColors.whiteColor)
            ? colors.nestedSurface
            : notSelectedColor!);

    return Container(
      width: width.w,
      height: height.h,
      decoration: BoxDecoration(
        color: selected ? effectiveSelectedColor : effectiveNotSelectedColor,
        shape: BoxShape.circle,
        border: border
            ? Border.all(
                color: selected
                    ? effectiveSelectedColor.withValues(alpha: .35)
                    : (isDark ? colors.border : const Color(0xFFE3E0F0)),
                width: 2,
              )
            : Border.all(color: Colors.transparent, width: 0),
      ),
      alignment: Alignment.center,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: selected ? 7.w : 0,
        height: selected ? 7.h : 0,
        decoration: const BoxDecoration(
          color: AppColors.whiteColor,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
