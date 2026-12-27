import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/helpers/localized_number_helper.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/text_form_field.dart';
import '../../data/model/league_model.dart';
import 'league_option_dropdown_widget.dart';

class CreateLeagueFormFieldsWidget extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController teamsController;
  final TextEditingController mainPlayersController;
  final TextEditingController subPlayersController;
  final TextEditingController subscriptionPriceController;
  final LeagueModel state;
  final dynamic notifier;

  const CreateLeagueFormFieldsWidget({
    super.key,
    required this.nameController,
    required this.teamsController,
    required this.mainPlayersController,
    required this.subPlayersController,
    required this.subscriptionPriceController,
    required this.state,
    required this.notifier,
  });

  String? _validateRequiredNumber(String? value, String message) {
    final normalized = LocalizedNumberHelper.normalizeNumericText(value ?? '');
    if (normalized.isEmpty) return message;
    if (!LocalizedNumberHelper.isValidInteger(normalized)) {
      return 'ادخل رقماً صحيحاً';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AutoSizeTextWidget(
          text: 'اسم الدوري',
          fontSize: 12.sp,
          colorText: colors.textTitle,
        ),
        SizedBox(height: 6.h),
        TextFormFieldWidget(
          controller: nameController,
          hintText: 'اسم الدوري',
          onChanged: notifier.updateName,
          hintTextColor:
              context.isDarkMode ? colors.inputHint : AppColors.fontColor,
          labelTextColor:
              context.isDarkMode ? colors.inputHint : Colors.grey[600],
          fieldValidator: (value) {
            if (value == null || value.toString().isEmpty) {
              return 'ادخل اسم الدوري';
            }
            return null;
          },
        ),
        SizedBox(height: 12.h),
        AutoSizeTextWidget(
          text: 'نظام الدوري',
          fontSize: 12.sp,
          colorText: colors.textTitle,
        ),
        SizedBox(height: 6.h),
        LeagueOptionDropdownWidget(
          selectedValue: state.normalizedType,
          onChanged: notifier.updateType,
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
        SizedBox(height: 12.h),
        AutoSizeTextWidget(
          text: 'طريقة تكوين الفرق',
          fontSize: 12.sp,
          colorText: colors.textTitle,
        ),
        SizedBox(height: 6.h),
        LeagueOptionDropdownWidget(
          selectedValue: state.normalizedRegistrationMode,
          onChanged: notifier.updateRegistrationMode,
          options: const [
            LeagueDropdownOptionItem(
              value: LeagueRegistrationModes.individual,
              title: 'لاعبين أفراد',
              subtitle: 'تسجيل لاعبين وتقسيمهم على فرق',
              icon: Icons.person_add_alt_1_rounded,
            ),
            LeagueDropdownOptionItem(
              value: LeagueRegistrationModes.readyTeams,
              title: 'فرق جاهزة',
              subtitle: 'دعوة فرق جاهزة وطلبات الكباتنة',
              icon: Icons.groups_rounded,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        AutoSizeTextWidget(
          text: 'عدد الفرق',
          fontSize: 12.sp,
          colorText: colors.textTitle,
        ),
        SizedBox(height: 6.h),
        TextFormFieldWidget(
          controller: teamsController,
          hintText: 'عدد الفرق',
          type: TextInputType.number,
          onChanged: (v) =>
              notifier.updateMaxTeams(LocalizedNumberHelper.parseInt(v) ?? 0),
          hintTextColor:
              context.isDarkMode ? colors.inputHint : Colors.grey[600],
          fieldValidator: (value) {
            final baseError =
                _validateRequiredNumber(value, 'ادخل عدد الفرق في الدوري');
            if (baseError != null) return baseError;
            final parsed = LocalizedNumberHelper.parseInt(value ?? '') ?? 0;
            if (parsed < 2) {
              return 'يجب أن يكون عدد الفرق فريقين على الأقل';
            }
            return null;
          },
        ),
        SizedBox(height: 16.h),
        AutoSizeTextWidget(
          text: 'سعر الاشتراك',
          fontSize: 12.sp,
          colorText: colors.textTitle,
        ),
        SizedBox(height: 6.h),
        TextFormFieldWidget(
          controller: subscriptionPriceController,
          hintText: 'سعر الاشتراك',
          type: TextInputType.number,
          onChanged: notifier.updateSubscriptionPrice,
          hintTextColor:
              context.isDarkMode ? colors.inputHint : Colors.grey[600],
          labelTextColor:
              context.isDarkMode ? colors.inputHint : Colors.grey[600],
          fieldValidator: (value) {
            return _validateRequiredNumber(value, 'ادخل سعر الاشتراك');
          },
        ),
        SizedBox(height: 16.h),
        AutoSizeTextWidget(
          text: 'عدد اللاعبين لكل فريق',
          fontSize: 12.sp,
          colorText: colors.textTitle,
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            Expanded(
              child: TextFormFieldWidget(
                controller: mainPlayersController,
                hintText: 'الأساسي',
                type: TextInputType.number,
                hintTextColor:
                    context.isDarkMode ? colors.inputHint : Colors.grey[600],
                onChanged: (v) =>
                    notifier.updateMaxMainPlayers(LocalizedNumberHelper.parseInt(v) ?? 0),
                fieldValidator: (value) {
                  return _validateRequiredNumber(
                    value,
                    'ادخل عدد اللاعبين الاساسيين للفريق',
                  );
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: TextFormFieldWidget(
                controller: subPlayersController,
                hintText: 'الاحتياط',
                type: TextInputType.number,
                hintTextColor:
                    context.isDarkMode ? colors.inputHint : Colors.grey[600],
                onChanged: (v) =>
                    notifier.updateMaxSubPlayers(LocalizedNumberHelper.parseInt(v) ?? 0),
                fieldValidator: (value) {
                  return _validateRequiredNumber(
                    value,
                    'ادخل عدد اللاعبين الاحتياط للفريق',
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
