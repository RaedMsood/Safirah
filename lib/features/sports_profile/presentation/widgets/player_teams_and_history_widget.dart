import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../user_teams/presentation/widgets/user_team_avatar_widget.dart';
import '../../data/model/sports_profile_models.dart';

class PlayerTeamsStripWidget extends StatelessWidget {
  const PlayerTeamsStripWidget({
    super.key,
    required this.teams,
    this.onTeamTap,
  });

  final List<PlayerTeamMembershipModel> teams;
  final ValueChanged<PlayerTeamMembershipModel>? onTeamTap;

  @override
  Widget build(BuildContext context) {
    if (teams.isEmpty) return const SizedBox.shrink();
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AutoSizeTextWidget(
            text: 'الفرق الخاصة (${teams.length})',
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            colorText: colors.textTitle,
          ),
          10.h.verticalSpace,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: teams.map((team) {
              return InkWell(
                borderRadius: BorderRadius.circular(12.r),
                onTap: onTeamTap != null ? () => onTeamTap!(team) : null,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 7.h,
                  ),
                  decoration: BoxDecoration(
                    color: colors.nestedSurface,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: colors.borderSubtle),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      UserTeamAvatarWidget(
                        imageUrl: team.logoUrl,
                        size: 26,
                        borderRadius: 7,
                      ),
                      8.w.horizontalSpace,
                      AutoSizeTextWidget(
                        text: team.name,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        colorText: colors.textTitle,
                      ),
                      if (team.isCaptain) ...[
                        6.w.horizontalSpace,
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color:
                                AppColors.primaryColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: AutoSizeTextWidget(
                            text: 'كابتن',
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w700,
                            colorText: AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class PlayerLeagueHistorySectionWidget extends StatelessWidget {
  const PlayerLeagueHistorySectionWidget({
    super.key,
    required this.history,
  });

  final List<PlayerLeagueHistoryItemModel> history;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AutoSizeTextWidget(
            text: 'سجل المشاركات في الدوريات',
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            colorText: colors.textTitle,
          ),
          10.h.verticalSpace,
          if (history.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
              decoration: BoxDecoration(
                color: colors.nestedSurface,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: AutoSizeTextWidget(
                text: 'لم يشارك اللاعب في أي دوري مكتمل الإحصائيات بعد.',
                fontSize: 11.sp,
                colorText: colors.textMuted,
                textAlign: TextAlign.center,
              ),
            )
          else
            ...List.generate(history.length, (i) {
              final item = history[i];
              return Padding(
                padding:
                    EdgeInsets.only(bottom: i == history.length - 1 ? 0 : 8.h),
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: colors.nestedSurface,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AutoSizeTextWidget(
                              text: item.leagueName,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              colorText: colors.textTitle,
                              maxLines: 1,
                            ),
                          ),
                          if (item.isChampion)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 7.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xffC27803)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(7.r),
                              ),
                              child: AutoSizeTextWidget(
                                text: 'بطل الدوري',
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w700,
                                colorText: const Color(0xffC27803),
                              ),
                            ),
                        ],
                      ),
                      if ((item.teamName ?? '').isNotEmpty) ...[
                        3.h.verticalSpace,
                        AutoSizeTextWidget(
                          text: 'الفريق: ${item.teamName}',
                          fontSize: 10.sp,
                          colorText: colors.textMuted,
                        ),
                      ],
                      8.h.verticalSpace,
                      Row(
                        children: [
                          _MiniStat(
                            label: 'مباريات',
                            value: '${item.matchesPlayed}',
                          ),
                          12.w.horizontalSpace,
                          _MiniStat(label: 'أهداف', value: '${item.goals}'),
                          12.w.horizontalSpace,
                          _MiniStat(label: 'صناعات', value: '${item.assists}'),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        AutoSizeTextWidget(
          text: '$label: ',
          fontSize: 10.sp,
          colorText: colors.textMuted,
        ),
        AutoSizeTextWidget(
          text: value,
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w700,
          colorText: colors.textTitle,
        ),
      ],
    );
  }
}
