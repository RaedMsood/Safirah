import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/flash_bar_helper.dart';
import '../../../../core/state/state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/buttons/default_button.dart';
import '../../data/model/user_team_models.dart';
import '../riverpod/user_teams_riverpod.dart';
import 'user_team_avatar_widget.dart';
import 'user_team_status_badge_widget.dart';

class IncomingPlayerInvitesTabWidget extends ConsumerWidget {
  const IncomingPlayerInvitesTabWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final state = ref.watch(incomingTeamInvitationsProvider);
    final notifier = ref.read(incomingTeamInvitationsProvider.notifier);

    if (state.stateData == States.loading && state.data.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.stateData == States.error && state.data.isEmpty) {
      return UserTeamErrorRetryWidget(
        message: ReadyTeamsApiErrors.extractMessage(state.exception),
        onRetry: notifier.load,
      );
    }

    return RefreshIndicator(
      onRefresh: notifier.load,
      child: state.data.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: 100.h),
                Center(
                  child: AutoSizeTextWidget(
                    text: 'لا توجد دعوات فرق واردة حالياً',
                    fontSize: 12.sp,
                    colorText: colors.textMuted,
                  ),
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(12.w),
              itemCount: state.data.length,
              separatorBuilder: (_, __) => 10.h.verticalSpace,
              itemBuilder: (_, i) {
                final inv = state.data[i];
                return IncomingPlayerInviteCardWidget(
                  invitation: inv,
                  onRespond: (action) async {
                    final res = await notifier.respond(
                      invitationId: inv.id,
                      action: action,
                    );
                    if (!context.mounted) return;
                    res.fold(
                      (e) => showFlashBarError(
                        context: context,
                        title: action == 'accept'
                            ? 'تعذر قبول الدعوة'
                            : 'تعذر رفض الدعوة',
                        text: ReadyTeamsApiErrors.extractMessage(e),
                      ),
                      (_) {
                        if (action == 'accept') {
                          ref.read(myUserTeamsProvider.notifier).load();
                        }
                        showFlashBarSuccess(
                          context: context,
                          message: action == 'accept'
                              ? 'تم الانضمام للفريق بنجاح'
                              : 'تم رفض الدعوة',
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}

class IncomingPlayerInviteCardWidget extends StatelessWidget {
  const IncomingPlayerInviteCardWidget({
    super.key,
    required this.invitation,
    required this.onRespond,
  });

  final UserTeamInvitationModel invitation;
  final ValueChanged<String> onRespond;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserTeamAvatarWidget(
                imageUrl: invitation.teamLogoUrl,
                size: 46,
                borderRadius: 12,
              ),
              10.w.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoSizeTextWidget(
                      text: invitation.teamName ?? 'فريق',
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                      colorText: colors.textTitle,
                    ),
                    3.h.verticalSpace,
                    AutoSizeTextWidget(
                      text:
                          'دعوة من الكابتن ${invitation.captainName ?? ''} • ${invitation.membersCount} لاعب',
                      fontSize: 10.5.sp,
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
                  text: 'قبول',
                  height: 36.h,
                  background: AppColors.primaryColor,
                  textColor: Colors.white,
                  onPressed: () => onRespond('accept'),
                ),
              ),
              8.w.horizontalSpace,
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onRespond('reject'),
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
