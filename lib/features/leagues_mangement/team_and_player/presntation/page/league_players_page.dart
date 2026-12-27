import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/flash_bar_helper.dart';
import '../../../../../core/state/check_state_in_get_api_data_widget.dart';
import '../../../../../core/state/state.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../../../authorization/persntaion/riverpod/riverpod.dart';
import '../../../leagues/data/model/league_edit_models.dart';
import '../../../leagues/persntaion/riverpod/riverpod.dart';
import '../../data/model/team_model.dart';
import '../state_mangment/riverpod.dart';
import '../widget/league_player_manage_tile_widget.dart';

class LeaguePlayersPage extends ConsumerStatefulWidget {
  const LeaguePlayersPage({
    super.key,
    required this.leagueSyncId,
  });

  final String leagueSyncId;

  @override
  ConsumerState<LeaguePlayersPage> createState() => _LeaguePlayersPageState();
}

class _LeaguePlayersPageState extends ConsumerState<LeaguePlayersPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(playerLeagueRefreshProvider(widget.leagueSyncId).notifier)
          .refresh();
    });
  }

  Future<void> _confirmRemovePlayer(LeaguePlayerModel player) async {
    final playerSyncId = player.syncId.trim();
    if (playerSyncId.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف لاعب من الدوري'),
        content: Text(
          'هل أنت متأكد من حذف "${player.name ?? 'اللاعب'}" من الدوري؟ يمكنه إرسال طلب انضمام جديد لاحقاً قبل اعتماد الفرق.',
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
    if (confirmed != true || !mounted) return;

    final res = await ref
        .read(removeLeaguePlayerProvider(widget.leagueSyncId).notifier)
        .remove(playerSyncId);

    if (!mounted) return;
    res.fold(
      (err) => showFlashBarError(
        context: context,
        title: 'تعذر حذف اللاعب',
        text: LeagueEditApiErrors.extractMessage(err),
      ),
      (_) => showFlashBarSuccess(
        context: context,
        message: 'تم حذف اللاعب من الدوري بنجاح',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final playersAsync =
        ref.watch(leaguePlayerStreamProvider(widget.leagueSyncId));
    final leagueAsync = ref.watch(leagueStreamProvider(widget.leagueSyncId));
    final statusAsync =
        ref.watch(leagueStatusStreamProvider(widget.leagueSyncId));
    final permissionsAsync =
        ref.watch(leaguePermissionsProvider(widget.leagueSyncId));
    final removeState =
        ref.watch(removeLeaguePlayerProvider(widget.leagueSyncId));

    final league = leagueAsync.asData?.value;
    final isIndividual = league?.isIndividualLeague ?? true;
    final hasPlayersAssigned =
        statusAsync.asData?.value?.hasPlayersInTeams ?? false;
    final canEditLeague =
        permissionsAsync.asData?.value.contains('league.edit') ?? false;
    final canRemovePlayers =
        canEditLeague && isIndividual && !hasPlayersAssigned;

    final maxCapacity = (league?.maxTeams ?? 0) *
        ((league?.maxMainPlayers ?? 0) + (league?.maxSubPlayers ?? 0));
    final currentCount = playersAsync.asData?.value.length ?? 0;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const SecondaryAppBarWidget(title: 'جميع لاعبي الدوري'),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AutoSizeTextWidget(
                    text: 'لاعبو الدوري ($currentCount'
                        '${maxCapacity > 0 ? ' / $maxCapacity' : ''})',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    colorText: colors.textTitle,
                  ),
                ],
              ),
              8.h.verticalSpace,
              Expanded(
                child: CheckStateInStreamWidget<List<LeaguePlayerModel>>(
                  async: playersAsync,
                  isEmpty: (players) => players.isEmpty,
                  onRefresh: () => ref
                      .read(playerLeagueRefreshProvider(widget.leagueSyncId)
                          .notifier)
                      .refresh(),
                  keepPreviousDataWhileLoading: true,
                  dataBuilder: (players) => ListView.separated(
                    itemCount: players.length,
                    separatorBuilder: (_, __) => 8.h.verticalSpace,
                    itemBuilder: (_, i) {
                      final player = players[i];
                      final isRemovingThis =
                          removeState.stateData == States.loading &&
                              removeState.data == player.syncId;
                      return LeaguePlayerManageTileWidget(
                        player: player,
                        canRemove: canRemovePlayers,
                        isRemoving: isRemovingThis,
                        onRemove: () => _confirmRemovePlayer(player),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


