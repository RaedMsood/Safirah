import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/helpers/localized_number_helper.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/text_form_field.dart';
import '../../data/model/league_model.dart';
import 'league_option_dropdown_widget.dart';

class EditLeagueStructureSectionWidget extends StatelessWidget {
  const EditLeagueStructureSectionWidget({
    super.key,
    required this.enabled,
    required this.selectedType,
    required this.onTypeChanged,
    required this.subscriptionPriceController,
    required this.teamsController,
    required this.mainPlayersController,
    required this.subPlayersController,
    required this.onNumbersChanged,
  });

  final bool enabled;
  final String selectedType;
  final ValueChanged<String> onTypeChanged;
  final TextEditingController subscriptionPriceController;
  final TextEditingController teamsController;
  final TextEditingController mainPlayersController;
  final TextEditingController subPlayersController;
  final VoidCallback onNumbersChanged;

  String? _validateInt(String? value, String emptyMsg, {int min = 0}) {
    final normalized = LocalizedNumberHelper.normalizeNumericText(value ?? '');
    if (normalized.isEmpty) return emptyMsg;
    if (!LocalizedNumberHelper.isValidInteger(normalized)) {
      return 'أدخل رقماً صحيحاً';
    }
    final parsed = int.tryParse(normalized) ?? -1;
    if (parsed < min) {
      return 'الحد الأدنى $min';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: AbsorbPointer(
        absorbing: !enabled,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: colors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AutoSizeTextWidget(
                text: 'إعدادات هيكل الدوري (قبل اعتماد الفرق)',
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w700,
                colorText: colors.textTitle,
              ),
              12.h.verticalSpace,
              AutoSizeTextWidget(
                text: 'نظام الدوري',
                fontSize: 11.5.sp,
                colorText: colors.textSecondary,
              ),
              6.h.verticalSpace,
              LeagueOptionDropdownWidget(
                selectedValue: selectedType,
                onChanged: onTypeChanged,
                options: const [
                  LeagueDropdownOptionItem(
                    value: LeagueTypes.groups,
                    title: 'دوري مجموعات',
                    subtitle: 'مجموعات ثم أدوار إقصائية',
                    icon: Icons.grid_view_rounded,
                  ),
                  LeagueDropdownOptionItem(
                    value: LeagueTypes.points,
                    title: 'دوري نقاط',
                    subtitle: 'جدول موحد ودور واحد بالنقاط',
                    icon: Icons.leaderboard_rounded,
                  ),
                ],
              ),
              12.h.verticalSpace,
              AutoSizeTextWidget(
                text: 'سعر الاشتراك',
                fontSize: 11.5.sp,
                colorText: colors.textSecondary,
              ),
              6.h.verticalSpace,
              TextFormFieldWidget(
                controller: subscriptionPriceController,
                hintText: 'سعر الاشتراك',
                type: TextInputType.number,
                hintTextColor: colors.inputHint,
                fieldValidator: (v) =>
                    _validateInt(v, 'أدخل سعر الاشتراك', min: 0),
              ),
              12.h.verticalSpace,
              AutoSizeTextWidget(
                text: 'عدد الفرق',
                fontSize: 11.5.sp,
                colorText: colors.textSecondary,
              ),
              6.h.verticalSpace,
              TextFormFieldWidget(
                controller: teamsController,
                hintText: 'عدد الفرق',
                type: TextInputType.number,
                hintTextColor: colors.inputHint,
                onChanged: (_) => onNumbersChanged(),
                fieldValidator: (v) =>
                    _validateInt(v, 'أدخل عدد الفرق', min: 2),
              ),
              12.h.verticalSpace,
              AutoSizeTextWidget(
                text: 'عدد اللاعبين لكل فريق',
                fontSize: 11.5.sp,
                colorText: colors.textSecondary,
              ),
              6.h.verticalSpace,
              Row(
                children: [
                  Expanded(
                    child: TextFormFieldWidget(
                      controller: mainPlayersController,
                      hintText: 'الأساسي',
                      type: TextInputType.number,
                      hintTextColor: colors.inputHint,
                      onChanged: (_) => onNumbersChanged(),
                      fieldValidator: (v) =>
                          _validateInt(v, 'أدخل الأساسيين', min: 1),
                    ),
                  ),
                  10.w.horizontalSpace,
                  Expanded(
                    child: TextFormFieldWidget(
                      controller: subPlayersController,
                      hintText: 'الاحتياط',
                      type: TextInputType.number,
                      hintTextColor: colors.inputHint,
                      onChanged: (_) => onNumbersChanged(),
                      fieldValidator: (v) =>
                          _validateInt(v, 'أدخل الاحتياط', min: 0),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
