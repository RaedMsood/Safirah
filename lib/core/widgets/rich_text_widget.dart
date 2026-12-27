import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme_colors.dart';

class RichTextWidget extends StatelessWidget {
  final String firstText;
  final String secondText;
  final Color firstColor;
  final Color secondColor;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final double? fontSizeSecondText;
  final FontWeight? fontWeightSecondText;
  const RichTextWidget({
    super.key,
    required this.firstText,
    required this.secondText,
    required this.firstColor,
    required this.secondColor,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.fontSizeSecondText,
    this.fontWeightSecondText,
  });

  Color _resolveColor(BuildContext context, Color color) {
    if (!context.isDarkMode) return color;
    final colors = context.appColors;
    if (color == Colors.black ||
        color == AppColors.secondaryColor ||
        color == AppColors.mainColorFont) {
      return colors.textTitle;
    }
    if (color == AppColors.fontColor) return colors.textSecondary;
    if (color == AppColors.fontColor2 || color == AppColors.fontColor3) {
      return colors.textMuted;
    }
    return color;
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: firstText,
            style: TextStyle(
              color: _resolveColor(context, firstColor),
              fontSize: fontSize ?? 12.sp,
              fontWeight: fontWeight ?? FontWeight.w500,
              fontFamily: 'IBMPlexSansArabic',
            ),
          ),
          TextSpan(
            text: secondText,
            style: TextStyle(
              color: _resolveColor(context, secondColor),
              fontSize: fontSizeSecondText ?? 12.sp,
              fontWeight: fontWeightSecondText ?? FontWeight.w500,
              fontFamily: 'IBMPlexSansArabic',
            ),
          ),
        ],
      ),
      textAlign: textAlign ?? TextAlign.start,
    );
  }
}
