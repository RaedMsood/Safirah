import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/buttons/default_button.dart';
import '../../data/model/user_team_models.dart';
import 'user_team_avatar_widget.dart';
import 'user_team_status_badge_widget.dart';

class LeagueCapacitySummaryCardWidget extends StatelessWidget {
  const LeagueCapacitySummaryCardWidget({
    super.key,
    required this.summary,
  });

  final LeagueTeamCapacitySummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _CapacityChip(
                label: 'الفرق المقبولة',
                value: '${summary.acceptedTeamsCount} / ${summary.maxTeams}',
              ),
              8.w.horizontalSpace,
              _CapacityChip(
                label: 'دعوات معلقة',
                value: '${summary.pendingOrganizerInvitesCount}',
              ),
              8.w.horizontalSpace,
              _CapacityChip(
                label: 'مقاعد متاحة',
                value: '${summary.availableInviteSlots}',
                accent: summary.hasOpenInviteSlot,
              ),
            ],
          ),
          6.h.verticalSpace,
          AutoSizeTextWidget(
            text:
                'يشترط للدعوة وجود ${summary.maxMainPlayers} لاعب أساسي على الأقل، وللاعتماد اكتمال ${summary.requiredPlayersPerTeam} لاعب لكل فريق.',
            fontSize: 10.sp,
            colorText: colors.textMuted,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}

class _CapacityChip extends StatelessWidget {
  const _CapacityChip({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: accent
              ? AppColors.primaryColor.withValues(alpha: 0.08)
              : colors.nestedSurface,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            AutoSizeTextWidget(
              text: label,
              fontSize: 9.5.sp,
              colorText: colors.textMuted,
              maxLines: 1,
            ),
            3.h.verticalSpace,
            AutoSizeTextWidget(
              text: value,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              colorText: accent ? AppColors.primaryColor : colors.textTitle,
            ),
          ],
        ),
      ),
    );
  }
}

class PendingOrganizerInviteCardWidget extends StatelessWidget {
  const PendingOrganizerInviteCardWidget({
    super.key,
    required this.invitation,
    required this.onCancel,
  });

  final LeagueTeamInvitationModel invitation;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        children: [
          UserTeamAvatarWidget(
            imageUrl: invitation.teamLogoUrl,
            size: 42,
            borderRadius: 10,
          ),
          10.w.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AutoSizeTextWidget(
                  text: invitation.teamName,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  colorText: colors.textTitle,
                ),
                2.h.verticalSpace,
                AutoSizeTextWidget(
                  text:
                      'الكابتن: ${invitation.captainName ?? ''} • ${invitation.membersCount} لاعب',
                  fontSize: 10.sp,
                  colorText: colors.textMuted,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onCancel,
            child: AutoSizeTextWidget(
              text: 'إلغاء',
              fontSize: 10.5.sp,
              colorText: AppColors.dangerColor,
            ),
          ),
        ],
      ),
    );
  }
}

class ReadyTeamSearchCardWidget extends StatelessWidget {
  const ReadyTeamSearchCardWidget({
    super.key,
    required this.team,
    required this.hasOpenSlot,
    required this.isBusy,
    required this.onInvite,
  });

  final LeagueReadyTeamSearchItem team;
  final bool hasOpenSlot;
  final bool isBusy;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final canSend = team.canInvite && hasOpenSlot;

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        children: [
          UserTeamAvatarWidget(
            imageUrl: team.logoUrl,
            size: 44,
            borderRadius: 10,
          ),
          10.w.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AutoSizeTextWidget(
                  text: team.name,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  colorText: colors.textTitle,
                ),
                3.h.verticalSpace,
                AutoSizeTextWidget(
                  text:
                      'الكابتن: ${team.captainName ?? ''} • ${team.membersCount} لاعب',
                  fontSize: 10.sp,
                  colorText: colors.textMuted,
                ),
              ],
            ),
          ),
          if (team.isAccepted)
            const UserTeamStatusBadgeWidget(
              text: 'مقبول',
              color: Color(0xff15803D),
            )
          else if (team.isPending)
            const UserTeamStatusBadgeWidget(
              text: 'مدعو',
              color: Color(0xffC27803),
            )
          else if (!team.isEligible)
            UserTeamStatusBadgeWidget(
              text: 'ناقص لاعبين',
              color: AppColors.dangerColor,
            )
          else
            SizedBox(
              height: 32.h,
              child: ElevatedButton(
                onPressed: (isBusy || !canSend) ? null : onInvite,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: isBusy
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
    );
  }
}

class CaptainJoinRequestCardWidget extends StatelessWidget {
  const CaptainJoinRequestCardWidget({
    super.key,
    required this.request,
    required this.onApprove,
    required this.onReject,
  });

  final LeagueTeamInvitationModel request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.all(12.w),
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
                imageUrl: request.teamLogoUrl,
                size: 46,
                borderRadius: 10,
              ),
              10.w.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoSizeTextWidget(
                      text: request.teamName,
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                      colorText: colors.textTitle,
                    ),
                    3.h.verticalSpace,
                    AutoSizeTextWidget(
                      text:
                          'الكابتن: ${request.captainName ?? ''} • اختار ${request.selectedPlayersCount ?? request.membersCount} لاعب',
                      fontSize: 10.sp,
                      colorText: colors.textMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
          10.h.verticalSpace,
          Row(
            children: [
              Expanded(
                child: DefaultButtonWidget(
                  text: 'موافقة',
                  height: 36.h,
                  background: AppColors.primaryColor,
                  textColor: Colors.white,
                  onPressed: onApprove,
                ),
              ),
              8.w.horizontalSpace,
              Expanded(
                child: OutlinedButton(
                  onPressed: onReject,
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.fromHeight(36.h),
                    side: BorderSide(color: colors.borderSubtle),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: AutoSizeTextWidget(
                    text: 'رفض',
                    fontSize: 11.sp,
                    colorText: AppColors.dangerColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
