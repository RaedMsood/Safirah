import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/text_form_field.dart';
import '../../../../user_teams/presentation/widgets/user_team_avatar_widget.dart';

class EditLeagueGeneralSectionWidget extends StatelessWidget {
  const EditLeagueGeneralSectionWidget({
    super.key,
    required this.nameController,
    required this.logoUrl,
    required this.logoLocalPath,
    required this.onPickLogo,
  });

  final TextEditingController nameController;
  final String? logoUrl;
  final String? logoLocalPath;
  final VoidCallback onPickLogo;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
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
            text: 'البيانات الأساسية',
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            colorText: colors.textTitle,
          ),
          12.h.verticalSpace,
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(14.r),
                onTap: onPickLogo,
                child: UserTeamAvatarWidget(
                  imageUrl: logoUrl,
                  localFilePath: logoLocalPath,
                  size: 62,
                  borderRadius: 14,
                ),
              ),
              12.w.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoSizeTextWidget(
                      text: 'شعار الدوري',
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                      colorText: colors.textTitle,
                    ),
                    4.h.verticalSpace,
                    InkWell(
                      onTap: onPickLogo,
                      child: AutoSizeTextWidget(
                        text: 'تغيير الشعار',
                        fontSize: 11.sp,
                        colorText: AppColors.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          14.h.verticalSpace,
          AutoSizeTextWidget(
            text: 'اسم الدوري',
            fontSize: 11.5.sp,
            colorText: colors.textSecondary,
          ),
          6.h.verticalSpace,
          TextFormFieldWidget(
            controller: nameController,
            hintText: 'اسم الدوري',
            hintTextColor: colors.inputHint,
            fieldValidator: (v) {
              if (v == null || v.toString().trim().isEmpty) {
                return 'يرجى إدخال اسم الدوري';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }
}
