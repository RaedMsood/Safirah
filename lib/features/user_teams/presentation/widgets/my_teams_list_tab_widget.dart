import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/state/state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/buttons/default_button.dart';
import '../../data/model/user_team_models.dart';
import '../pages/create_edit_user_team_page.dart';
import '../pages/user_team_details_page.dart';
import '../riverpod/user_teams_riverpod.dart';
import 'user_team_avatar_widget.dart';
import 'user_team_status_badge_widget.dart';

class MyTeamsListTabWidget extends ConsumerWidget {
  const MyTeamsListTabWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final state = ref.watch(myUserTeamsProvider);
    final notifier = ref.read(myUserTeamsProvider.notifier);

    return Column(
      children: [
        Expanded(
          child: state.stateData == States.loading && state.data.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : state.stateData == States.error && state.data.isEmpty
                  ? UserTeamErrorRetryWidget(
                      message: ReadyTeamsApiErrors.extractMessage(
                        state.exception,
                        fallback: 'تعذر تحميل فرقك الخاصة',
                      ),
                      onRetry: notifier.load,
                    )
                  : RefreshIndicator(
                      onRefresh: notifier.load,
                      child: state.data.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(height: 100.h),
                                Center(
                                  child: AutoSizeTextWidget(
                                    text:
                                        'ليس لديك فرق خاصة بعد، أنشئ فريقك الأول الآن',
                                    fontSize: 12.sp,
                                    colorText: colors.textMuted,
                                    textAlign: TextAlign.center,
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
                                final team = state.data[i];
                                return UserTeamListCardWidget(
                                  team: team,
                                  onTap: () async {
                                    await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => UserTeamDetailsPage(
                                          teamId: team.id,
                                          initialName: team.name,
                                        ),
                                      ),
                                    );
                                    notifier.load();
                                  },
                                );
                              },
                            ),
                    ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12.w, 6.h, 12.w, 12.h),
          child: DefaultButtonWidget(
            text: 'إنشاء فريق جديد',
            background: AppColors.primaryColor,
            textColor: Colors.white,
            onPressed: () async {
              final created = await Navigator.of(context).push<UserTeamModel>(
                MaterialPageRoute(
                  builder: (_) => const CreateEditUserTeamPage(),
                ),
              );
              if (created != null) {
                notifier.load();
              }
            },
          ),
        ),
      ],
    );
  }
}

class UserTeamListCardWidget extends StatelessWidget {
  const UserTeamListCardWidget({
    super.key,
    required this.team,
    required this.onTap,
  });

  final UserTeamModel team;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: colors.borderSubtle),
        ),
        child: Row(
          children: [
            UserTeamAvatarWidget(
              imageUrl: team.logoUrl,
              size: 52,
              borderRadius: 12,
            ),
            12.w.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AutoSizeTextWidget(
                    text: team.name,
                    fontSize: 13.sp,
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
                        text: team.isCaptain ? 'كابتن' : 'عضو',
                        color: team.isCaptain
                            ? AppColors.primaryColor
                            : colors.textSecondary,
                      ),
                      UserTeamStatusBadgeWidget(
                        text: '${team.membersCount} لاعب',
                        color: colors.textSecondary,
                      ),
                      if (team.isCaptain && team.pendingInvitationsCount > 0)
                        UserTeamStatusBadgeWidget(
                          text: '${team.pendingInvitationsCount} دعوة معلقة',
                          color: const Color(0xffC27803),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
