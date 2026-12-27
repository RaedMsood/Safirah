import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/flash_bar_helper.dart';
import '../../../../core/state/state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/buttons/default_button.dart';
import '../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../data/model/user_team_models.dart';
import '../riverpod/user_teams_riverpod.dart';
import '../widgets/user_team_header_card_widget.dart';
import '../widgets/user_team_member_card_widget.dart';
import '../widgets/user_team_status_badge_widget.dart';
import 'create_edit_user_team_page.dart';
import 'invite_player_to_user_team_page.dart';

class UserTeamDetailsPage extends ConsumerWidget {
  const UserTeamDetailsPage({
    super.key,
    required this.teamId,
    this.initialName,
  });

  final int teamId;
  final String? initialName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final detailsState = ref.watch(userTeamDetailsProvider(teamId));
    final notifier = ref.read(userTeamDetailsProvider(teamId).notifier);
    final team = detailsState.data;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: SecondaryAppBarWidget(
        title: team?.name.isNotEmpty == true
            ? team!.name
            : (initialName ?? 'تفاصيل الفريق'),
      ),
      body: SafeArea(
        child: detailsState.stateData == States.loading && team == null
            ? const Center(child: CircularProgressIndicator())
            : team == null
                ? UserTeamErrorRetryWidget(
                    message: ReadyTeamsApiErrors.extractMessage(
                      detailsState.exception,
                      fallback: 'تعذر تحميل بيانات الفريق',
                    ),
                    onRetry: notifier.load,
                  )
                : RefreshIndicator(
                    onRefresh: notifier.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(14.w),
                      children: [
                        UserTeamHeaderCardWidget(
                          team: team,
                          onEdit: team.isCaptain
                              ? () async {
                                  final updated = await Navigator.of(context)
                                      .push<UserTeamModel>(
                                    MaterialPageRoute(
                                      builder: (_) => CreateEditUserTeamPage(
                                        existingTeam: team,
                                      ),
                                    ),
                                  );
                                  if (updated != null) {
                                    notifier.load();
                                    ref
                                        .read(myUserTeamsProvider.notifier)
                                        .load();
                                  }
                                }
                              : null,
                          onDelete: team.isCaptain
                              ? () => _confirmDeleteTeam(context, ref, team)
                              : null,
                          onLeave: !team.isCaptain
                              ? () => _confirmLeaveTeam(context, ref, team)
                              : null,
                        ),
                        if (team.isCaptain) ...[
                          12.h.verticalSpace,
                          DefaultButtonWidget(
                            text: 'دعوة لاعبين للفريق',
                            background: AppColors.primaryColor,
                            textColor: Colors.white,
                            onPressed: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => InvitePlayerToUserTeamPage(
                                    teamId: team.id,
                                  ),
                                ),
                              );
                              notifier.load();
                            },
                          ),
                        ],
                        16.h.verticalSpace,
                        AutoSizeTextWidget(
                          text: 'أعضاء الفريق (${team.members.length})',
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          colorText: colors.textTitle,
                        ),
                        8.h.verticalSpace,
                        if (team.members.isEmpty)
                          const UserTeamEmptyHintWidget(
                            text: 'لا يوجد أعضاء بعد',
                          )
                        else
                          ...team.members.map(
                            (member) => Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: UserTeamMemberCardWidget(
                                member: member,
                                canRemove:
                                    team.isCaptain && !member.isCaptain,
                                onRemove: () => _confirmRemoveMember(
                                  context,
                                  notifier,
                                  member,
                                ),
                              ),
                            ),
                          ),
                        if (team.isCaptain &&
                            team.pendingInvitations.isNotEmpty) ...[
                          16.h.verticalSpace,
                          AutoSizeTextWidget(
                            text:
                                'الدعوات المعلقة (${team.pendingInvitations.length})',
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                            colorText: colors.textTitle,
                          ),
                          8.h.verticalSpace,
                          ...team.pendingInvitations.map(
                            (inv) => Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: UserTeamPendingInviteCardWidget(
                                invitation: inv,
                                onCancel: () =>
                                    _cancelInvitation(context, notifier, inv),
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

  Future<void> _cancelInvitation(
    BuildContext context,
    UserTeamDetailsNotifier notifier,
    UserTeamInvitationModel inv,
  ) async {
    final res = await notifier.cancelInvitation(inv.id);
    if (!context.mounted) return;
    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: 'تعذر إلغاء الدعوة',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) => showFlashBarSuccess(context: context, message: 'تم إلغاء الدعوة'),
    );
  }

  Future<void> _confirmRemoveMember(
    BuildContext context,
    UserTeamDetailsNotifier notifier,
    UserTeamMemberModel member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إزالة عضو'),
        content: Text('هل تريد إزالة ${member.name} من الفريق؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'إزالة',
              style: TextStyle(color: AppColors.dangerColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final res = await notifier.removeMember(member.userId);
    if (!context.mounted) return;
    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: 'تعذر إزالة العضو',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) => showFlashBarSuccess(
        context: context,
        message: 'تمت إزالة ${member.name} من الفريق',
      ),
    );
  }

  Future<void> _confirmDeleteTeam(
    BuildContext context,
    WidgetRef ref,
    UserTeamModel team,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الفريق'),
        content: Text('هل أنت متأكد من حذف فريق "${team.name}"؟'),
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

    final res =
        await ref.read(myUserTeamsProvider.notifier).deleteTeam(team.id);
    if (!context.mounted) return;
    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: 'تعذر حذف الفريق',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) {
        showFlashBarSuccess(context: context, message: 'تم حذف الفريق');
        Navigator.pop(context, true);
      },
    );
  }

  Future<void> _confirmLeaveTeam(
    BuildContext context,
    WidgetRef ref,
    UserTeamModel team,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مغادرة الفريق'),
        content: Text('هل تريد مغادرة فريق "${team.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'مغادرة',
              style: TextStyle(color: AppColors.dangerColor),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final res =
        await ref.read(userTeamDetailsProvider(team.id).notifier).leaveTeam();
    if (!context.mounted) return;
    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: 'تعذر المغادرة',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) {
        ref.read(myUserTeamsProvider.notifier).load();
        showFlashBarSuccess(context: context, message: 'تمت مغادرة الفريق');
        Navigator.pop(context, true);
      },
    );
  }
}
