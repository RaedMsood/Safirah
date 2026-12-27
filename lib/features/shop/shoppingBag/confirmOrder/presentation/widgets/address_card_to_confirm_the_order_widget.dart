import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../../core/constants/app_icons.dart';
import '../../../../../../core/theme/app_theme_colors.dart';
import '../../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../../core/widgets/radio_widget.dart';

class AddressCardToConfirmTheOrderWidget extends ConsumerWidget {
  final String address;
  final String city;
  final String district;

  final String value;
  final VoidCallback onPressed;

  final String addressGroupValue;

  const AddressCardToConfirmTheOrderWidget({
    super.key,
    required this.address,
    required this.city,
    required this.district,
    required this.value,
    required this.onPressed,
    required this.addressGroupValue,
  });

  @override
  Widget build(BuildContext context, ref) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final isSelected = value == addressGroupValue;
    return Column(
      children: [
        GestureDetector(
          onTap: onPressed,
          child: Container(
            padding: EdgeInsets.all(8.sp),
            margin: EdgeInsets.only(bottom: 8.h),
            decoration: BoxDecoration(
              color: colors.nestedSurface,
              borderRadius: BorderRadius.circular(8.r),
              border: isDark
                  ? Border.all(
                      color: isSelected ? colors.primary : colors.borderSubtle,
                    )
                  : null,
            ),
            child: Row(
              children: [
                isDark
                    ? Container(
                        width: 44.h,
                        height: 44.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.primary.withValues(alpha: 0.14),
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 32.h,
                          height: 32.h,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.primary,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.location_on_rounded,
                            color: Colors.white,
                            size: 18.sp,
                          ),
                        ),
                      )
                    : SvgPicture.asset(
                        AppIcons.cardAddress,
                      ),
                8.w.horizontalSpace,
                Flexible(
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width / 1.4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AutoSizeTextWidget(
                          text: address.toString(),
                          fontSize: 13.sp,
                          colorText: colors.textPrimary,
                        ),
                        4.h.verticalSpace,
                        AutoSizeTextWidget(
                          text: "$city - $district",
                          fontSize: 9.6.sp,
                          colorText: colors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                RadioWidget(
                  selected: isSelected,
                  notSelectedColor: colors.surface,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
