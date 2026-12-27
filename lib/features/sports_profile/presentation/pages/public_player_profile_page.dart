import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/flash_bar_helper.dart';
import '../../../../core/state/state.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../../user_teams/presentation/widgets/user_team_status_badge_widget.dart';
import '../../data/model/sports_profile_models.dart';
import '../helpers/share_player_card_helper.dart';
import '../riverpod/sports_profile_riverpod.dart';
import '../widgets/player_career_stats_grid_widget.dart';
import '../widgets/player_identity_hero_card_widget.dart';
import '../widgets/player_teams_and_history_widget.dart';

class PublicPlayerProfilePage extends ConsumerStatefulWidget {
  const PublicPlayerProfilePage({
    super.key,
    required this.userId,
    this.initialName,
  });

  final int userId;
  final String? initialName;

  @override
  ConsumerState<PublicPlayerProfilePage> createState() =>
      _PublicPlayerProfilePageState();
}

class _PublicPlayerProfilePageState
    extends ConsumerState<PublicPlayerProfilePage> {
  final GlobalKey _shareCardKey = GlobalKey();
  bool _isSharingCard = false;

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
          text: 'حاول مرة أخرى لمشاركة بطاقة اللاعب.',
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
    final state = ref.watch(publicPlayerProfileProvider(widget.userId));
    final notifier =
        ref.read(publicPlayerProfileProvider(widget.userId).notifier);
    final profile = state.data;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: SecondaryAppBarWidget(
        title: profile?.name.isNotEmpty == true
            ? profile!.name
            : (widget.initialName ?? 'الملف الرياضي'),
      ),
      body: SafeArea(
        child: state.stateData == States.loading && profile == null
            ? const Center(child: CircularProgressIndicator())
            : profile == null
                ? UserTeamErrorRetryWidget(
                    message: SportsProfileApiErrors.extractMessage(
                      state.exception,
                    ),
                    onRetry: notifier.load,
                  )
                : RefreshIndicator(
                    onRefresh: notifier.load,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(12.w),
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
                                  profile: profile,
                                  isOwnProfile: false,
                                  isSharing: _isSharingCard,
                                  showBrandHeader: _isSharingCard,
                                  onShareTap: () => _sharePlayerCard(profile),
                                ),
                                12.h.verticalSpace,
                                PlayerCareerStatsGridWidget(
                                  stats: profile.stats,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (profile.teams.isNotEmpty) ...[
                          12.h.verticalSpace,
                          PlayerTeamsStripWidget(teams: profile.teams),
                        ],
                        12.h.verticalSpace,
                        PlayerLeagueHistorySectionWidget(
                          history: profile.leagueHistory,
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
