import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme_colors.dart';

class BaseInputWidget extends StatelessWidget {
  final List<TextInputFormatter>? inputFormatters;
  final Map<String, String Function(Object)>? validationMessages;
  final String formControlName;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final Widget? prefix;
  final Color? fillColor;
  final String? label;
  final Color? labelTextColor;
  final double? labelFontSize;
  final String? hintText;
  final Color? hintTextColor;
  final double? hintFontSize;
  final double? fontSize;
  final double? contentPadding;
  final BorderSide? borderSide;
  final BorderSide? borderSideError;
  final ValueChanged? onChanged;
  final Function(FormControl<Object?>)? onSubmitted;
  final Function(FormControl<Object?>)? onTap;

  final int maxLines;
  final EdgeInsets? margin;
  final bool? expanded;
  final bool? autofocus;
  final bool? isPassword;
  final double? cursorHeight;
  final int? maxLine;

  const BaseInputWidget({
    super.key,
    required this.formControlName,
    this.inputFormatters,
    this.validationMessages,
    this.keyboardType,
    this.suffix,
    this.prefix,
    this.fillColor,
    this.hintText,
    this.hintTextColor,
    this.hintFontSize,
    this.label,
    this.contentPadding,
    this.labelTextColor,
    this.labelFontSize,
    this.fontSize,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.borderSide,
    this.borderSideError,
    this.isPassword,
    this.expanded,
    this.autofocus,
    this.maxLine,
    this.margin,
    this.cursorHeight,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final effectiveFillColor = fillColor == null
        ? (isDark ? colors.inputFill : AppColors.greySwatch.shade50)
        : (isDark &&
                (fillColor == Colors.white ||
                    fillColor == AppColors.whiteColor ||
                    fillColor == AppColors.greySwatch.shade50)
            ? colors.inputFill
            : fillColor);
    final defaultBorder = isDark
        ? BorderSide.none
        : BorderSide(color: AppColors.greySwatch.shade200, width: 0.5);
    final focusedBorderSide = borderSide ??
        (isDark
            ? BorderSide(color: colors.primary, width: 1)
            : BorderSide(color: AppColors.greySwatch.shade200, width: 0.5));
    final radius = BorderRadius.circular(isDark ? 12.r : 4.sp);

    return Container(
      margin: margin ?? EdgeInsets.only(bottom: 16.h),
      child: ReactiveTextField(
        formControlName: formControlName,
        inputFormatters: inputFormatters,
        keyboardType: keyboardType,
        validationMessages: validationMessages,
        cursorColor: AppColors.primaryColor,
        cursorHeight: cursorHeight ?? 16.h,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
        onTap: onTap,
        obscureText: isPassword ?? false,
        maxLines: maxLines,
        style: TextStyle(
          fontSize: fontSize ?? 13.sp,
          color: colors.textTitle,
          fontFamily: "IBMPlexSansArabic",
        ),
        decoration: InputDecoration(
          fillColor: effectiveFillColor,
          filled: true,
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: hintFontSize ?? 12.sp,
            color: hintTextColor ?? colors.textTitle,
            fontWeight: FontWeight.w400,
            fontFamily: "IBMPlexSansArabic",
          ),
          labelText: label,
          labelStyle: TextStyle(
            fontSize: labelFontSize ?? 10.5.sp,
            color: labelTextColor ?? colors.textTitle,
            fontWeight: FontWeight.w400,
            fontFamily: "IBMPlexSansArabic",
          ),
          border: InputBorder.none,
          errorBorder: OutlineInputBorder(
            borderSide: borderSideError ?? defaultBorder,
            borderRadius: radius,
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: borderSide ?? defaultBorder,
            borderRadius: radius,
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: focusedBorderSide,
            borderRadius: radius,
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: borderSide ?? defaultBorder,
            borderRadius: radius,
          ),
          prefixIcon: prefix,
          suffixIcon: suffix,
          contentPadding: EdgeInsets.all(contentPadding ?? 12.sp),
        ),
        expands: expanded ?? false,
        textAlign: TextAlign.start,
      ),
    );
  }
}
