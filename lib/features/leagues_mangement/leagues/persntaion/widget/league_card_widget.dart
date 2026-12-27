import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:safirah/features/authorization/presentation/riverpod/authorization_providers.dart';

import '../../../../../core/helpers/navigateTo.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../data/model/league_model.dart';
import '../page/details_league_user_page.dart';
import '../page/details_league_widget.dart';
import 'league_card_image_widget.dart';
import 'league_card_info_widget.dart';

class LeagueCardWidget extends ConsumerWidget {
  final LeagueModel leagueModel;
  final String imageUrl;

  const LeagueCardWidget({
    super.key,
    required this.leagueModel,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final cardBg = colors.surface;
    final isSuspended = leagueModel.isSuspended;

    final canEditAsync = ref.watch(canEditLeagueProvider(leagueModel.syncId));
    final canEdit = canEditAsync.asData?.value ?? false;

    final borderColor = isSuspended
        ? AppColors.dangerColor.withValues(alpha: 0.45)
        : colors.borderSubtle;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () {
            final page = canEdit
                ? DetailsLeagueWidget(leagueSyncId: leagueModel.syncId)
                : (leagueModel.canWatch == false
                    ? DetailsLeagueUserPage(leagueSyncId: leagueModel.syncId)
                    : DetailsLeagueWidget(leagueSyncId: leagueModel.syncId));

            navigateTo(context, page);
          },
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    LeagueCardImageWidget(
                      leagueModel: leagueModel,
                      fallbackImageUrl: imageUrl,
                    ),
                    12.w.horizontalSpace,
                    Expanded(
                      child: LeagueCardInfoWidget(
                        leagueModel: leagueModel,
                        cardBg: cardBg,
                      ),
                    ),
                  ],
                ),
                10.h.verticalSpace,
                LeagueCardFooterWidget(leagueModel: leagueModel),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
