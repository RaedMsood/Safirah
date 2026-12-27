import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme_colors.dart';

class SkeletonizerWidget extends StatelessWidget {
  const SkeletonizerWidget({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Skeletonizer(
      effect: ShimmerEffect.raw(
        colors: [
          isDark ? colors.shimmerBase : AppColors.greySwatch.shade200,
          isDark ? colors.shimmerHighlight : Colors.grey.shade100,
        ],
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
        duration: const Duration(seconds: 2),
        tileMode: TileMode.mirror,
      ),
      child: child,
    );
  }
}
