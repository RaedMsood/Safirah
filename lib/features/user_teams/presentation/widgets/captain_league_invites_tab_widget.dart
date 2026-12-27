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
import '../pages/select_squad_for_league_page.dart';
import '../riverpod/user_teams_riverpod.dart';
import 'user_team_status_badge_widget.dart';

class CaptainLeagueInvitesTabWidget extends ConsumerWidget {
  const CaptainLeagueInvitesTabWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final state = ref.watch(captainLeagueInvitationsProvider);
    final notifier = ref.read(captainLeagueInvitationsProvider.notifier);

    if (state.stateData == States.loading &&
        state.data.incomingInvites.isEmpty &&
        state.data.outgoingRequests.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.stateData == States.error &&
        state.data.incomingInvites.isEmpty &&
        state.data.outgoingRequests.isEmpty) {
      return UserTeamErrorRetryWidget(
        message: ReadyTeamsApiErrors.extractMessage(state.exception),
        onRetry: notifier.load,
      );
    }

    final incoming = state.data.incomingInvites;
    final outgoing = state.data.outgoingRequests;

    return RefreshIndicator(
      onRefresh: notifier.load,
      child: incoming.isEmpty && outgoing.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: 100.h),
                Center(
                  child: AutoSizeTextWidget(
                    text: 'لا توجد دعوات أو طلبات دوريات لفرقك حالياً',
                    fontSize: 12.sp,
                    colorText: colors.textMuted,
                  ),
                ),
              ],
            )
          : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(12.w),
              children: [
                if (incoming.isNotEmpty) ...[
                  AutoSizeTextWidget(
                    text: 'دعوات الدوريات الواردة (${incoming.length})',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    colorText: colors.textTitle,
                  ),
                  8.h.verticalSpace,
                  ...incoming.map(
                    (inv) => Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: CaptainIncomingLeagueInviteCardWidget(
                        invitation: inv,
                        onAccept: inv.leagueSyncId == null
                            ? null
                            : () async {
                                final accepted =
                                    await Navigator.of(context).push<bool>(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        SelectSquadForLeaguePage.acceptInvite(
                                      leagueSyncId: inv.leagueSyncId!,
                                      userTeamId: inv.userTeamId,
                                      invitationId: inv.id,
                                      teamName: inv.teamName,
                                    ),
                                  ),
                                );
                                if (accepted == true) {
                                  notifier.load();
                                }
                              },
                        onReject: inv.leagueSyncId == null
                            ? null
                            : () async {
                                final res = await notifier.rejectLeagueInvite(
                                  leagueSyncId: inv.leagueSyncId!,
                                  invitationId: inv.id,
                                );
                                if (!context.mounted) return;
                                res.fold(
                                  (e) => showFlashBarError(
                                    context: context,
                                    title: 'تعذر رفض الدعوة',
                                    text: ReadyTeamsApiErrors.extractMessage(e),
                                  ),
                                  (_) => showFlashBarSuccess(
                                    context: context,
                                    message: 'تم رفض دعوة الدوري',
                                  ),
                                );
                              },
                      ),
                    ),
                  ),
                ],
                if (outgoing.isNotEmpty) ...[
                  12.h.verticalSpace,
                  AutoSizeTextWidget(
                    text: 'طلبات الانضمام المرسلة (${outgoing.length})',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    colorText: colors.textTitle,
                  ),
                  8.h.verticalSpace,
                  ...outgoing.map(
                    (req) => Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: CaptainOutgoingLeagueRequestCardWidget(
                        request: req,
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class CaptainIncomingLeagueInviteCardWidget extends StatelessWidget {
  const CaptainIncomingLeagueInviteCardWidget({
    super.key,
    required this.invitation,
    this.onAccept,
    this.onReject,
  });

  final LeagueTeamInvitationModel invitation;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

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
          AutoSizeTextWidget(
            text: invitation.leagueName ?? 'دوري',
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            colorText: colors.textTitle,
          ),
          4.h.verticalSpace,
          AutoSizeTextWidget(
            text:
                'الفريق المدعو: ${invitation.teamName} • مطلوب ${invitation.maxMainPlayers} أساسي + ${invitation.maxSubPlayers} احتياط',
            fontSize: 10.5.sp,
            colorText: colors.textMuted,
          ),
          10.h.verticalSpace,
          Row(
            children: [
              Expanded(
                child: DefaultButtonWidget(
                  text: 'اختيار التشكيلة والقبول',
                  height: 36.h,
                  background: AppColors.primaryColor,
                  textColor: Colors.white,
                  onPressed: onAccept,
                ),
              ),
              8.w.horizontalSpace,
              OutlinedButton(
                onPressed: onReject,
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(76.w, 36.h),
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
            ],
          ),
        ],
      ),
    );
  }
}

class CaptainOutgoingLeagueRequestCardWidget extends StatelessWidget {
  const CaptainOutgoingLeagueRequestCardWidget({
    super.key,
    required this.request,
  });

  final LeagueTeamInvitationModel request;

  String _statusLabel(String status) {
    switch (status) {
      case 'accepted':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      case 'cancelled':
        return 'ملغي';
      default:
        return 'قيد المراجعة';
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
        return const Color(0xff15803D);
      case 'rejected':
      case 'cancelled':
        return AppColors.dangerColor;
      default:
        return const Color(0xffC27803);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AutoSizeTextWidget(
                  text: request.leagueName ?? 'دوري',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  colorText: colors.textTitle,
                ),
                3.h.verticalSpace,
                AutoSizeTextWidget(
                  text: 'الفريق: ${request.teamName}',
                  fontSize: 10.5.sp,
                  colorText: colors.textMuted,
                ),
              ],
            ),
          ),
          UserTeamStatusBadgeWidget(
            text: _statusLabel(request.status),
            color: _statusColor(request.status),
          ),
        ],
      ),
    );
  }
}
