import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';

class ListTileProfileWidget extends StatelessWidget {
  final String title;
  final String? icon;
  final IconData? leadingIcon;
  final String? trailingText;
  final VoidCallback onTap;
  final double? fontSize;

  const ListTileProfileWidget({
    super.key,
    required this.title,
    required this.onTap,
    this.fontSize,
    this.icon,
    this.leadingIcon,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final leadingColor =
        context.isDarkMode ? colors.iconAccent : colors.iconPrimary;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Material(
        color: colors.surface,
        child: ListTile(
          onTap: onTap,
          title: AutoSizeTextWidget(
            text: title,
            fontSize: fontSize ?? 11.8.sp,
            colorText: colors.textTitle,
          ),
          leading: leadingIcon != null
              ? Icon(
                  leadingIcon,
                  color: leadingColor,
                  size: 18.sp,
                )
              : SvgPicture.asset(
                  icon ?? '',
                  colorFilter: ColorFilter.mode(
                    leadingColor,
                    BlendMode.srcIn,
                  ),
                  height: 12.5.h,
                ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trailingText != null) ...[
                AutoSizeTextWidget(
                  text: trailingText!,
                  fontSize: 10.8.sp,
                  colorText: colors.textMuted,
                ),
                6.w.horizontalSpace,
              ],
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: SvgPicture.asset(
                  Directionality.of(context) == TextDirection.rtl
                      ? AppIcons.arrowLeft
                      : AppIcons.arrowRightEn,
                  colorFilter: ColorFilter.mode(
                    context.isDarkMode
                        ? colors.iconMuted
                        : const Color(0xffbfc8c6),
                    BlendMode.srcIn,
                  ),
                  height: Directionality.of(context) == TextDirection.rtl
                      ? 14.h
                      : 17.h,
                ),
              ),
            ],
          ),
          titleAlignment: ListTileTitleAlignment.center,
          dense: true,
          horizontalTitleGap: 10.w,
          contentPadding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 12.w),
        ),
      ),
    );
  }
}
