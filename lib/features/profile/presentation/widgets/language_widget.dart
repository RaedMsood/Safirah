import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/radio_widget.dart';

class LanguageWidget extends StatelessWidget {
  final String language;
  final String value;
  final String languageGroupValue;
  final VoidCallback onPressed;

  const LanguageWidget({
    super.key,
    required this.language,
    required this.value,
    required this.languageGroupValue,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isSelected = value == languageGroupValue;
    return InkWell(
      onTap: onPressed,
      child: Container(
        height: 46.h,
        decoration: BoxDecoration(
          color: colors.nestedSurface,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected && context.isDarkMode
                ? colors.primary
                : (context.isDarkMode
                    ? colors.border.withValues(alpha: 0.45)
                    : Colors.transparent),
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: AutoSizeTextWidget(
                text: language.toString(),
                fontSize: 12.5.sp,
                colorText: context.adaptiveColor(
                  const Color(0xFF4F4A59),
                  colors.textTitle,
                ),
              ),
            ),
            RadioWidget(selected: isSelected),
          ],
        ),
      ),
    );
  }
}
