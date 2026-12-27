import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/flash_bar_helper.dart';
import '../../../../core/state/state.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../../../core/widgets/text_form_field.dart';
import '../../../leagues_mangement/team_and_player/presntation/state_mangment/riverpod.dart';
import '../../data/model/user_team_models.dart';
import '../riverpod/user_teams_riverpod.dart';
import '../widgets/league_capacity_summary_card_widget.dart';

class LeagueReadyTeamsManagementPage extends ConsumerStatefulWidget {
  const LeagueReadyTeamsManagementPage({
    super.key,
    required this.leagueSyncId,
  });

  final String leagueSyncId;

  @override
  ConsumerState<LeagueReadyTeamsManagementPage> createState() =>
      _LeagueReadyTeamsManagementPageState();
}

class _LeagueReadyTeamsManagementPageState
    extends ConsumerState<LeagueReadyTeamsManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _searching = false;
  List<LeagueReadyTeamSearchItem> _searchResults = const [];
  final Set<int> _busyTeamIds = <int>{};

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _runSearch(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _runSearch(q.trim());
    });
  }

  Future<void> _runSearch(String query) async {
    setState(() => _searching = true);
    final res =
        await ref.read(userTeamsRepositoryProvider).searchReadyTeamsForLeague(
              leagueSyncId: widget.leagueSyncId,
              search: query,
            );
    if (!mounted) return;
    res.fold(
      (_) => setState(() => _searching = false),
      (list) => setState(() {
        _searching = false;
        _searchResults = list;
      }),
    );
  }

  Future<void> _inviteTeam(LeagueReadyTeamSearchItem team) async {
    if (_busyTeamIds.contains(team.id)) return;
    setState(() => _busyTeamIds.add(team.id));
    final res = await ref
        .read(leagueTeamInvitationsOverviewProvider(widget.leagueSyncId)
            .notifier)
        .sendInvite(team.id);
    if (!mounted) return;
    setState(() => _busyTeamIds.remove(team.id));

    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: 'تعذر إرسال الدعوة',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) {
        showFlashBarSuccess(
          context: context,
          message: 'تم إرسال دعوة الانضمام إلى ${team.name}',
        );
        _runSearch(_searchController.text.trim());
      },
    );
  }

  Future<void> _cancelInvite(LeagueTeamInvitationModel inv) async {
    final res = await ref
        .read(leagueTeamInvitationsOverviewProvider(widget.leagueSyncId)
            .notifier)
        .cancelInvite(inv.id);
    if (!mounted) return;
    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: 'تعذر إلغاء الدعوة',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) {
        showFlashBarSuccess(
          context: context,
          message: 'تم إلغاء دعوة ${inv.teamName} وعاد المقعد متاحاً',
        );
        _runSearch(_searchController.text.trim());
      },
    );
  }

  Future<void> _reviewRequest(
    LeagueTeamInvitationModel req,
    String action,
  ) async {
    final res = await ref
        .read(leagueTeamInvitationsOverviewProvider(widget.leagueSyncId)
            .notifier)
        .reviewRequest(invitationId: req.id, action: action);
    if (!mounted) return;
    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: action == 'approve' ? 'تعذر قبول الطلب' : 'تعذر رفض الطلب',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) {
        if (action == 'approve') {
          ref.read(teamsRefreshProvider(widget.leagueSyncId).notifier).refresh();
        }
        showFlashBarSuccess(
          context: context,
          message: action == 'approve'
              ? 'تم قبول فريق ${req.teamName} في الدوري'
              : 'تم رفض طلب ${req.teamName}',
        );
        _runSearch(_searchController.text.trim());
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final overviewState =
        ref.watch(leagueTeamInvitationsOverviewProvider(widget.leagueSyncId));
    final overviewNotifier = ref.read(
        leagueTeamInvitationsOverviewProvider(widget.leagueSyncId).notifier);
    final summary = overviewState.data.summary;
    final pendingInvites = overviewState.data.organizerInvites
        .where((i) => i.isPending)
        .toList();
    final requests = overviewState.data.teamRequests
        .where((i) => i.isPending)
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: const SecondaryAppBarWidget(title: 'دعوة وطلبات الفرق'),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 6.h),
                child: LeagueCapacitySummaryCardWidget(summary: summary),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                child: Container(
                  height: 38.h,
                  padding: EdgeInsets.all(3.r),
                  decoration: BoxDecoration(
                    color: colors.inactiveTabBg,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: colors.activeTabBg,
                      borderRadius: BorderRadius.circular(9.r),
                    ),
                    labelColor: colors.activeTabFg,
                    unselectedLabelColor: colors.inactiveTabFg,
                    labelStyle: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    tabs: [
                      Tab(text: 'دعوة فرق (${pendingInvites.length})'),
                      Tab(text: 'طلبات الكباتنة (${requests.length})'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async {
                        await overviewNotifier.load();
                        await _runSearch(_searchController.text.trim());
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.all(12.w),
                        children: [
                          TextFormFieldWidget(
                            controller: _searchController,
                            hintText: 'ابحث عن فريق جاهز بالاسم...',
                            hintTextColor: colors.inputHint,
                            onChanged: _onSearchChanged,
                          ),
                          if (!summary.hasOpenInviteSlot &&
                              summary.maxTeams > 0) ...[
                            8.h.verticalSpace,
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                color: const Color(0xffC27803)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: AutoSizeTextWidget(
                                text:
                                    'جميع مقاعد الدعوات محجوزة حالياً. لإرسال دعوة جديدة، قم بإلغاء دعوة معلقة أو حذف فريق قبل الاعتماد.',
                                fontSize: 10.sp,
                                colorText: const Color(0xffC27803),
                                maxLines: 2,
                              ),
                            ),
                          ],
                          if (pendingInvites.isNotEmpty) ...[
                            14.h.verticalSpace,
                            AutoSizeTextWidget(
                              text: 'الدعوات المعلقة (${pendingInvites.length})',
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              colorText: colors.textTitle,
                            ),
                            8.h.verticalSpace,
                            ...pendingInvites.map(
                              (inv) => Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: PendingOrganizerInviteCardWidget(
                                  invitation: inv,
                                  onCancel: () => _cancelInvite(inv),
                                ),
                              ),
                            ),
                          ],
                          14.h.verticalSpace,
                          AutoSizeTextWidget(
                            text: 'الفرق الجاهزة المتاحة',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            colorText: colors.textTitle,
                          ),
                          8.h.verticalSpace,
                          if (_searching)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (_searchResults.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 28.h),
                              child: Center(
                                child: AutoSizeTextWidget(
                                  text: 'لا توجد فرق مطابقة للبحث',
                                  fontSize: 11.5.sp,
                                  colorText: colors.textMuted,
                                ),
                              ),
                            )
                          else
                            ..._searchResults.map(
                              (team) => Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: ReadyTeamSearchCardWidget(
                                  team: team,
                                  hasOpenSlot: summary.hasOpenInviteSlot,
                                  isBusy: _busyTeamIds.contains(team.id),
                                  onInvite: () => _inviteTeam(team),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    RefreshIndicator(
                      onRefresh: overviewNotifier.load,
                      child: overviewState.stateData == States.loading &&
                              requests.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : requests.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    SizedBox(height: 90.h),
                                    Center(
                                      child: AutoSizeTextWidget(
                                        text:
                                            'لا توجد طلبات انضمام من فرق حالياً',
                                        fontSize: 12.sp,
                                        colorText: colors.textMuted,
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.all(12.w),
                                  itemCount: requests.length,
                                  separatorBuilder: (_, __) =>
                                      10.h.verticalSpace,
                                  itemBuilder: (_, i) {
                                    final req = requests[i];
                                    return CaptainJoinRequestCardWidget(
                                      request: req,
                                      onApprove: () =>
                                          _reviewRequest(req, 'approve'),
                                      onReject: () =>
                                          _reviewRequest(req, 'reject'),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
