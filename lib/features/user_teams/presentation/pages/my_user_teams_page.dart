import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/secondary_app_bar_widget.dart';
import '../widgets/captain_league_invites_tab_widget.dart';
import '../widgets/incoming_player_invites_tab_widget.dart';
import '../widgets/my_teams_list_tab_widget.dart';

class MyUserTeamsPage extends StatelessWidget {
  const MyUserTeamsPage({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DefaultTabController(
      length: 3,
      initialIndex: initialTabIndex.clamp(0, 2),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: const SecondaryAppBarWidget(title: 'فرقي الخاصة'),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 8.h),
                child: Container(
                  height: 40.h,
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
                    tabs: const [
                      Tab(text: 'فرقي'),
                      Tab(text: 'دعوات الفرق'),
                      Tab(text: 'دعوات الدوريات'),
                    ],
                  ),
                ),
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    MyTeamsListTabWidget(),
                    IncomingPlayerInvitesTabWidget(),
                    CaptainLeagueInvitesTabWidget(),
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
