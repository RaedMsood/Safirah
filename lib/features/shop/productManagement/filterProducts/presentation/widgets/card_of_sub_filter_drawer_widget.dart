import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../../core/constants/app_icons.dart';
import '../../../../../../core/theme/app_theme_colors.dart';
import '../../../../../../core/widgets/auto_size_text_widget.dart';

class CardOfSubFilterDrawerWidget extends StatefulWidget {
  final String title;
  final Widget child;
  final bool isOpenToRead;

  const CardOfSubFilterDrawerWidget(
      {super.key,
      required this.child,
      required this.title,
      required this.isOpenToRead});

  @override
  State<CardOfSubFilterDrawerWidget> createState() =>
      _CardOfSubFilterDrawerWidgetState();
}

class _CardOfSubFilterDrawerWidgetState
    extends State<CardOfSubFilterDrawerWidget> {
  bool readAll = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    return GestureDetector(
      onTap: () {
        setState(() {
          readAll = !readAll;
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 14.h),
        padding: EdgeInsets.all(10.sp),
        decoration: BoxDecoration(
            color: colors.nestedSurface,
            borderRadius: BorderRadius.circular(8.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AutoSizeTextWidget(
                  text: widget.title,
                  fontSize: 12.6.sp,
                  fontWeight: FontWeight.w600,
                  colorText: colors.textPrimary,
                ),
                SvgPicture.asset(
                  readAll || widget.isOpenToRead
                      ? AppIcons.arrowUp
                      : AppIcons.arrowBottom2,
                  height: 12.4.h,
                  colorFilter: isDark
                      ? ColorFilter.mode(colors.iconPrimary, BlendMode.srcIn)
                      : null,
                ),
              ],
            ),
            readAll || widget.isOpenToRead
                ? Padding(
                    padding: EdgeInsets.only(top: 12.h),
                    child: widget.child,
                  )
                : const SizedBox(),
          ],
        ),
      ),
    );
  }
}
