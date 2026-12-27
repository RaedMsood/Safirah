import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import '../../data/model/team_model.dart';
import '../state_mangment/riverpod.dart';
import 'player_avatar_widget.dart';

class PlayerTilesWidget extends ConsumerWidget {
  const PlayerTilesWidget(this.player,
      {super.key, required this.categoryId, required this.leagueSyncId});

  final String leagueSyncId;
  final int categoryId;
  final LeaguePlayerModel player;

  @override
  Widget build(BuildContext context, ref) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(11.w),
      decoration: BoxDecoration(
        color: isDark ? colors.nestedSurface : const Color(0xffEDF0FF),
        border: isDark ? Border.all(color: colors.borderSubtle) : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const PlayerAvatarWidget(),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                player.id.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.textTitle,
                ),
              ),
              Text(
                '@${player.id ?? 'user${player.id}'}',
                style: TextStyle(
                  color: isDark ? colors.textMuted : Colors.black54,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
              onPressed: () {
                ref
                    .read(setPlayerCategoryProvider.notifier)
                    .deletePlayerCategory(
                        leaguePlayerId: player.id!, categoryId: categoryId);
                ref
                    .read(playersByCategoryProvider((leagueSyncId, categoryId))
                        .notifier)
                    .load();
              },
              icon: Icon(
                Icons.delete,
                color: isDark ? colors.iconMuted : null,
              ))
        ],
      ),
    );
  }
}
