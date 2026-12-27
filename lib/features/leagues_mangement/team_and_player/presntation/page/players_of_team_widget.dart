import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:safirah/core/helpers/flash_bar_helper.dart';
import 'package:safirah/core/helpers/navigateTo.dart';
import 'package:safirah/core/theme/app_colors.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import 'package:safirah/core/widgets/secondary_app_bar_widget.dart';
import 'package:safirah/features/leagues_mangement/team_and_player/data/model/team_model.dart';
import 'package:safirah/features/leagues_mangement/team_and_player/presntation/page/team_editor_page.dart';
import 'package:safirah/features/leagues_mangement/team_and_player/presntation/widget/all_players_of_league_widget.dart';
import '../../../../../core/state/check_state_in_get_api_data_widget.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/buttons/default_button.dart';
import '../../../../../services/auth/auth.dart';
import '../../../../authorization/persntaion/riverpod/riverpod.dart';
import '../../../../authorization/persntaion/widgets/authorization_gate_hide_if_denied.dart';
import '../../../../user_teams/data/model/user_team_models.dart';
import '../../../../user_teams/presentation/pages/select_squad_for_league_page.dart';
import '../../../../user_teams/presentation/riverpod/user_teams_riverpod.dart';
import '../../../leagues/persntaion/riverpod/riverpod.dart';
import '../state_mangment/riverpod.dart';

class PlayersOfTeamWidget extends ConsumerWidget {
  const PlayersOfTeamWidget({
    super.key,
    required this.teamModel,
    required this.teamSyncId,
    required this.teamName,
    required this.leagueSyncId,
  });

  final String leagueSyncId;
  final String teamSyncId;
  final String teamName;
  final TeamModel teamModel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final playerOfTeam = ref.watch(playersOfTeamStreamProvider(teamSyncId));
    final leagueAsync = ref.watch(leagueStreamProvider(leagueSyncId));
    final leagueStatusAsync =
        ref.watch(leagueStatusStreamProvider(leagueSyncId));
    final leaguePermissions =
        ref.watch(leaguePermissionsProvider(leagueSyncId));

    final isReadyTeamsLeague =
        leagueAsync.asData?.value?.isReadyTeamsLeague ?? false;
    final hasPlayersInTeams =
        leagueStatusAsync.asData?.value?.hasPlayersInTeams ?? false;
    final canEditLeague =
        leaguePermissions.asData?.value.contains('league.edit') ?? false;

    final currentUserId = Auth().loggedIn ? Auth().user.user.id : null;
    final isTeamCaptain =
        isReadyTeamsLeague && teamModel.isCaptainUser(currentUserId);
    final canCaptainManageRoster = isTeamCaptain &&
        !hasPlayersInTeams &&
        teamModel.sourceUserTeamId != null;
    final canOrganizerRemoveTeam =
        isReadyTeamsLeague && canEditLeague && !hasPlayersInTeams;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: SecondaryAppBarWidget(title: teamName),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AutoSizeTextWidget(text: 'لاعبين الفريق'),
                  const Spacer(),
                  if (isReadyTeamsLeague && hasPlayersInTeams)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xff15803D).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: AutoSizeTextWidget(
                        text: 'تشكيلة معتمدة',
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        colorText: const Color(0xff15803D),
                      ),
                    ),
                ],
              ),
              6.h.verticalSpace,
              Expanded(
                child: CheckStateInStreamWidget<List<PlayerModel>>(
                  async: playerOfTeam,
                  isEmpty: (players) => players.isEmpty,
                  dataBuilder: (players) => ListView.separated(
                    itemCount: players.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final p = players[i];
                      return PlayerTile(
                        name: p.fullName.toString(),
                        avatar: '',
                      );
                    },
                  ),
                ),
              ),
              if (!isReadyTeamsLeague)
                AuthorizationGateHideIfDenied(
                  leagueSyncId: leagueSyncId,
                  permissionKey: 'league.edit',
                  child: DefaultButtonWidget(
                    text: 'تعديل بيانات الفريق',
                    onPressed: () {
                      navigateTo(
                        context,
                        TeamEditorPage(
                          leagueSyncId: leagueSyncId,
                          team: teamModel,
                        ),
                      );
                    },
                  ),
                ),
              if (canCaptainManageRoster) ...[
                8.h.verticalSpace,
                DefaultButtonWidget(
                  text: 'تعديل التشكيلة والاحتياط',
                  background: AppColors.primaryColor,
                  textColor: Colors.white,
                  onPressed: () async {
                    final saved = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => SelectSquadForLeaguePage.editRoster(
                          leagueSyncId: leagueSyncId,
                          userTeamId: teamModel.sourceUserTeamId!,
                          teamSyncId: teamSyncId,
                          teamName: teamName,
                        ),
                      ),
                    );
                    if (saved == true) {
                      ref
                          .read(teamsRefreshProvider(leagueSyncId).notifier)
                          .refresh();
                      ref
                          .read(playerLeagueRefreshProvider(leagueSyncId)
                              .notifier)
                          .refresh();
                    }
                  },
                ),
                8.h.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _confirmWithdrawTeam(context, ref),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size.fromHeight(42.h),
                      side: BorderSide(
                        color: AppColors.dangerColor.withValues(alpha: 0.45),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: AutoSizeTextWidget(
                      text: 'الانسحاب بالفريق من الدوري',
                      fontSize: 11.5.sp,
                      colorText: AppColors.dangerColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (canOrganizerRemoveTeam) ...[
                8.h.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () =>
                        _confirmOrganizerRemoveTeam(context, ref),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size.fromHeight(42.h),
                      side: BorderSide(
                        color: AppColors.dangerColor.withValues(alpha: 0.45),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: AutoSizeTextWidget(
                      text: 'حذف الفريق من الدوري',
                      fontSize: 11.5.sp,
                      colorText: AppColors.dangerColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmWithdrawTeam(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('الانسحاب من الدوري'),
        content: Text('هل أنت متأكد من انسحاب فريق "$teamName" من هذا الدوري؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'انسحاب',
              style: TextStyle(color: AppColors.dangerColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final res = await ref
        .read(userTeamsRepositoryProvider)
        .withdrawTeamFromLeague(
          leagueSyncId: leagueSyncId,
          teamSyncId: teamSyncId,
        );
    if (!context.mounted) return;
    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: 'تعذر الانسحاب',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) {
        ref.read(teamsRefreshProvider(leagueSyncId).notifier).refresh();
        showFlashBarSuccess(
          context: context,
          message: 'تم انسحاب الفريق من الدوري بنجاح',
        );
        Navigator.pop(context, true);
      },
    );
  }

  Future<void> _confirmOrganizerRemoveTeam(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الفريق من الدوري'),
        content: Text(
          'هل أنت متأكد من حذف فريق "$teamName" من الدوري؟ سيعود المقعد متاحاً لدعوة فريق آخر.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'حذف',
              style: TextStyle(color: AppColors.dangerColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final res = await ref
        .read(userTeamsRepositoryProvider)
        .removeReadyTeamByOrganizer(
          leagueSyncId: leagueSyncId,
          teamSyncId: teamSyncId,
        );
    if (!context.mounted) return;
    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: 'تعذر حذف الفريق',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) {
        ref.read(teamsRefreshProvider(leagueSyncId).notifier).refresh();
        showFlashBarSuccess(
          context: context,
          message: 'تم حذف الفريق من الدوري وعاد المقعد شاغراً',
        );
        Navigator.pop(context, true);
      },
    );
  }
}
