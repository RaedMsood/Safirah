import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_theme_colors.dart';
import '../../../../../../core/widgets/auto_size_text_widget.dart';

class QuantityWidget extends StatelessWidget {
  final String quantity;
  final bool isLoading;

  const QuantityWidget({
    super.key,
    required this.quantity,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      height: 20.h,
      width: 23.w,
      margin: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: BoxDecoration(
        color: colors.nestedSurface,
        borderRadius: BorderRadius.circular(5.r),
        border: context.isDarkMode
            ? Border.all(color: colors.borderSubtle)
            : null,
      ),
      alignment: Alignment.center,
      child: isLoading
          ? SpinKitThreeBounce(
              color: AppColors.primaryColor,
              size: 9.3.sp,
            )
          : AutoSizeTextWidget(
              text: quantity,
              fontSize: 9.6.sp,
              fontWeight: FontWeight.w400,
              colorText: colors.textSecondary,
              textAlign: TextAlign.center,
            ),
    );
  }
}
