import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../data/model/league_for_prediction_model.dart';
import '../../../data/model/team_matches_model.dart';
import '../match_card_widget.dart';

class TeamMatchesListWidget extends StatelessWidget {
  final TeamMatchesModel data;

  const TeamMatchesListWidget({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: ListView(
        padding: EdgeInsets.only(bottom: 30.h, top: 4.h),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // Current Match
          if (data.current != null) ...[
            _buildMatchCard(
              context: context,
              title: 'مباراة جارية',
              matches: [data.current!],
            ),
            12.h.verticalSpace,
          ],

          // Upcoming Matches
          if (data.upcoming.isNotEmpty) ...[
            _buildMatchCard(
              context: context,
              title: 'مباريات قادمة',
              matches: data.upcoming,
            ),
            12.h.verticalSpace,
          ],

          // Previous Matches
          if (data.previous.isNotEmpty) ...[
            _buildMatchCard(
              context: context,
              title: 'مباريات سابقة',
              matches: data.previous,
            ),
          ],

          // Empty State
          if (data.current == null &&
              data.upcoming.isEmpty &&
              data.previous.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 80.h),
              child: Center(
                child: AutoSizeTextWidget(
                  text: 'لا توجد مباريات متاحة حالياً',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  colorText: colors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMatchCard({
    required BuildContext context,
    required String title,
    required List<TeamMatchItem> matches,
  }) {
    final colors = context.appColors;
    final leagueModel = LeagueForPredictionModel(
      id: 0,
      name: title,
      logo: '', // We can leave it empty, or use a specific icon if supported
      matches: matches.map((e) => e.toMatchPredictionModel()).toList(),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          6.h.verticalSpace,
          AutoSizeTextWidget(
            text: title,
            fontSize: 11.sp,
            fontWeight: FontWeight.w600,
            colorText: colors.textTitle,
          ),
          6.h.verticalSpace,
          MatchCardWidget(
            data: leagueModel,
            date: '',
            hideHeader: true,
          ),
        ],
      ),
    );
  }
}
