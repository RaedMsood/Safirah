import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../sports_profile/presentation/pages/public_player_profile_page.dart';
import '../../data/model/user_team_models.dart';
import 'user_team_status_badge_widget.dart';

class SearchUserCandidateCardWidget extends StatelessWidget {
  const SearchUserCandidateCardWidget({
    super.key,
    required this.candidate,
    required this.isSending,
    required this.onInvite,
  });

  final SearchUserCandidateModel candidate;
  final bool isSending;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: candidate.userId > 0
          ? () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PublicPlayerProfilePage(
                    userId: candidate.userId,
                    initialName: candidate.name,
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
                text: candidate.name.isNotEmpty ? candidate.name[0] : 'ل',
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
                    text: candidate.name,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    colorText: colors.textTitle,
                    maxLines: 1,
                  ),
                  if (candidate.phone != null) ...[
                    2.h.verticalSpace,
                    AutoSizeTextWidget(
                      text: candidate.phone!,
                      fontSize: 10.sp,
                      colorText: colors.textMuted,
                    ),
                  ],
                ],
              ),
            ),
            if (candidate.alreadyMember)
              UserTeamStatusBadgeWidget(
                text: 'عضو بالفعل',
                color: colors.textSecondary,
              )
            else if (candidate.hasPendingInvite)
              const UserTeamStatusBadgeWidget(
                text: 'تمت الدعوة',
                color: AppColors.primaryColor,
              )
            else
              SizedBox(
                height: 32.h,
                child: ElevatedButton(
                  onPressed: isSending ? null : onInvite,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: isSending
                      ? SizedBox(
                          width: 14.w,
                          height: 14.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : AutoSizeTextWidget(
                          text: 'دعوة',
                          fontSize: 11.sp,
                          colorText: Colors.white,
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
