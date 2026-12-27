
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_theme_colors.dart';

class RadioDotWidget extends StatelessWidget {
  final bool selected;

  const RadioDotWidget({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final activeColor =
        context.isDarkMode ? colors.primary : const Color(0xFF1E1846);
    final inactiveColor =
        context.isDarkMode ? colors.border : Colors.grey.shade400;

    return Container(
      width: 18.w,
      height: 18.h,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? activeColor : inactiveColor,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 8.w,
        height: 8.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? activeColor : Colors.transparent,
        ),
      ),
    );
  }
}
