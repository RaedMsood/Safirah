import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/sports_profile_models.dart';
import 'player_avatar_widget.dart';

class PlayerIdentityHeroCardWidget extends StatelessWidget {
  const PlayerIdentityHeroCardWidget({
    super.key,
    required this.profile,
    this.isOwnProfile = false,
    this.onEditTap,
    this.onShareTap,
    this.isSharing = false,
    this.showBrandHeader = false,
  });

  final SportsProfileModel profile;
  final bool isOwnProfile;
  final VoidCallback? onEditTap;
  final VoidCallback? onShareTap;
  final bool isSharing;
  final bool showBrandHeader;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primaryPos = FootballPositions.byCode(profile.primaryPosition);
    final secondaryPos = FootballPositions.byCode(profile.secondaryPosition);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.borderSubtle, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showBrandHeader) ...[
            Row(
              children: [
                SvgPicture.asset(AppIcons.logo, width: 18.w, height: 18.w),
                6.w.horizontalSpace,
                AutoSizeTextWidget(
                  text: 'بطاقة لاعب صافرة',
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  colorText: colors.textMuted,
                ),
              ],
            ),
            10.h.verticalSpace,
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlayerAvatarWidget(
                imageUrl: profile.avatarUrl,
                size: 74,
                jerseyNumber: profile.jerseyNumber,
              ),
              14.w.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoSizeTextWidget(
                      text: profile.name,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      colorText: colors.textTitle,
                      maxLines: 1,
                    ),
                    if ((profile.cityName ?? '').isNotEmpty) ...[
                      3.h.verticalSpace,
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 13.sp,
                            color: colors.textMuted,
                          ),
                          3.w.horizontalSpace,
                          AutoSizeTextWidget(
                            text: profile.cityName!,
                            fontSize: 10.5.sp,
                            colorText: colors.textMuted,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ],
                    8.h.verticalSpace,
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 6.h,
                      children: [
                        if (primaryPos != null)
                          _PositionChip(
                            text: '${primaryPos.labelAr} (${primaryPos.code})',
                            color: primaryPos.accentColor,
                            filled: true,
                          )
                        else
                          _PositionChip(
                            text: 'المركز غير محدد',
                            color: colors.textMuted,
                            filled: false,
                          ),
                        if (secondaryPos != null)
                          _PositionChip(
                            text:
                                '${secondaryPos.labelAr} (${secondaryPos.code})',
                            color: secondaryPos.accentColor,
                            filled: false,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if ((profile.bio ?? '').isNotEmpty) ...[
            12.h.verticalSpace,
            AutoSizeTextWidget(
              text: profile.bio!,
              fontSize: 11.sp,
              colorText: colors.textSecondary,
              maxLines: 3,
            ),
          ],
          12.h.verticalSpace,
          Row(
            children: [
              _TraitBox(
                label: 'القدم المفضلة',
                value: PreferredFootValues.labelOf(profile.preferredFoot),
              ),
              8.w.horizontalSpace,
              _TraitBox(
                label: 'الطول',
                value:
                    profile.heightCm != null ? '${profile.heightCm} سم' : '—',
              ),
              8.w.horizontalSpace,
              _TraitBox(
                label: 'الوزن',
                value:
                    profile.weightKg != null ? '${profile.weightKg} كجم' : '—',
              ),
            ],
          ),
          if (!isSharing && (onEditTap != null || onShareTap != null)) ...[
            12.h.verticalSpace,
            Divider(height: 1, color: colors.borderSubtle),
            10.h.verticalSpace,
            Row(
              children: [
                if (isOwnProfile && onEditTap != null) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEditTap,
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 15.sp,
                        color: AppColors.primaryColor,
                      ),
                      label: AutoSizeTextWidget(
                        text: 'تعديل الملف الرياضي',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        colorText: AppColors.primaryColor,
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size.fromHeight(38.h),
                        side: BorderSide(
                          color: AppColors.primaryColor.withValues(alpha: 0.45),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                    ),
                  ),
                  8.w.horizontalSpace,
                ],
                if (onShareTap != null)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onShareTap,
                      icon: Icon(
                        Icons.share_outlined,
                        size: 15.sp,
                        color: Colors.white,
                      ),
                      label: AutoSizeTextWidget(
                        text: 'مشاركة البطاقة',
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        colorText: Colors.white,
                      ),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        minimumSize: Size.fromHeight(38.h),
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PositionChip extends StatelessWidget {
  const _PositionChip({
    required this.text,
    required this.color,
    required this.filled,
  });

  final String text;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.5.h),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: color.withValues(alpha: filled ? 0.35 : 0.45),
          width: 1,
        ),
      ),
      child: AutoSizeTextWidget(
        text: text,
        fontSize: 10.sp,
        fontWeight: FontWeight.w700,
        colorText: color,
      ),
    );
  }
}

class _TraitBox extends StatelessWidget {
  const _TraitBox({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: colors.nestedSurface,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          children: [
            AutoSizeTextWidget(
              text: label,
              fontSize: 9.5.sp,
              colorText: colors.textMuted,
              maxLines: 1,
            ),
            3.h.verticalSpace,
            AutoSizeTextWidget(
              text: value,
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
              colorText: colors.textTitle,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
