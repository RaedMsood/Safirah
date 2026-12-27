import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/team_model.dart';

class LeaguePlayerManageTileWidget extends StatelessWidget {
  const LeaguePlayerManageTileWidget({
    super.key,
    required this.player,
    required this.canRemove,
    required this.isRemoving,
    required this.onRemove,
  });

  final LeaguePlayerModel player;
  final bool canRemove;
  final bool isRemoving;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final name = (player.name ?? '').trim();
    final hasTeam = (player.teamName ?? '').trim().isNotEmpty;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18.r,
            backgroundColor: colors.nestedSurface,
            child: AutoSizeTextWidget(
              text: name.isNotEmpty ? name[0] : 'ل',
              fontSize: 12.sp,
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
                  text: name.isNotEmpty ? name : 'لاعب',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  colorText: colors.textTitle,
                  maxLines: 1,
                ),
                3.h.verticalSpace,
                AutoSizeTextWidget(
                  text: hasTeam ? player.teamName!.trim() : 'بدون فريق',
                  fontSize: 10.sp,
                  colorText: hasTeam ? colors.textSecondary : colors.textMuted,
                  maxLines: 1,
                ),
              ],
            ),
          ),
          if (canRemove)
            isRemoving
                ? SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : TextButton(
                    onPressed: onRemove,
                    child: AutoSizeTextWidget(
                      text: 'حذف',
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      colorText: AppColors.dangerColor,
                    ),
                  ),
        ],
      ),
    );
  }
}
