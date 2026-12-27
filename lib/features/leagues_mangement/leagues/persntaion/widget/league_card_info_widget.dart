import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/league_model.dart';

class LeagueCardInfoWidget extends StatelessWidget {
  final LeagueModel leagueModel;
  final Color cardBg;

  const LeagueCardInfoWidget({
    super.key,
    required this.leagueModel,
    required this.cardBg,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final organizer = (leagueModel.nameOrganizer ?? '').trim();
    final suspendedReason = (leagueModel.suspendedReason ?? '').trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: AutoSizeTextWidget(
                text: (leagueModel.name ?? '').trim(),
                fontSize: 13.5.sp,
                minFontSize: 11,
                fontWeight: FontWeight.w700,
                colorText: isDark ? colors.textTitle : const Color(0xff1E2433),
                maxLines: 1,
              ),
            ),
            if (leagueModel.isSuspended) ...[
              8.w.horizontalSpace,
              _buildSuspendedPill(isDark),
            ],
          ],
        ),
        if (leagueModel.isSuspended && suspendedReason.isNotEmpty) ...[
          4.h.verticalSpace,
          AutoSizeTextWidget(
            text: suspendedReason,
            fontSize: 10.sp,
            minFontSize: 9,
            colorText: AppColors.dangerColor,
            maxLines: 1,
          ),
        ] else if (organizer.isNotEmpty) ...[
          5.h.verticalSpace,
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 13.sp,
                color: colors.iconMuted,
              ),
              4.w.horizontalSpace,
              Expanded(
                child: AutoSizeTextWidget(
                  text: organizer,
                  fontSize: 10.5.sp,
                  minFontSize: 9,
                  colorText: colors.textSecondary,
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSuspendedPill(bool isDark) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColors.dangerColor.withValues(alpha: isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.dangerColor.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.block_rounded,
            size: 10.sp,
            color: AppColors.dangerColor,
          ),
          3.w.horizontalSpace,
          AutoSizeTextWidget(
            text: 'موقوف',
            fontSize: 9.5.sp,
            minFontSize: 8,
            fontWeight: FontWeight.w600,
            colorText: AppColors.dangerColor,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

class LeagueCardFooterWidget extends StatelessWidget {
  final LeagueModel leagueModel;

  const LeagueCardFooterWidget({
    super.key,
    required this.leagueModel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    final maxTeams = leagueModel.maxTeams ?? 0;
    final playersPerTeam =
        (leagueModel.maxMainPlayers ?? 0) + (leagueModel.maxSubPlayers ?? 0);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: colors.nestedSurface,
        borderRadius: BorderRadius.circular(10.r),
        border: isDark
            ? Border.all(color: colors.borderSubtle, width: 0.7)
            : null,
      ),
      child: Row(
        children: [
          if (maxTeams > 0) ...[
            _metaItem(
              context: context,
              iconWidget: Icon(
                Icons.shield_outlined,
                size: 13.sp,
                color: colors.iconAccent,
              ),
              label: '$maxTeams فرق',
            ),
          ],
          if (maxTeams > 0 && playersPerTeam > 0) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: Container(
                width: 1,
                height: 12.h,
                color: colors.divider,
              ),
            ),
          ],
          if (playersPerTeam > 0) ...[
            _metaItem(
              context: context,
              iconWidget: SvgPicture.asset(
                AppIcons.players,
                width: 13.w,
                height: 13.w,
                colorFilter: ColorFilter.mode(
                  colors.iconAccent,
                  BlendMode.srcIn,
                ),
              ),
              label: '$playersPerTeam لاعب/فريق',
            ),
          ],
          if (maxTeams <= 0 && playersPerTeam <= 0)
            _metaItem(
              context: context,
              iconWidget: Icon(
                Icons.sports_soccer_rounded,
                size: 13.sp,
                color: colors.iconAccent,
              ),
              label: 'تفاصيل الدوري',
            ),
        ],
      ),
    );
  }

  Widget _metaItem({
    required BuildContext context,
    required Widget iconWidget,
    required String label,
  }) {
    final colors = context.appColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        iconWidget,
        4.w.horizontalSpace,
        AutoSizeTextWidget(
          text: label,
          fontSize: 10.sp,
          minFontSize: 9,
          fontWeight: FontWeight.w500,
          colorText: colors.textSecondary,
          maxLines: 1,
        ),
      ],
    );
  }
}
