import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/state/state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/buttons/default_button.dart';
import '../../data/model/user_team_models.dart';
import '../riverpod/user_teams_riverpod.dart';
import '../widgets/user_team_avatar_widget.dart';
import '../widgets/user_team_status_badge_widget.dart';
import 'create_edit_user_team_page.dart';
import 'select_squad_for_league_page.dart';

class CaptainPickTeamToRequestSheet extends ConsumerWidget {
  const CaptainPickTeamToRequestSheet({
    super.key,
    required this.leagueSyncId,
    required this.minPlayersRequired,
  });

  final String leagueSyncId;
  final int minPlayersRequired;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final myTeamsState = ref.watch(myUserTeamsProvider);
    final captainTeams = myTeamsState.data.where((t) => t.isCaptain).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AutoSizeTextWidget(
              text: 'اختر فريقك لإرسال طلب الانضمام',
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              colorText: colors.textTitle,
            ),
            4.h.verticalSpace,
            AutoSizeTextWidget(
              text:
                  'يشترط توفر $minPlayersRequired لاعب أساسي على الأقل في الفريق.',
              fontSize: 10.5.sp,
              colorText: colors.textMuted,
            ),
            12.h.verticalSpace,
            if (myTeamsState.stateData == States.loading &&
                captainTeams.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (captainTeams.isEmpty)
              Column(
                children: [
                  const UserTeamEmptyHintWidget(
                    text:
                        'لا تملك فريقاً خاصاً بصلاحية كابتن بعد. أنشئ فريقك وأضف لاعبيك أولاً.',
                  ),
                  12.h.verticalSpace,
                  DefaultButtonWidget(
                    text: 'إنشاء فريق جديد',
                    background: AppColors.primaryColor,
                    textColor: Colors.white,
                    onPressed: () async {
                      final created =
                          await Navigator.of(context).push<UserTeamModel>(
                        MaterialPageRoute(
                          builder: (_) => const CreateEditUserTeamPage(),
                        ),
                      );
                      if (created != null) {
                        ref.read(myUserTeamsProvider.notifier).load();
                      }
                    },
                  ),
                ],
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 320.h),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: captainTeams.length,
                  separatorBuilder: (_, __) => 8.h.verticalSpace,
                  itemBuilder: (_, i) {
                    final team = captainTeams[i];
                    final eligible = team.membersCount >= minPlayersRequired;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: !eligible
                          ? null
                          : () async {
                              final nav = Navigator.of(context);
                              nav.pop();
                              await nav.push<bool>(
                                MaterialPageRoute(
                                  builder: (_) => SelectSquadForLeaguePage
                                      .submitJoinRequest(
                                    leagueSyncId: leagueSyncId,
                                    userTeamId: team.id,
                                    teamName: team.name,
                                  ),
                                ),
                              );
                            },
                      child: Opacity(
                        opacity: eligible ? 1 : 0.55,
                        child: Container(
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
                                      text: '${team.membersCount} لاعب',
                                      fontSize: 10.sp,
                                      colorText: colors.textMuted,
                                    ),
                                  ],
                                ),
                              ),
                              UserTeamStatusBadgeWidget(
                                text: eligible ? 'اختيار' : 'ناقص لاعبين',
                                color: eligible
                                    ? AppColors.primaryColor
                                    : AppColors.dangerColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
