import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/sports_profile_models.dart';

class PlayerCareerStatsGridWidget extends StatelessWidget {
  const PlayerCareerStatsGridWidget({
    super.key,
    required this.stats,
  });

  final PlayerCareerStatsModel stats;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AutoSizeTextWidget(
            text: 'الإحصائيات التراكمية',
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            colorText: colors.textTitle,
          ),
          10.h.verticalSpace,
          Row(
            children: [
              _StatCell(
                label: 'المباريات',
                value: '${stats.matchesPlayed}',
                color: colors.textTitle,
              ),
              8.w.horizontalSpace,
              _StatCell(
                label: 'الأهداف',
                value: '${stats.goals}',
                color: AppColors.primaryColor,
                tinted: true,
              ),
              8.w.horizontalSpace,
              _StatCell(
                label: 'الصناعات',
                value: '${stats.assists}',
                color: const Color(0xff15803D),
                tinted: true,
              ),
              8.w.horizontalSpace,
              _StatCell(
                label: 'المساهمات',
                value: '${stats.goalContributions}',
                color: colors.textTitle,
              ),
            ],
          ),
          8.h.verticalSpace,
          Row(
            children: [
              _StatCell(
                label: 'الدوريات',
                value: '${stats.leaguesPlayed}',
                color: colors.textTitle,
              ),
              8.w.horizontalSpace,
              _StatCell(
                label: 'البطولات',
                value: '${stats.titlesWon}',
                color: const Color(0xffC27803),
                tinted: stats.titlesWon > 0,
              ),
              8.w.horizontalSpace,
              _StatCell(
                label: 'صفراء',
                value: '${stats.yellowCards}',
                color: const Color(0xffCA8A04),
              ),
              8.w.horizontalSpace,
              _StatCell(
                label: 'حمراء',
                value: '${stats.redCards}',
                color: AppColors.dangerColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    required this.color,
    this.tinted = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 9.h, horizontal: 4.w),
        decoration: BoxDecoration(
          color: tinted ? color.withValues(alpha: 0.08) : colors.nestedSurface,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            AutoSizeTextWidget(
              text: value,
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              colorText: color,
              maxLines: 1,
            ),
            2.h.verticalSpace,
            AutoSizeTextWidget(
              text: label,
              fontSize: 9.5.sp,
              colorText: colors.textMuted,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
