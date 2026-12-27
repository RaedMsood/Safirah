import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/league_edit_models.dart';

class EditLeagueConstraintsBannerWidget extends StatelessWidget {
  const EditLeagueConstraintsBannerWidget({
    super.key,
    required this.constraints,
    required this.candidateMaxTeams,
    required this.candidateMaxMain,
    required this.candidateMaxSub,
    this.validationError,
  });

  final LeagueEditConstraintsModel constraints;
  final int candidateMaxTeams;
  final int candidateMaxMain;
  final int candidateMaxSub;
  final String? validationError;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    if (!constraints.canEditStructure) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: const Color(0xffC27803).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: AutoSizeTextWidget(
          text:
              'تم اعتماد الفرق لهذا الدوري؛ يمكنك الآن تعديل اسم الدوري والشعار فقط.',
          fontSize: 10.5.sp,
          colorText: const Color(0xffC27803),
          maxLines: 2,
        ),
      );
    }

    final totalPerTeam = candidateMaxMain + candidateMaxSub;
    final totalCapacity = candidateMaxTeams * totalPerTeam;
    final hasError = validationError != null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: hasError
            ? AppColors.dangerColor.withValues(alpha: 0.08)
            : colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: hasError
              ? AppColors.dangerColor.withValues(alpha: 0.45)
              : colors.borderSubtle,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MiniMetric(
                label: constraints.isReadyTeams
                    ? 'المقاعد المحجوزة'
                    : 'اللاعبون المقبولون',
                value: constraints.isReadyTeams
                    ? '${constraints.acceptedTeamsCount + constraints.pendingOrganizerInvitesCount}'
                    : '${constraints.currentAcceptedPlayersCount}',
              ),
              8.w.horizontalSpace,
              _MiniMetric(
                label: 'لكل فريق',
                value: '$totalPerTeam لاعب',
              ),
              8.w.horizontalSpace,
              _MiniMetric(
                label: 'إجمالي السعة',
                value: '$totalCapacity لاعب',
                accent: !hasError,
              ),
            ],
          ),
          if (hasError) ...[
            8.h.verticalSpace,
            AutoSizeTextWidget(
              text: validationError!,
              fontSize: 10.5.sp,
              colorText: AppColors.dangerColor,
              fontWeight: FontWeight.w600,
              maxLines: 3,
            ),
          ] else if (!constraints.isReadyTeams) ...[
            8.h.verticalSpace,
            AutoSizeTextWidget(
              text:
                  'عند تقليل عدد الفرق يُعاد لاعبو الفرق المحذوفة تلقائياً إلى قائمة «بدون فريق» دون حذفهم من الدوري.',
              fontSize: 10.sp,
              colorText: colors.textMuted,
              maxLines: 2,
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 7.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: accent
              ? AppColors.primaryColor.withValues(alpha: 0.08)
              : colors.nestedSurface,
          borderRadius: BorderRadius.circular(9.r),
        ),
        child: Column(
          children: [
            AutoSizeTextWidget(
              text: label,
              fontSize: 9.sp,
              colorText: colors.textMuted,
              maxLines: 1,
            ),
            2.h.verticalSpace,
            AutoSizeTextWidget(
              text: value,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
              colorText: accent ? AppColors.primaryColor : colors.textTitle,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
