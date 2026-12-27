import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';

class MatchStandingsCellWidget extends StatelessWidget {
  final String text;
  final double width;
  final bool isHeader;
  final bool isHighlight;
  final Color? textColor;
  final double? fontSize;
  final FontWeight? fontWeight;

  const MatchStandingsCellWidget({
    super.key,
    required this.text,
    required this.width,
    this.isHeader = false,
    this.isHighlight = false,
    this.textColor,
    this.fontSize,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    if (isHeader) {
      return SizedBox(
        width: width,
        child: AutoSizeTextWidget(
          text: text,
          fontSize: fontSize ?? 10.5.sp,
          fontWeight: fontWeight ?? FontWeight.w500,
          colorText: colors.textMuted,
          textAlign: TextAlign.center,
        ),
      );
    }

    final Color defaultColor = isHighlight
        ? (isDark ? colors.primary : AppColors.secondaryColor)
        : (isDark ? colors.textPrimary : AppColors.fontColor);

    return SizedBox(
      width: width,
      child: AutoSizeTextWidget(
        text: text,
        fontSize: fontSize ?? 11.sp,
        fontWeight: fontWeight ?? FontWeight.w500,
        colorText: (isHighlight && textColor != null) ? textColor : defaultColor,
        textAlign: TextAlign.center,
      ),
    );
  }
}
