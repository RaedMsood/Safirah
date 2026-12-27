import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_theme_colors.dart';

class MatchHeaderButtonWidget extends StatelessWidget {
  final Widget icon;
  final VoidCallback onTap;

  const MatchHeaderButtonWidget({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    return Container(
      width: 36.r,
      height: 36.r,
      decoration: BoxDecoration(
        color: colors.surface,
        shape: BoxShape.circle,
        border: isDark
            ? Border.all(color: colors.borderSubtle, width: 0.8)
            : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Center(child: icon),
        ),
      ),
    );
  }
}
