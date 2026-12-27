import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/user_team_models.dart';

class SquadCountersSummaryWidget extends StatelessWidget {
  const SquadCountersSummaryWidget({
    super.key,
    required this.mainCount,
    required this.subCount,
    required this.totalCount,
    required this.limits,
  });

  final int mainCount;
  final int subCount;
  final int totalCount;
  final EligibleRosterResponseModel limits;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isFullyComplete =
        limits.requiredTotal > 0 && totalCount == limits.requiredTotal;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SquadCounterBox(
                label: 'أساسي',
                value: '$mainCount / ${limits.maxMainPlayers}',
                highlight: mainCount == limits.maxMainPlayers,
              ),
              8.w.horizontalSpace,
              _SquadCounterBox(
                label: 'احتياط',
                value: '$subCount / ${limits.maxSubPlayers}',
                highlight: subCount == limits.maxSubPlayers,
              ),
              8.w.horizontalSpace,
              _SquadCounterBox(
                label: 'الإجمالي',
                value: '$totalCount / ${limits.requiredTotal}',
                highlight: isFullyComplete,
              ),
            ],
          ),
          8.h.verticalSpace,
          AutoSizeTextWidget(
            text: isFullyComplete
                ? 'القائمة مكتملة بالكامل وجاهزة للاعتماد.'
                : 'الحد الأدنى للانضمام ${limits.maxMainPlayers} لاعب، ويمكنك استكمال الاحتياط (${limits.maxSubPlayers}) قبل اعتماد المنظم. الكابتن غير ملزم باللعب.',
            fontSize: 10.sp,
            colorText:
                isFullyComplete ? const Color(0xff15803D) : colors.textMuted,
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}

class _SquadCounterBox extends StatelessWidget {
  const _SquadCounterBox({
    required this.label,
    required this.value,
    required this.highlight,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final fg = highlight ? const Color(0xff15803D) : colors.textTitle;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: highlight
              ? const Color(0xff15803D).withValues(alpha: 0.08)
              : colors.nestedSurface,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            AutoSizeTextWidget(
              text: label,
              fontSize: 10.sp,
              colorText: colors.textMuted,
            ),
            3.h.verticalSpace,
            AutoSizeTextWidget(
              text: value,
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              colorText: fg,
            ),
          ],
        ),
      ),
    );
  }
}

class SelectableRosterMemberCardWidget extends StatelessWidget {
  const SelectableRosterMemberCardWidget({
    super.key,
    required this.member,
    required this.selectedStatus,
    required this.hasSubSlots,
    required this.onStatusChanged,
  });

  final EligibleRosterMemberModel member;
  final String? selectedStatus;
  final bool hasSubSlots;
  final ValueChanged<String?> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final disabled = member.isConflictInAnotherTeam;

    Widget chip(String title, String? targetStatus) {
      final active = selectedStatus == targetStatus;
      return InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: disabled ? null : () => onStatusChanged(targetStatus),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: active && targetStatus != null
                ? AppColors.primaryColor
                : colors.nestedSurface,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: active && targetStatus != null
                  ? AppColors.primaryColor
                  : colors.borderSubtle,
            ),
          ),
          child: AutoSizeTextWidget(
            text: title,
            fontSize: 10.sp,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            colorText: active && targetStatus != null
                ? Colors.white
                : colors.textSecondary,
          ),
        ),
      );
    }

    return Opacity(
      opacity: disabled ? 0.55 : 1,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: selectedStatus != null
                ? AppColors.primaryColor.withValues(alpha: 0.45)
                : colors.borderSubtle,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16.r,
                  backgroundColor: colors.nestedSurface,
                  child: AutoSizeTextWidget(
                    text: member.name.isNotEmpty ? member.name[0] : 'ل',
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    colorText: AppColors.primaryColor,
                  ),
                ),
                10.w.horizontalSpace,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AutoSizeTextWidget(
                        text: member.name,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        colorText: colors.textTitle,
                        maxLines: 1,
                      ),
                      if (member.isCaptain)
                        AutoSizeTextWidget(
                          text: 'كابتن الفريق',
                          fontSize: 9.5.sp,
                          colorText: AppColors.primaryColor,
                        ),
                    ],
                  ),
                ),
                if (disabled)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.dangerColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: AutoSizeTextWidget(
                      text: member.conflictTeamName != null
                          ? 'مشارك مع ${member.conflictTeamName}'
                          : 'مشارك مع فريق آخر',
                      fontSize: 9.5.sp,
                      colorText: AppColors.dangerColor,
                    ),
                  ),
              ],
            ),
            if (!disabled) ...[
              10.h.verticalSpace,
              Row(
                children: [
                  chip('غير مشارك', null),
                  6.w.horizontalSpace,
                  chip('أساسي', 'main'),
                  if (hasSubSlots) ...[
                    6.w.horizontalSpace,
                    chip('احتياط', 'sub'),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
