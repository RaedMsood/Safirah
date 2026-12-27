import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme_colors.dart';
import 'auto_size_text_widget.dart';
import 'price_and_currency_widget.dart';

class BillDesignWidget extends StatelessWidget {
  final String name;
  final num price;
  final double? fontSize1;
  final double? fontSize2;

  final Color? color1;
  final Color? color2;

  const BillDesignWidget({
    super.key,
    required this.name,
    required this.price,
    this.fontSize1,
    this.fontSize2,
    this.color1,
    this.color2,
  });

  Color _resolveLabelColor(BuildContext context) {
    final colors = context.appColors;
    if (color1 == null) return colors.textMuted;
    if (!context.isDarkMode) return color1!;
    if (color1 == AppColors.secondaryColor ||
        color1 == Colors.black ||
        color1 == AppColors.mainColorFont) {
      return colors.textTitle;
    }
    if (color1 == AppColors.fontColor) return colors.textSecondary;
    if (color1 == AppColors.fontColor2 || color1 == AppColors.fontColor3) {
      return colors.textMuted;
    }
    return color1!;
  }

  Color _resolvePriceColor(BuildContext context) {
    final colors = context.appColors;
    if (color2 == null) {
      return context.isDarkMode ? colors.textTitle : AppColors.secondaryColor;
    }
    if (!context.isDarkMode) return color2!;
    if (color2 == AppColors.secondaryColor ||
        color2 == Colors.black ||
        color2 == AppColors.mainColorFont) {
      return colors.textTitle;
    }
    return color2!;
  }

  @override
  Widget build(BuildContext context) {
    final resolvedPriceColor = _resolvePriceColor(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Expanded(
            child: AutoSizeTextWidget(
              text: name,
              fontWeight: FontWeight.w600,
              colorText: _resolveLabelColor(context),
              fontSize: fontSize1 ?? 12.sp,
            ),
          ),
          Expanded(
            child: PriceAndCurrencyWidget(
              price: price.toString(),
              fontSize1: fontSize2 ?? 12.sp,
              fontSize2: 9.sp,
              colorText1: resolvedPriceColor,
              colorText2: resolvedPriceColor,
              textAlign1: TextAlign.end,
              textAlign2: TextAlign.end,
              textWeight1: FontWeight.w600,
              textWeight2: FontWeight.w600,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
            ),
          ),
          4.w.horizontalSpace,
        ],
      ),
    );
  }
}
