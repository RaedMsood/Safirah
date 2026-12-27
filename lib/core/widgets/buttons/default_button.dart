import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/svg.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme_colors.dart';
import '../auto_size_text_widget.dart';

class DefaultButtonWidget extends StatelessWidget {
  final double? width;

  final double? height;
  final Color? background;
  final Function()? onPressed;
  final String text;
  final double? textSize;
  final Color? textColor;
  final double? borderRadius;
  final double? maxFontSize;
  final double? minFontSize;
  final FontWeight? fontWeight;
  final bool? isLoading;
  final Border? border;
  final bool? withIcon;

  final String? icon;
  final Color? iconColor;
  final double? iconHeight;

  const DefaultButtonWidget({
    super.key,
    this.width = double.infinity,
    this.height,
    this.background,
    this.onPressed,
    required this.text,
    this.textColor,
    this.textSize,
    this.fontWeight,
    this.borderRadius,
    this.maxFontSize,
    this.minFontSize,
    this.isLoading,
    this.border,
    this.withIcon = false,
    this.icon,
    this.iconColor,
    this.iconHeight,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedBg = background == null
        ? colors.primaryButtonBg
        : (context.isDarkMode && background == AppColors.secondaryColor
            ? colors.primaryButtonBg
            : background);
    final resolvedTextColor = textColor ?? colors.primaryButtonFg;

    return Opacity(
      opacity: isLoading == true ? 0.5 : 1,
      child: Container(
        width: width,
        height: height ?? 42.h,
        decoration: BoxDecoration(
          color: resolvedBg,
          borderRadius: BorderRadius.circular(borderRadius ?? 8.r),
          border: border ??
              Border.all(
                color: Colors.transparent,
                width: 0,
              ),
        ),
        child: Center(
          child: MaterialButton(
            height: height ?? 42.h,
            minWidth: double.infinity,
            onPressed: isLoading == true ? null : onPressed,
            child: isLoading == true
                ? SpinKitCircle(
                    color: resolvedTextColor,
                    size: 20.r,
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AutoSizeTextWidget(
                        text: text,
                        fontSize: textSize ?? 13.sp,
                        colorText: resolvedTextColor,
                        textAlign: TextAlign.center,
                        fontWeight: fontWeight ?? FontWeight.w500,
                        maxFontSize: maxFontSize ?? 25,
                        minFontSize: minFontSize ?? 8,
                      ),
                      Visibility(
                        visible: withIcon == true,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6.w),
                          child: SvgPicture.asset(
                            icon ?? '',
                            height: iconHeight,
                            colorFilter: iconColor != null
                                ? ColorFilter.mode(iconColor!, BlendMode.srcIn)
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
