import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/flash_bar_helper.dart';
import '../../../../core/state/state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/buttons/default_button.dart';
import '../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../data/model/user_team_models.dart';
import '../riverpod/user_teams_riverpod.dart';
import '../widgets/squad_counters_summary_widget.dart';
import '../widgets/user_team_status_badge_widget.dart';

enum SquadSelectionMode {
  acceptInvite,
  submitJoinRequest,
  editRoster,
}

class SelectSquadForLeaguePage extends ConsumerStatefulWidget {
  const SelectSquadForLeaguePage._({
    required this.mode,
    required this.leagueSyncId,
    required this.userTeamId,
    required this.teamName,
    this.invitationId,
    this.teamSyncId,
  });

  factory SelectSquadForLeaguePage.acceptInvite({
    required String leagueSyncId,
    required int userTeamId,
    required int invitationId,
    required String teamName,
  }) =>
      SelectSquadForLeaguePage._(
        mode: SquadSelectionMode.acceptInvite,
        leagueSyncId: leagueSyncId,
        userTeamId: userTeamId,
        invitationId: invitationId,
        teamName: teamName,
      );

  factory SelectSquadForLeaguePage.submitJoinRequest({
    required String leagueSyncId,
    required int userTeamId,
    required String teamName,
  }) =>
      SelectSquadForLeaguePage._(
        mode: SquadSelectionMode.submitJoinRequest,
        leagueSyncId: leagueSyncId,
        userTeamId: userTeamId,
        teamName: teamName,
      );

  factory SelectSquadForLeaguePage.editRoster({
    required String leagueSyncId,
    required int userTeamId,
    required String teamSyncId,
    required String teamName,
  }) =>
      SelectSquadForLeaguePage._(
        mode: SquadSelectionMode.editRoster,
        leagueSyncId: leagueSyncId,
        userTeamId: userTeamId,
        teamSyncId: teamSyncId,
        teamName: teamName,
      );

  final SquadSelectionMode mode;
  final String leagueSyncId;
  final int userTeamId;
  final String teamName;
  final int? invitationId;
  final String? teamSyncId;

  @override
  ConsumerState<SelectSquadForLeaguePage> createState() =>
      _SelectSquadForLeaguePageState();
}

class _SelectSquadForLeaguePageState
    extends ConsumerState<SelectSquadForLeaguePage> {
  final Map<int, String> _selected = <int, String>{};
  bool _initializedFromServer = false;
  bool _submitting = false;

  void _seedInitialSelection(EligibleRosterResponseModel data) {
    if (_initializedFromServer) return;
    _initializedFromServer = true;
    for (final m in data.members) {
      if (m.isConflictInAnotherTeam) continue;
      if (m.isSelectedInThisTeam) {
        _selected[m.userId] = (m.selectedStatus == 'sub') ? 'sub' : 'main';
      }
    }
  }

  int get _mainCount => _selected.values.where((s) => s == 'main').length;
  int get _subCount => _selected.values.where((s) => s == 'sub').length;
  int get _totalCount => _selected.length;

  void _setMemberStatus({
    required EligibleRosterMemberModel member,
    required String? status,
    required EligibleRosterResponseModel limits,
  }) {
    if (member.isConflictInAnotherTeam) return;
    if (status == null) {
      setState(() => _selected.remove(member.userId));
      return;
    }

    final currentStatus = _selected[member.userId];
    if (currentStatus == status) return;

    if (status == 'main' && _mainCount >= limits.maxMainPlayers) {
      showFlashBarError(
        context: context,
        title: 'اكتمل عدد الأساسيين',
        text:
            'الحد الأقصى للأساسيين هو ${limits.maxMainPlayers}، يمكنك اختياره كاحتياط.',
      );
      return;
    }

    if (status == 'sub' && _subCount >= limits.maxSubPlayers) {
      showFlashBarError(
        context: context,
        title: 'اكتمل عدد الاحتياط',
        text: 'الحد الأقصى للاحتياط هو ${limits.maxSubPlayers}.',
      );
      return;
    }

    if (currentStatus == null && _totalCount >= limits.requiredTotal) {
      showFlashBarError(
        context: context,
        title: 'اكتمل الحد الأقصى للقائمة',
        text: 'الحد الأقصى للاعبين هو ${limits.requiredTotal}.',
      );
      return;
    }

    setState(() => _selected[member.userId] = status);
  }

  Future<void> _submit(EligibleRosterResponseModel limits) async {
    if (_submitting) return;
    if (_totalCount < limits.maxMainPlayers) {
      showFlashBarError(
        context: context,
        title: 'عدد اللاعبين غير مكتمل',
        text: 'يجب اختيار ${limits.maxMainPlayers} لاعب أساسي على الأقل.',
      );
      return;
    }

    final players = _selected.entries
        .map((e) => SelectedRosterPlayerInput(userId: e.key, status: e.value))
        .toList();

    setState(() => _submitting = true);
    try {
      final repo = ref.read(userTeamsRepositoryProvider);
      final res = switch (widget.mode) {
        SquadSelectionMode.acceptInvite =>
          await repo.respondToLeagueInvitation(
            leagueSyncId: widget.leagueSyncId,
            invitationId: widget.invitationId!,
            action: 'accept',
            players: players,
          ),
        SquadSelectionMode.submitJoinRequest =>
          await repo.submitLeagueTeamJoinRequest(
            leagueSyncId: widget.leagueSyncId,
            userTeamId: widget.userTeamId,
            players: players,
          ),
        SquadSelectionMode.editRoster => await repo.updateTeamRosterInLeague(
            leagueSyncId: widget.leagueSyncId,
            teamSyncId: widget.teamSyncId!,
            players: players,
          ),
      };

      if (!mounted) return;
      res.fold(
        (e) => showFlashBarError(
          context: context,
          title: 'تعذر حفظ التشكيلة',
          text: ReadyTeamsApiErrors.extractMessage(e),
        ),
        (_) {
          final successMsg = switch (widget.mode) {
            SquadSelectionMode.acceptInvite =>
              'تم قبول الدعوة وتسجيل الفريق في الدوري بنجاح',
            SquadSelectionMode.submitJoinRequest =>
              'تم إرسال طلب انضمام الفريق للمنظم بنجاح',
            SquadSelectionMode.editRoster => 'تم تحديث تشكيلة الفريق بنجاح',
          };
          showFlashBarSuccess(context: context, message: successMsg);
          Navigator.pop(context, true);
        },
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  String _pageTitle() => switch (widget.mode) {
        SquadSelectionMode.acceptInvite => 'اختيار تشكيلة ${widget.teamName}',
        SquadSelectionMode.submitJoinRequest =>
          'تشكيلة طلب انضمام ${widget.teamName}',
        SquadSelectionMode.editRoster => 'تعديل تشكيلة ${widget.teamName}',
      };

  String _submitButtonText() => switch (widget.mode) {
        SquadSelectionMode.acceptInvite => 'قبول الدعوة والانضمام',
        SquadSelectionMode.submitJoinRequest => 'إرسال طلب الانضمام',
        SquadSelectionMode.editRoster => 'حفظ التشكيلة',
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final key = (widget.leagueSyncId, widget.userTeamId);
    final state = ref.watch(eligibleRosterMembersProvider(key));
    final notifier = ref.read(eligibleRosterMembersProvider(key).notifier);

    if (state.stateData == States.loaded) {
      _seedInitialSelection(state.data);
    }

    final limits = state.data;
    final meetsMin =
        _totalCount >= limits.maxMainPlayers && limits.maxMainPlayers > 0;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: SecondaryAppBarWidget(title: _pageTitle()),
      body: SafeArea(
        child: state.stateData == States.loading && limits.members.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : state.stateData == States.error && limits.members.isEmpty
                ? UserTeamErrorRetryWidget(
                    message: ReadyTeamsApiErrors.extractMessage(
                      state.exception,
                      fallback: 'تعذر تحميل قائمة لاعبي الفريق',
                    ),
                    onRetry: () {
                      _initializedFromServer = false;
                      notifier.load();
                    },
                  )
                : Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 8.h),
                        child: SquadCountersSummaryWidget(
                          mainCount: _mainCount,
                          subCount: _subCount,
                          totalCount: _totalCount,
                          limits: limits,
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 4.h,
                          ),
                          itemCount: limits.members.length,
                          separatorBuilder: (_, __) => 8.h.verticalSpace,
                          itemBuilder: (_, i) {
                            final member = limits.members[i];
                            return SelectableRosterMemberCardWidget(
                              member: member,
                              selectedStatus: _selected[member.userId],
                              hasSubSlots: limits.maxSubPlayers > 0,
                              onStatusChanged: (st) => _setMemberStatus(
                                member: member,
                                status: st,
                                limits: limits,
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(12.w),
                        child: DefaultButtonWidget(
                          text: _submitButtonText(),
                          isLoading: _submitting,
                          background: meetsMin
                              ? AppColors.primaryColor
                              : colors.surfaceElevated,
                          textColor:
                              meetsMin ? Colors.white : colors.textMuted,
                          onPressed: (_submitting || !meetsMin)
                              ? null
                              : () => _submit(limits),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
