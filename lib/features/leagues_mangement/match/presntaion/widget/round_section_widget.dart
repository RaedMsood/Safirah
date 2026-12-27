import 'package:flutter/material.dart';

import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/round_model.dart';
import 'group_card_widget.dart';

class RoundSectionWidget extends StatelessWidget {
  final RoundModel round;
  final String leagueSyncId;
  final String matchFilter;
  final String role;
  final bool isPointsLeague;

  const RoundSectionWidget({
    super.key,
    required this.round,
    required this.role,
    required this.leagueSyncId,
    required this.matchFilter,
    this.isPointsLeague = false,
  });

  String _displayRoundTitle() {
    if (!isPointsLeague) return round.roundName;
    final match = RegExp(r'(\d+)$').firstMatch(round.roundName.trim());
    if (match != null) {
      return 'الجولة ${match.group(1)}';
    }
    return round.roundName;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AutoSizeTextWidget(text: _displayRoundTitle()),
        ),
        ...round.groups.map<Widget>((groupWithMatches) {
          return groupWithMatches.matches.isEmpty
              ? const SizedBox()
              : GroupCardWidget(
                  round: round,
                  role: role,
                  groupWithMatches: groupWithMatches,
                  leagueSyncId: leagueSyncId,
                  matchFilter: matchFilter,
                  showGroupHeader: !isPointsLeague,
                );
        }),
      ],
    );
  }
}
