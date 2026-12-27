import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:safirah/core/helpers/flash_bar_helper.dart';
import 'package:safirah/core/state/check_state_in_post_api_data_widget.dart';
import 'package:safirah/core/state/state.dart';
import 'package:safirah/core/widgets/buttons/default_button.dart';
import '../../../../authorization/persntaion/riverpod/riverpod.dart';
import '../../../../user_teams/data/model/user_team_models.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/bottomNavbar/bottom_navigation_bar_of_mange_league_widget.dart';
import '../../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../../leagues/persntaion/page/details_league_widget.dart';
import '../../../leagues/persntaion/riverpod/riverpod.dart';
import '../state_mangment/riverpod.dart';
import '../widget/all_team_of_league_widget.dart';

class TeamsWithPlayersPage extends ConsumerWidget {
  const TeamsWithPlayersPage({super.key, required this.leagueSyncId});

  final String leagueSyncId;

  void _navigateToLeagueDetails(BuildContext context, WidgetRef ref) {
    ref.read(activeIndexProvider.notifier).state = 2;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const BottomNavigationBarOfMangeLeagueWidget(),
      ),
      (route) => false,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DetailsLeagueWidget(
            leagueSyncId: leagueSyncId,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final leagueStatusUpdate = ref.watch(leagueStatusUpdateProvider);
    final leagueStatus = ref.watch(leagueStatusStreamProvider(leagueSyncId));
    final leagueAsync = ref.watch(leagueStreamProvider(leagueSyncId));
    final teamsAsync = ref.watch(teamsStreamProvider(leagueSyncId));
    final leaguePermissions =
        ref.watch(leaguePermissionsProvider(leagueSyncId));

    final league = leagueAsync.asData?.value;
    final isReadyTeamsLeague = league?.isReadyTeamsLeague ?? false;
    final canEditLeague =
        leaguePermissions.asData?.value.contains('league.edit') ?? false;
    final unassignedPlayersCount =
        ref.watch(leaguePlayersWithoutTeamCountProvider(leagueSyncId));
    final hasPlayersInTeams =
        leagueStatus.asData?.value?.hasPlayersInTeams ?? false;

    final maxTeams = league?.maxTeams ?? 0;
    final requiredPlayersPerTeam =
        (league?.maxMainPlayers ?? 0) + (league?.maxSubPlayers ?? 0);
    final acceptedTeamsCount = teamsAsync.asData?.value.length ?? 0;

    final canApproveIndividual = (unassignedPlayersCount ?? 1) == 0;
    final canApproveReadyTeams =
        maxTeams > 0 && acceptedTeamsCount >= maxTeams;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: SecondaryAppBarWidget(
        title: canEditLeague
            ? (isReadyTeamsLeague ? 'اعتماد الفرق الجاهزة' : 'اعتماد الفرق')
            : 'فرق الدوري',
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.0.w, vertical: 8.h),
        child: Column(
          children: [
            if (isReadyTeamsLeague && !hasPlayersInTeams)
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 10.h),
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: colors.borderSubtle),
                ),
                child: AutoSizeTextWidget(
                  text:
                      'الفرق المنضمة: $acceptedTeamsCount / $maxTeams • يشترط للاعتماد اكتمال جميع الفرق واكتمال $requiredPlayersPerTeam لاعب (أساسي + احتياط) لكل فريق.',
                  fontSize: 10.5.sp,
                  colorText: colors.textSecondary,
                  maxLines: 3,
                ),
              ),
            Expanded(
              child: AllTeamOfLeagueWidget(
                leagueSyncId: leagueSyncId,
                isNavToEditor: false,
              ),
            ),
            if (!canEditLeague && !hasPlayersInTeams && !isReadyTeamsLeague)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: AutoSizeTextWidget(
                  text:
                      'يمكنك متابعة فرق الدوري والضغط على كل فريق لمشاهدة لاعبيه حتى يكتمل توزيع اللاعبين من قبل المنظم.${(unassignedPlayersCount != null && unassignedPlayersCount > 0) ? ' المتبقي: $unassignedPlayersCount' : ''}',
                  fontSize: 11.sp,
                  colorText: colors.textMuted,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
              ),
            hasPlayersInTeams || !canEditLeague
                ? const SizedBox()
                : SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isReadyTeamsLeague && !canApproveIndividual)
                          Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: AutoSizeTextWidget(
                              text:
                                  'لا يمكن اعتماد الفرق حتى يتم توزيع جميع اللاعبين على الفرق. المتبقي: ${unassignedPlayersCount ?? 0}',
                              fontSize: 11.sp,
                              colorText: AppColors.dangerColor,
                              textAlign: TextAlign.center,
                              maxLines: 3,
                            ),
                          ),
                        if (isReadyTeamsLeague && !canApproveReadyTeams)
                          Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: AutoSizeTextWidget(
                              text:
                                  'لا يمكن اعتماد الفرق قبل اكتمال العدد المطلوب ($acceptedTeamsCount / $maxTeams).',
                              fontSize: 11.sp,
                              colorText: AppColors.dangerColor,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                            ),
                          ),
                        if (isReadyTeamsLeague)
                          DefaultButtonWidget(
                            isLoading:
                                leagueStatusUpdate.stateData == States.loading,
                            onPressed: canApproveReadyTeams
                                ? () async {
                                    final res = await ref
                                        .read(leagueStatusUpdateProvider
                                            .notifier)
                                        .approveReadyTeams(
                                          leagueSyncId: leagueSyncId,
                                        );
                                    if (!context.mounted) return;
                                    res.fold(
                                      (err) {
                                        final incomplete = ReadyTeamsApiErrors
                                            .extractIncompleteTeams(err);
                                        final details = incomplete.isEmpty
                                            ? ReadyTeamsApiErrors.extractMessage(
                                                err,
                                              )
                                            : incomplete
                                                .map((t) =>
                                                    '${t.teamName} (${t.currentCount}/${t.requiredCount})')
                                                .join('، ');
                                        showFlashBarError(
                                          context: context,
                                          title: 'تعذر اعتماد الفرق',
                                          text: details,
                                        );
                                      },
                                      (_) {
                                        showFlashBarSuccess(
                                          context: context,
                                          message:
                                              'تم اعتماد الفرق الجاهزة بنجاح وإقفال التشكيلات',
                                        );
                                        _navigateToLeagueDetails(context, ref);
                                      },
                                    );
                                  }
                                : null,
                            text: 'اعتماد الفرق',
                            textColor: !canApproveReadyTeams && isDark
                                ? colors.textMuted
                                : null,
                            background: canApproveReadyTeams
                                ? AppColors.primaryColor
                                : (isDark
                                    ? colors.surfaceElevated
                                    : AppColors.greySwatch.shade400),
                          )
                        else
                          CheckStateInPostApiDataWidget(
                            state: leagueStatusUpdate,
                            messageSuccess:
                                ' تم اعتماد تقسيم اللعبين على الفرق بنجاح',
                            functionSuccess: () =>
                                _navigateToLeagueDetails(context, ref),
                            bottonWidget: DefaultButtonWidget(
                              isLoading: leagueStatusUpdate.stateData ==
                                  States.loading,
                              onPressed: canApproveIndividual
                                  ? () {
                                      ref
                                          .read(leagueStatusUpdateProvider
                                              .notifier)
                                          .completePlayersAssignment(
                                            leagueSyncId: leagueSyncId,
                                          );
                                    }
                                  : null,
                              text: 'اعتماد الفرق',
                              textColor: !canApproveIndividual && isDark
                                  ? colors.textMuted
                                  : null,
                              background: canApproveIndividual
                                  ? AppColors.primaryColor
                                  : (isDark
                                      ? colors.surfaceElevated
                                      : AppColors.greySwatch.shade400),
                            ),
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
