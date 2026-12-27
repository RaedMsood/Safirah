import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/user_team_models.dart';
import 'user_team_avatar_widget.dart';
import 'user_team_status_badge_widget.dart';

class UserTeamHeaderCardWidget extends StatelessWidget {
  const UserTeamHeaderCardWidget({
    super.key,
    required this.team,
    this.onEdit,
    this.onDelete,
    this.onLeave,
  });

  final UserTeamModel team;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        children: [
          Row(
            children: [
              UserTeamAvatarWidget(
                imageUrl: team.logoUrl,
                size: 58,
                borderRadius: 14,
              ),
              12.w.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoSizeTextWidget(
                      text: team.name,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      colorText: colors.textTitle,
                      maxLines: 1,
                    ),
                    6.h.verticalSpace,
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 4.h,
                      children: [
                        UserTeamStatusBadgeWidget(
                          text: team.isCaptain ? 'كابتن الفريق' : 'عضو',
                          color: team.isCaptain
                              ? AppColors.primaryColor
                              : colors.textSecondary,
                        ),
                        UserTeamStatusBadgeWidget(
                          text: '${team.membersCount} لاعب',
                          color: colors.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (onEdit != null || onDelete != null || onLeave != null) ...[
            12.h.verticalSpace,
            Divider(height: 1, color: colors.borderSubtle),
            8.h.verticalSpace,
            Row(
              children: [
                if (onEdit != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onEdit,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: colors.borderSubtle),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: AutoSizeTextWidget(
                        text: 'تعديل الفريق',
                        fontSize: 11.sp,
                        colorText: colors.textTitle,
                      ),
                    ),
                  ),
                if (onEdit != null && onDelete != null) 8.w.horizontalSpace,
                if (onDelete != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onDelete,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColors.dangerColor.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: AutoSizeTextWidget(
                        text: 'حذف الفريق',
                        fontSize: 11.sp,
                        colorText: AppColors.dangerColor,
                      ),
                    ),
                  ),
                if (onLeave != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onLeave,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColors.dangerColor.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      child: AutoSizeTextWidget(
                        text: 'مغادرة الفريق',
                        fontSize: 11.sp,
                        colorText: AppColors.dangerColor,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
