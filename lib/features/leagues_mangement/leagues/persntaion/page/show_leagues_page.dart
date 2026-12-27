import 'package:flutter/material.dart';
import '../../../../../core/widgets/main_app_bar_widget.dart';
import '../../data/model/league_model.dart';
import '../widget/league_list_widget.dart';

class ShowLeaguesPage extends StatefulWidget {
  const ShowLeaguesPage({super.key});

  static const String routeName = '/show-leagues';

  @override
  State<ShowLeaguesPage> createState() => _ShowLeaguesPageState();
}

class _ShowLeaguesPageState extends State<ShowLeaguesPage> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: MainAppBarWidget(
        title: 'الدوريات',
      ),
      body: SafeArea(
        child: LeaguesListWidget(
          scope: LeagueListScope.all,
        ),
      ),
    );
  }
}
