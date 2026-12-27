import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../theme/app_theme_colors.dart';

class InkWellButtonWidget extends StatelessWidget {
  final String icon;
  final Color? iconColor;
  final double? height;
  final double? width;
  final VoidCallback onPressed;

  const InkWellButtonWidget({
    super.key,
    required this.onPressed,
    required this.icon,
    this.iconColor,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedColor = iconColor == null
        ? colors.iconPrimary
        : (context.isDarkMode &&
                (iconColor == AppColors.secondaryColor ||
                    iconColor == Colors.black)
            ? colors.iconPrimary
            : iconColor!);

    return InkWell(
      borderRadius: BorderRadius.circular(20.r),
      hoverColor: AppColors.primaryColor.withValues(alpha: 0.4),
      splashColor: AppColors.primaryColor.withValues(alpha: 0.4),
      highlightColor: AppColors.primaryColor.withValues(alpha: 0.4),
      mouseCursor: SystemMouseCursors.click,
      onTap: onPressed,
      child: SvgPicture.asset(
        icon,
        colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
        height: height,
        width: width,
      ),
    );
  }
}
