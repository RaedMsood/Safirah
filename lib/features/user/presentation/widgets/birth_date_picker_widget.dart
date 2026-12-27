import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../generated/l10n.dart';

final birthDateProvider = StateProvider<DateTime?>((ref) => null);

class BirthDatePickerWidget extends ConsumerWidget {
  const   BirthDatePickerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final birthDate = ref.watch(birthDateProvider);
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AutoSizeTextWidget(
          text: "${S.of(context).birthDate} ${S.of(context).optional}",
          fontSize: 11.sp,
          colorText: context.adaptiveColor(Colors.black87, colors.textPrimary),
        ),
        6.h.verticalSpace,
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: DateTime(2000),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: isDark
                        ? ColorScheme.dark(
                            primary: colors.primary,
                            onPrimary: Colors.white,
                            surface: colors.surface,
                            onSurface: colors.textPrimary,
                          )
                        : const ColorScheme.light(
                            primary: AppColors.primaryColor,
                            onPrimary: Colors.white,
                            onSurface: Color(0xff032545),
                          ),
                    textButtonTheme: TextButtonThemeData(
                      style: TextButton.styleFrom(
                        foregroundColor: isDark
                            ? colors.primary
                            : AppColors.secondaryColor,
                      ),
                    ),
                    dialogTheme: DialogThemeData(
                      backgroundColor: colors.surface,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (picked != null) {
              ref.read(birthDateProvider.notifier).state = picked;
            }
          },
          child: Container(
            height: 42.h,
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 11.w),
            decoration: BoxDecoration(
              color: colors.inputFill,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  AppIcons.date,
                  height: 18.6.h,
                  colorFilter: isDark
                      ? ColorFilter.mode(colors.iconAccent, BlendMode.srcIn)
                      : null,
                ),
                10.w.horizontalSpace,
                AutoSizeTextWidget(
                  text: birthDate == null
                      ? "${S.of(context).enter} ${S.of(context).birthDate}"
                      : "${birthDate.year}-${birthDate.month.toString().padLeft(2, '0')}-${birthDate.day.toString().padLeft(2, '0')}",
                  fontSize: 10.8.sp,
                  colorText: birthDate == null
                      ? colors.inputHint
                      : context.adaptiveColor(
                          Colors.black87,
                          colors.textPrimary,
                        ),
                  fontWeight: FontWeight.w400,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
