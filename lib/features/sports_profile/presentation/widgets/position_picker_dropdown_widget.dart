import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/sports_profile_models.dart';

class PositionPickerDropdownWidget extends StatelessWidget {
  const PositionPickerDropdownWidget({
    super.key,
    required this.selectedCode,
    required this.hintText,
    required this.onChanged,
    this.excludedCode,
    this.allowClear = true,
  });

  final String? selectedCode;
  final String hintText;
  final ValueChanged<String?> onChanged;
  final String? excludedCode;
  final bool allowClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final options = FootballPositions.all
        .where((p) => p.code != excludedCode)
        .toList();
    final safeValue =
        options.any((p) => p.code == selectedCode) ? selectedCode : null;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 2.h),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: safeValue,
          isExpanded: true,
          dropdownColor: colors.surface,
          borderRadius: BorderRadius.circular(12.r),
          elevation: 2,
          hint: AutoSizeTextWidget(
            text: hintText,
            fontSize: 11.5.sp,
            colorText: colors.inputHint,
          ),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: colors.textSecondary,
            size: 22.sp,
          ),
          items: [
            if (allowClear)
              DropdownMenuItem<String?>(
                value: null,
                child: AutoSizeTextWidget(
                  text: 'بدون تحديد',
                  fontSize: 11.5.sp,
                  colorText: colors.textMuted,
                ),
              ),
            ...options.map((pos) {
              final selected = pos.code == safeValue;
              return DropdownMenuItem<String?>(
                value: pos.code,
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 7.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: pos.accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: AutoSizeTextWidget(
                        text: pos.code,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        colorText: pos.accentColor,
                      ),
                    ),
                    10.w.horizontalSpace,
                    Expanded(
                      child: AutoSizeTextWidget(
                        text: '${pos.labelAr} • ${pos.zoneAr}',
                        fontSize: 11.5.sp,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        colorText: selected
                            ? AppColors.primaryColor
                            : colors.textTitle,
                      ),
                    ),
                    if (selected)
                      Icon(
                        Icons.check_rounded,
                        size: 18.sp,
                        color: AppColors.primaryColor,
                      ),
                  ],
                ),
              );
            }),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class PreferredFootSelectorWidget extends StatelessWidget {
  const PreferredFootSelectorWidget({
    super.key,
    required this.selectedFoot,
    required this.onChanged,
  });

  final String? selectedFoot;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: PreferredFootValues.all.map((opt) {
        final selected = selectedFoot == opt.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: InkWell(
              borderRadius: BorderRadius.circular(10.r),
              onTap: () => onChanged(selected ? null : opt.value),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primaryColor.withValues(alpha: 0.1)
                      : colors.surface,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: selected
                        ? AppColors.primaryColor
                        : colors.borderSubtle,
                    width: selected ? 1.4 : 1,
                  ),
                ),
                child: AutoSizeTextWidget(
                  text: opt.labelAr,
                  fontSize: 11.5.sp,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  colorText:
                      selected ? AppColors.primaryColor : colors.textTitle,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
