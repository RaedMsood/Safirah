import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:safirah/core/state/check_state_in_post_api_data_widget.dart';
import 'package:safirah/core/widgets/buttons/default_button.dart';
import '../../../../../core/state/state.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../../leagues/persntaion/riverpod/riverpod.dart';
import '../../../match/presntaion/state_managment/riverpod.dart';
import '../state_mangement/riverpod.dart';
import '../widget/knockout_rule_selector_widget.dart';
import '../widget/match_duration_selector_widget.dart';
import '../widget/term_count_selector_widget.dart';

class LeagueTermSetupPage extends ConsumerStatefulWidget {
  const LeagueTermSetupPage({super.key, required this.leagueSyncId});

  final String leagueSyncId;

  @override
  ConsumerState<LeagueTermSetupPage> createState() =>
      _LeagueTermSetupPageState();
}

class _LeagueTermSetupPageState extends ConsumerState<LeagueTermSetupPage> {
  int? selectedTermsCount = 2; // شوطين إلزامي
  bool includeExtraAndPenalties = false;
  int matchDuration = 60; // الوقت الافتراضي بالدقائق
  bool _isGeneratingMatches = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final termsState = ref.watch(termsProvider);
    final leagueTermState = ref.watch(leagueTermProvider(widget.leagueSyncId));
    final leagueAsync = ref.watch(leagueStreamProvider(widget.leagueSyncId));
    final isPointsLeague = leagueAsync.asData?.value?.isPointsLeague ?? false;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const SecondaryAppBarWidget(
        title: 'تهيئة الاشواط',
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: termsState.stateData == States.loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TermCountSelectorWidget(
                      selectedTermsCount: selectedTermsCount,
                      onChanged: (_) {},
                      enabled: false,
                    ),
                    8.h.verticalSpace,
                    AutoSizeTextWidget(
                      text: 'عدد الأشواط ثابت على شوطين ولا يمكن تعديله',
                      fontSize: 10.sp,
                      colorText: colors.textMuted,
                    ),

                    20.h.verticalSpace,

                    /// ⏱️ الوقت (عداد)
                    MatchDurationSelectorWidget(
                      matchDuration: matchDuration,
                      onChanged: (v) => setState(() => matchDuration = v),
                    ),

                    20.h.verticalSpace,

                    /// ⚽ البلنتيات / الأشواط الإضافية (تُعرض لدوري المجموعات فقط)
                    if (!isPointsLeague)
                      KnockoutRuleSelectorWidget(
                        includeExtraAndPenalties: includeExtraAndPenalties,
                        onChanged: (v) =>
                            setState(() => includeExtraAndPenalties = v),
                      ),

                    const Spacer(),
                    CheckStateInPostApiDataWidget(
                      state: leagueTermState,
                      functionSuccess: () async {
                        if (_isGeneratingMatches) return;
                        setState(() => _isGeneratingMatches = true);
                        try {
                          await ref
                              .read(scheduleGroupStageMatchesRRProvider(
                                      (widget.leagueSyncId, false))
                                  .notifier)
                              .run();
                          if (!mounted) return;
                          final scheduleState = ref.read(
                            scheduleGroupStageMatchesRRProvider(
                                (widget.leagueSyncId, false)),
                          );
                          if (scheduleState.stateData == States.error) {
                            return;
                          }
                          final updated = await ref
                              .read(leagueStatusUpdateProvider.notifier)
                              .update(
                                leagueSyncId: widget.leagueSyncId,
                                hasMatches: true,
                              );
                          if (!context.mounted || !updated) return;
                          Navigator.pop(context);
                        } finally {
                          if (mounted) {
                            setState(() => _isGeneratingMatches = false);
                          }
                        }
                      },
                      messageSuccess:
                          'تم تهيئة الأشواط الخاصة بالدوري بنجاح',
                      bottonWidget: DefaultButtonWidget(
                        text: 'تم',
                        isLoading: leagueTermState.stateData == States.loading ||
                            _isGeneratingMatches,
                        onPressed: _isGeneratingMatches
                            ? null
                            : () async {
                                await ref
                                    .read(leagueTermProvider(
                                            widget.leagueSyncId)
                                        .notifier)
                                    .initTermsUiLogic(
                                      termsState.data,
                                      selectedTermsCount,
                                      isPointsLeague
                                          ? false
                                          : includeExtraAndPenalties,
                                      matchDuration,
                                      isPointsLeague: isPointsLeague,
                                    );
                              },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
