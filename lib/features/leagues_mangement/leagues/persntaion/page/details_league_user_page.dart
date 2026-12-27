import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:safirah/core/constants/app_icons.dart';
import 'package:safirah/core/state/check_state_in_post_api_data_widget.dart';
import 'package:safirah/core/state/data_state.dart';
import 'package:safirah/core/state/state.dart';
import 'package:safirah/core/theme/app_colors.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import 'package:safirah/core/widgets/auto_size_text_widget.dart';
import 'package:safirah/core/widgets/secondary_app_bar_widget.dart';
import 'package:safirah/features/leagues_mangement/leagues/data/data_source/league_remote_data_source.dart';
import 'package:safirah/features/leagues_mangement/leagues/data/model/league_model.dart';
import 'package:safirah/features/leagues_mangement/leagues/data/model/rule_league_model.dart';

import '../../../../../core/helpers/flash_bar_helper.dart';
import '../../../../../core/helpers/navigateTo.dart';
import '../../../../../core/state/check_state_in_get_api_data_widget.dart';
import '../../../../../core/widgets/buttons/default_button.dart';
import '../../../../../services/auth/auth.dart';
import '../../../../user_teams/presentation/pages/captain_pick_team_to_request_sheet.dart';
import '../../../home/presntation/widgets/banners_widget.dart';
import '../helpers/league_share_helper.dart';
import '../riverpod/riverpod.dart';
import 'details_league_widget.dart';

class DetailsLeagueUserPage extends ConsumerStatefulWidget {
  const DetailsLeagueUserPage({
    super.key,
    required this.leagueSyncId,
    this.openedViaLink = false,
  });

  final String leagueSyncId;
  final bool openedViaLink;

  @override
  ConsumerState<DetailsLeagueUserPage> createState() =>
      _DetailsLeagueUserPageState();
}

class _DetailsLeagueUserPageState extends ConsumerState<DetailsLeagueUserPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(leagueBundleRefreshProvider(widget.leagueSyncId).notifier)
          .refresh(viaLink: widget.openedViaLink);
      ref
          .read(leagueRulesRefreshProvider(widget.leagueSyncId).notifier)
          .refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final addOrderLeagueInvitationsPlayerState =
        ref.watch(orderLeagueInvitationsPlayerProvider(widget.leagueSyncId));
    final detailsLeague = ref.watch(leagueStreamProvider(widget.leagueSyncId));
    final bundleRefreshState =
        ref.watch(leagueBundleRefreshProvider(widget.leagueSyncId));
    final bannersState = ref.watch(getLeagueBannersProvider(widget.leagueSyncId));
    final leagueRulesAsync =
        ref.watch(leagueRulesStreamProvider(widget.leagueSyncId));

    final isSuspendedError = bundleRefreshState.exception != null &&
        LeagueRemoteDataSource.isLeagueSuspendedError(
          bundleRefreshState.exception!,
        );
    final suspendedMessage = isSuspendedError
        ? (LeagueRemoteDataSource.extractSuspendedMessage(
                bundleRefreshState.exception!) ??
            'تم إيقاف هذا الدوري من قبل الإدارة')
        : null;

    return Scaffold(
      appBar: const SecondaryAppBarWidget(
        title: 'تفاصيل الدوري',
      ),
      body: SafeArea(
        child: isSuspendedError
            ? Padding(
                padding: EdgeInsets.all(16.w),
                child: Center(
                  child: AutoSizeTextWidget(
                    text: suspendedMessage!,
                    fontSize: 13.sp,
                    colorText: colors.textSecondary,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : CheckStateInStreamWidget<LeagueModel?>(
                async: detailsLeague,
                isEmpty: (data) {
                  if (data == null &&
                      bundleRefreshState.status == RefreshStatus.loading) {
                    return false;
                  }
                  return data == null;
                },
                dataBuilder: (data) {
                  if (data == null) {
                    if (bundleRefreshState.status == RefreshStatus.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Center(
                        child: AutoSizeTextWidget(
                          text: 'لا توجد بيانات لهذا الدوري حالياً',
                          fontSize: 12.sp,
                          colorText: colors.textSecondary,
                        ),
                      ),
                    );
                  }

            final maxMainPlayers = data.maxMainPlayers ?? 0;
            final maxSubPlayers = data.maxSubPlayers ?? 0;
            final maxTeams = data.maxTeams ?? 0;
            final totalPlayers = (maxMainPlayers + maxSubPlayers) * maxTeams;

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: BannersWidget(
                        banners: bannersState.data,
                        currentLeagueSyncId: widget.leagueSyncId,
                      ),
                    ),
                    Column(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AutoSizeTextWidget(text: 'تفاصيل الدوري'),
                            6.h.verticalSpace,
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AutoSizeTextWidget(
                                    text: data.name ?? '',
                                    fontSize: 13.sp,
                                  ),
                                  6.h.verticalSpace,
                                  AutoSizeTextWidget(
                                    text:
                                        '${data.subscriptionPrice ?? ''} / اللعب ',
                                  ),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 8.h),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: context.isDarkMode
                                            ? colors.nestedSurface
                                            : const Color(0xffEDF0FF),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(10.0.w),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(
                                                width: double.infinity,
                                                child: AutoSizeTextWidget(
                                                    text: 'قواعد الدوري')),
                                            6.h.verticalSpace,
                                            CheckStateInStreamWidget<
                                                List<LeagueRuleModel>>(
                                              async: leagueRulesAsync,
                                              isEmpty: (rules) => rules.isEmpty,
                                              emptyBuilder: () =>
                                                  AutoSizeTextWidget(
                                                fontSize: 10.sp,
                                                text:
                                                    'لا توجد قواعد لهذا الدوري بعد.',
                                              ),
                                              dataBuilder: (rules) {
                                                // تصنيف ديناميكي بدون رقم ثابت
                                                final anyMandatory = rules
                                                    .any((e) => e.isMandatory);
                                                final defaultRulesText =
                                                    RulesNotifier
                                                        .defaultRulesText;

                                                final defaultRules = anyMandatory
                                                    ? rules
                                                        .where((e) =>
                                                            e.isMandatory)
                                                        .toList()
                                                    : rules
                                                        .where((e) =>
                                                            defaultRulesText
                                                                .contains(e
                                                                    .description))
                                                        .toList();

                                                final customRules = anyMandatory
                                                    ? rules
                                                        .where((e) =>
                                                            !e.isMandatory)
                                                        .toList()
                                                    : rules
                                                        .where((e) =>
                                                            !defaultRulesText
                                                                .contains(e
                                                                    .description))
                                                        .toList();

                                                int i = 0;
                                                final all = <String>[
                                                  ...defaultRules.map(
                                                      (e) => e.description),
                                                  ...customRules.map(
                                                      (e) => e.description),
                                                ];

                                                return Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    if (defaultRules
                                                        .isNotEmpty) ...[
                                                      AutoSizeTextWidget(
                                                        fontSize: 10.sp,
                                                        text: 'الأساسية:',
                                                      ),
                                                      4.h.verticalSpace,
                                                      ...defaultRules.map((r) {
                                                        i++;
                                                        return AutoSizeTextWidget(
                                                          fontSize: 10.sp,
                                                          text:
                                                              '$i- ${r.description}',
                                                          maxLines: 4,
                                                        );
                                                      }),
                                                      6.h.verticalSpace,
                                                    ],
                                                    if (customRules
                                                        .isNotEmpty) ...[
                                                      AutoSizeTextWidget(
                                                        fontSize: 10.sp,
                                                        text: 'المخصصة:',
                                                      ),
                                                      4.h.verticalSpace,
                                                      ...customRules.map((r) {
                                                        i++;
                                                        return AutoSizeTextWidget(
                                                          fontSize: 10.sp,
                                                          text:
                                                              '$i- ${r.description}',
                                                          maxLines: 4,
                                                        );
                                                      }),
                                                    ],
                                                    if (all.isEmpty)
                                                      AutoSizeTextWidget(
                                                        fontSize: 10.sp,
                                                        text:
                                                            'لا توجد قواعد لهذا الدوري بعد.',
                                                      ),
                                                  ],
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        10.h.verticalSpace,
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AutoSizeTextWidget(text: 'تفاصيل اللاعبين'),
                            6.h.verticalSpace,
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const AutoSizeTextWidget(text: 'منظم الدوري'),
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 8.h),
                                    child: Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        color: context.isDarkMode
                                            ? colors.nestedSurface
                                            : const Color(0xffEDF0FF),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(10.0.w),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                CircleAvatar(
                                                  radius: 20.r,
                                                  backgroundColor:
                                                      context.isDarkMode
                                                          ? colors
                                                              .surfaceElevated
                                                          : null,
                                                ),
                                                6.w.horizontalSpace,
                                                AutoSizeTextWidget(
                                                  text:
                                                      data.nameOrganizer ?? '',
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.editPlayer,
                                        colorFilter: ColorFilter.mode(
                                          colors.iconAccent,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      4.w.horizontalSpace,
                                      const AutoSizeTextWidget(
                                          text: 'نوع الدوري :'),
                                      4.w.horizontalSpace,
                                      AutoSizeTextWidget(
                                        text: 'مجموعات',
                                        fontSize: 11.sp,
                                        colorText: colors.textSecondary,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.players,
                                        colorFilter: ColorFilter.mode(
                                          colors.iconAccent,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      4.w.horizontalSpace,
                                      const AutoSizeTextWidget(
                                          text: 'عدد اللعابين :'),
                                      4.w.horizontalSpace,
                                      AutoSizeTextWidget(
                                        text: "${totalPlayers.toString()} لاعب",
                                        fontSize: 11.sp,
                                        colorText: colors.textSecondary,
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        AppIcons.editPlayer,
                                        colorFilter: ColorFilter.mode(
                                          colors.iconAccent,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      4.w.horizontalSpace,
                                      const AutoSizeTextWidget(
                                          text: 'عدد الفرق :'),
                                      4.w.horizontalSpace,
                                      AutoSizeTextWidget(
                                        text: ' $maxTeams فريق',
                                        fontSize: 11.sp,
                                        colorText: colors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        10.h.verticalSpace,
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AutoSizeTextWidget(text: 'الانضمام الى الدوري'),
                            6.h.verticalSpace,
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  DefaultButtonWidget(
                                    text: 'نسخ رابط الدوري',
                                    icon: AppIcons.copy,
                                    withIcon: true,
                                    iconColor: context.isDarkMode
                                        ? colors.cardActionFg
                                        : AppColors.secondaryColor,
                                    textColor: context.isDarkMode
                                        ? colors.cardActionFg
                                        : AppColors.secondaryColor,
                                    background: context.isDarkMode
                                        ? colors.cardActionBg
                                        : const Color(0xffEDF0FF),
                                    border: context.isDarkMode
                                        ? Border.all(
                                            color: colors.cardActionBorder)
                                        : null,
                                    onPressed: () async {
                                      await Clipboard.setData(
                                        ClipboardData(
                                          text: buildLeagueDeepLink(widget.leagueSyncId),
                                        ),
                                      );

                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text('تم نسخ رابط الدوري'),
                                          ),
                                        );
                                      }

                                      // Optional share.
                                    },
                                  ),
                                  6.h.verticalSpace,
                                  if (data.isReadyTeamsLeague)
                                    DefaultButtonWidget(
                                      text: 'طلب انضمام بفريقي',
                                      icon: AppIcons.sharing,
                                      withIcon: true,
                                      iconColor: context.isDarkMode
                                          ? colors.cardActionFg
                                          : AppColors.secondaryColor,
                                      textColor: context.isDarkMode
                                          ? colors.cardActionFg
                                          : AppColors.secondaryColor,
                                      background: context.isDarkMode
                                          ? colors.cardActionBg
                                          : const Color(0xffEDF0FF),
                                      border: context.isDarkMode
                                          ? Border.all(
                                              color: colors.cardActionBorder)
                                          : null,
                                      onPressed: () {
                                        if (!Auth().loggedIn) {
                                          showFlashBarError(
                                            context: context,
                                            title: 'تسجيل الدخول مطلوب',
                                            text:
                                                'سجّل الدخول أولاً لإرسال طلب انضمام بفريقك.',
                                          );
                                          return;
                                        }
                                        showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: colors.surface,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(18.r),
                                            ),
                                          ),
                                          builder: (_) =>
                                              CaptainPickTeamToRequestSheet(
                                            leagueSyncId: widget.leagueSyncId,
                                            minPlayersRequired: maxMainPlayers,
                                          ),
                                        );
                                      },
                                    )
                                  else
                                    CheckStateInPostApiDataWidget(
                                      state: addOrderLeagueInvitationsPlayerState,
                                      functionSuccess: () {},
                                      messageSuccess:
                                          "تم ارسال طلب الانضمام الى الدوري بنجاح انتظر رد المنظم",
                                      bottonWidget: DefaultButtonWidget(
                                        text: 'ارسال طلب الانضمام',
                                        isLoading:
                                            addOrderLeagueInvitationsPlayerState
                                                    .stateData ==
                                                States.loading,
                                        icon: AppIcons.sharing,
                                        withIcon: true,
                                        iconColor: context.isDarkMode
                                            ? colors.cardActionFg
                                            : AppColors.secondaryColor,
                                        textColor: context.isDarkMode
                                            ? colors.cardActionFg
                                            : AppColors.secondaryColor,
                                        background: context.isDarkMode
                                            ? colors.cardActionBg
                                            : const Color(0xffEDF0FF),
                                        border: context.isDarkMode
                                            ? Border.all(
                                                color: colors.cardActionBorder)
                                            : null,
                                        onPressed: () {
                                          ref
                                              .read(
                                                orderLeagueInvitationsPlayerProvider(
                                                  widget.leagueSyncId,
                                                ).notifier,
                                              )
                                              .add();
                                        },
                                      ),
                                    )
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: DefaultButtonWidget(
                                text: 'الانتقال الى الدوري',
                                isLoading: addOrderLeagueInvitationsPlayerState
                                        .stateData ==
                                    States.loading,
                                icon: AppIcons.league,
                                withIcon: true,
                                iconColor: Colors.white,
                                background: AppColors.primaryColor,
                                onPressed: () {
                                  navigateTo(
                                      context,
                                      DetailsLeagueWidget(
                                        leagueSyncId: widget.leagueSyncId,
                                      ));
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
