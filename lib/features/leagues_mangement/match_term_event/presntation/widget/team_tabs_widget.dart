import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import '../../../team_and_player/data/model/team_model.dart';

class TeamTabsWidget extends StatelessWidget {
  final TeamModel homeTeam;
  final TeamModel awayTeam;

  const TeamTabsWidget({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.all(8.0.w),
      child: Container(
        height: 40.h,
        padding: EdgeInsets.all(3.r),
        decoration: BoxDecoration(
          color: colors.inactiveTabBg,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: TabBar(
          dividerColor: Colors.transparent,
          tabAlignment: TabAlignment.fill,
          indicator: BoxDecoration(
            color: colors.activeTabBg,
            borderRadius: BorderRadius.circular(8.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 4.5.w),
          indicatorSize: TabBarIndicatorSize.tab,
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          labelPadding: EdgeInsets.zero,
          // indicatorPadding:
          // EdgeInsets.symmetric(horizontal: 4.5.w, vertical: 2),
          labelColor: colors.activeTabFg,
          unselectedLabelColor: context.isDarkMode
              ? colors.inactiveTabFg
              : AppColors.secondaryColor,
          tabs: [
            Tab(text: homeTeam.teamName),
            Tab(text: awayTeam.teamName),
          ],
        ),
      ),
    );
  }
}
