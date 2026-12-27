import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/flash_bar_helper.dart';
import '../../../../core/helpers/navigateTo.dart';
import '../../../../core/state/state.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/main_app_bar_widget.dart';
import '../../../../core/widgets/show_modal_bottom_sheet_widget.dart';
import '../../../../generated/l10n.dart';
import '../../../../services/auth/auth.dart';
import '../../../profile/presentation/pages/edit_profile_page.dart';
import '../../../profile/presentation/pages/logout_or_delete_account_bottom_sheet.dart';
import '../../../profile/presentation/pages/settings_page.dart';
import '../../../profile/presentation/pages/support_channels_bottom_sheet.dart';
import '../../../user/presentation/pages/log_in_page.dart';
import '../../../user_teams/presentation/pages/my_user_teams_page.dart';
import '../../../user_teams/presentation/pages/user_team_details_page.dart';
import '../../data/model/sports_profile_models.dart';
import '../helpers/share_player_card_helper.dart';
import '../riverpod/sports_profile_riverpod.dart';
import '../widgets/player_career_stats_grid_widget.dart';
import '../widgets/player_identity_hero_card_widget.dart';
import '../widgets/player_teams_and_history_widget.dart';
import '../widgets/sports_profile_hub_section_widget.dart';
import 'edit_sports_profile_page.dart';

class SportsProfilePage extends ConsumerStatefulWidget {
  const SportsProfilePage({super.key});

  @override
  ConsumerState<SportsProfilePage> createState() => _SportsProfilePageState();
}

class _SportsProfilePageState extends ConsumerState<SportsProfilePage> {
  final GlobalKey _shareCardKey = GlobalKey();
  bool _isSharingCard = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (Auth().loggedIn) {
        ref.read(mySportsProfileProvider.notifier).load();
      }
    });
  }

  void _refreshAuthState() {
    if (!mounted) return;
    setState(() {});
    if (Auth().loggedIn) {
      ref.read(mySportsProfileProvider.notifier).load();
    } else {
      ref.read(mySportsProfileProvider.notifier).clear();
    }
  }

  Future<void> _sharePlayerCard(SportsProfileModel profile) async {
    if (_isSharingCard) return;
    setState(() => _isSharingCard = true);
    try {
      await Future.delayed(const Duration(milliseconds: 60));
      final ok = await SharePlayerCardHelper.shareBoundaryAsImage(
        boundaryKey: _shareCardKey,
        playerName: profile.name,
      );
      if (!mounted) return;
      if (!ok) {
        showFlashBarError(
          context: context,
          title: 'تعذر تجهيز البطاقة',
          text: 'حاول مرة أخرى لمشاركة بطاقتك الرياضية.',
        );
      }
    } catch (_) {
      if (!mounted) return;
      showFlashBarError(
        context: context,
        title: 'تعذر مشاركة البطاقة',
        text: 'حدث خطأ أثناء تجهيز صورة البطاقة.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSharingCard = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final loggedIn = Auth().loggedIn;
    final profileState = ref.watch(mySportsProfileProvider);
    final notifier = ref.read(mySportsProfileProvider.notifier);

    final profile = profileState.data ??
        (loggedIn
            ? SportsProfileModel(
                userId: Auth().user.user.id,
                name: Auth().name,
              )
            : null);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const MainAppBarWidget(title: 'ملفي الرياضي'),
      body: !loggedIn
          ? SingleChildScrollView(
              child: SportsProfileGuestPromptWidget(
                onLoginTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LogInPage()),
                  );
                  _refreshAuthState();
                },
                onSettingsTap: () {
                  navigateTo(
                    context,
                    SettingsPage(onSuccess: _refreshAuthState),
                  );
                },
              ),
            )
          : profileState.stateData == States.loading && profile == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: notifier.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 28.h),
                    children: [
                      RepaintBoundary(
                        key: _shareCardKey,
                        child: Container(
                          color: _isSharingCard
                              ? colors.background
                              : Colors.transparent,
                          padding: _isSharingCard
                              ? EdgeInsets.all(12.w)
                              : EdgeInsets.zero,
                          child: Column(
                            children: [
                              PlayerIdentityHeroCardWidget(
                                profile: profile!,
                                isOwnProfile: true,
                                isSharing: _isSharingCard,
                                showBrandHeader: _isSharingCard,
                                onEditTap: () async {
                                  final updated =
                                      await Navigator.of(context).push<bool>(
                                    MaterialPageRoute(
                                      builder: (_) => EditSportsProfilePage(
                                        initialProfile: profile,
                                      ),
                                    ),
                                  );
                                  if (updated == true) {
                                    notifier.load();
                                  }
                                },
                                onShareTap: () => _sharePlayerCard(profile),
                              ),
                              12.h.verticalSpace,
                              PlayerCareerStatsGridWidget(stats: profile.stats),
                            ],
                          ),
                        ),
                      ),
                      if (profile.teams.isNotEmpty) ...[
                        12.h.verticalSpace,
                        PlayerTeamsStripWidget(
                          teams: profile.teams,
                          onTeamTap: (team) async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => UserTeamDetailsPage(
                                  teamId: team.id,
                                  initialName: team.name,
                                ),
                              ),
                            );
                            notifier.load();
                          },
                        ),
                      ],
                      12.h.verticalSpace,
                      PlayerLeagueHistorySectionWidget(
                        history: profile.leagueHistory,
                      ),
                      12.h.verticalSpace,
                      SportsProfileHubSectionWidget(
                        badges: profile.badges,
                        onMyTeamsTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const MyUserTeamsPage(initialTabIndex: 0),
                            ),
                          );
                          notifier.load();
                        },
                        onTeamInvitesTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const MyUserTeamsPage(initialTabIndex: 1),
                            ),
                          );
                          notifier.load();
                        },
                        onLeagueInvitesTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const MyUserTeamsPage(initialTabIndex: 2),
                            ),
                          );
                          notifier.load();
                        },
                        onPersonalInfoTap: () {
                          navigateTo(
                            context,
                            EditProfilePage(onSuccess: _refreshAuthState),
                          );
                        },
                        onSettingsTap: () {
                          navigateTo(
                            context,
                            SettingsPage(onSuccess: _refreshAuthState),
                          );
                        },
                        onSupportTap: () {
                          scrollShowModalBottomSheetWidget(
                            title: S.of(context).support,
                            fontSize: 13.4.sp,
                            context: context,
                            page: const SupportChannelsBottomSheet(),
                          );
                        },
                        onLogoutTap: () {
                          scrollShowModalBottomSheetWidget(
                            title: 'تسجيل الخروج',
                            fontSize: 13.4.sp,
                            context: context,
                            page: LogoutOrDeleteAccountBottomSheet(
                              onSuccess: _refreshAuthState,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
    );
  }
}
