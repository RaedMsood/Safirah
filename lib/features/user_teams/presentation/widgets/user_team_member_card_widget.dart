import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../sports_profile/presentation/pages/public_player_profile_page.dart';
import '../../data/model/user_team_models.dart';

class UserTeamMemberCardWidget extends StatelessWidget {
  const UserTeamMemberCardWidget({
    super.key,
    required this.member,
    required this.canRemove,
    required this.onRemove,
  });

  final UserTeamMemberModel member;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: member.userId > 0
          ? () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PublicPlayerProfilePage(
                    userId: member.userId,
                    initialName: member.name,
                  ),
                ),
              );
            }
          : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: colors.borderSubtle),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundColor: colors.nestedSurface,
              child: AutoSizeTextWidget(
                text: member.name.isNotEmpty ? member.name[0] : 'ل',
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                colorText: AppColors.primaryColor,
              ),
            ),
            10.w.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AutoSizeTextWidget(
                    text: member.name,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    colorText: colors.textTitle,
                    maxLines: 1,
                  ),
                  2.h.verticalSpace,
                  AutoSizeTextWidget(
                    text: member.isCaptain ? 'كابتن الفريق' : 'لاعب',
                    fontSize: 10.sp,
                    colorText: member.isCaptain
                        ? AppColors.primaryColor
                        : colors.textMuted,
                  ),
                ],
              ),
            ),
            if (canRemove)
              TextButton(
                onPressed: onRemove,
                child: AutoSizeTextWidget(
                  text: 'إزالة',
                  fontSize: 10.5.sp,
                  colorText: AppColors.dangerColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class UserTeamPendingInviteCardWidget extends StatelessWidget {
  const UserTeamPendingInviteCardWidget({
    super.key,
    required this.invitation,
    required this.onCancel,
  });

  final UserTeamInvitationModel invitation;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AutoSizeTextWidget(
                  text: invitation.userName ?? 'مستخدم',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  colorText: colors.textTitle,
                ),
                2.h.verticalSpace,
                AutoSizeTextWidget(
                  text: 'بانتظار قبول الدعوة',
                  fontSize: 10.sp,
                  colorText: colors.textMuted,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onCancel,
            child: AutoSizeTextWidget(
              text: 'إلغاء الدعوة',
              fontSize: 10.5.sp,
              colorText: AppColors.dangerColor,
            ),
          ),
        ],
      ),
    );
  }
}
