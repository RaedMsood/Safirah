import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:safirah/core/constants/app_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_colors.dart';
import 'shimmer_widget.dart';

class LogoShimmerWidget extends StatelessWidget {
  const LogoShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Center(
      child: ShimmerWidget(
        baseColor: isDark ? colors.shimmerBase : AppColors.greySwatch.shade200,
        highlightColor:
            isDark ? colors.shimmerHighlight : Colors.grey.shade50,
        child: SvgPicture.asset(AppIcons.logoText),
      ),
    );
  }
}
