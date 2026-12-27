import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/buttons/default_button.dart';
import '../../data/model/sports_profile_models.dart';

class SportsProfileHubSectionWidget extends StatelessWidget {
  const SportsProfileHubSectionWidget({
    super.key,
    required this.badges,
    required this.onMyTeamsTap,
    required this.onTeamInvitesTap,
    required this.onLeagueInvitesTap,
    required this.onPersonalInfoTap,
    required this.onSettingsTap,
    required this.onSupportTap,
    required this.onLogoutTap,
  });

  final SportsProfileBadgesModel badges;
  final VoidCallback onMyTeamsTap;
  final VoidCallback onTeamInvitesTap;
  final VoidCallback onLeagueInvitesTap;
  final VoidCallback onPersonalInfoTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onSupportTap;
  final VoidCallback onLogoutTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: colors.borderSubtle),
          ),
          child: Column(
            children: [
              _HubTile(
                icon: Icons.groups_rounded,
                title: 'فرقي الخاصة',
                subtitle: badges.myTeamsCount > 0
                    ? '${badges.myTeamsCount} فريق'
                    : 'أنشئ فريقك وأدر لاعبيك',
                onTap: onMyTeamsTap,
              ),
              Divider(height: 1, color: colors.borderSubtle),
              _HubTile(
                icon: Icons.mail_outline_rounded,
                title: 'دعوات الفرق الواردة',
                badgeCount: badges.incomingTeamInvitationsCount,
                onTap: onTeamInvitesTap,
              ),
              Divider(height: 1, color: colors.borderSubtle),
              _HubTile(
                icon: Icons.emoji_events_outlined,
                title: 'دعوات وطلبات الدوريات',
                badgeCount: badges.incomingLeagueInvitationsCount,
                onTap: onLeagueInvitesTap,
              ),
            ],
          ),
        ),
        12.h.verticalSpace,
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: colors.borderSubtle),
          ),
          child: Column(
            children: [
              _HubTile(
                icon: Icons.person_outline_rounded,
                title: 'بيانات الحساب الأساسية',
                onTap: onPersonalInfoTap,
              ),
              Divider(height: 1, color: colors.borderSubtle),
              _HubTile(
                icon: Icons.settings_outlined,
                title: 'الإعدادات والمظهر',
                onTap: onSettingsTap,
              ),
              Divider(height: 1, color: colors.borderSubtle),
              _HubTile(
                icon: Icons.support_agent_outlined,
                title: 'الدعم والمساعدة',
                onTap: onSupportTap,
              ),
              Divider(height: 1, color: colors.borderSubtle),
              _HubTile(
                icon: Icons.logout_rounded,
                title: 'تسجيل الخروج',
                isDanger: true,
                onTap: onLogoutTap,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.badgeCount = 0,
    this.isDanger = false,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final int badgeCount;
  final bool isDanger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final iconColor = isDanger ? AppColors.dangerColor : AppColors.primaryColor;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 34.w,
              height: 34.w,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 18.sp, color: iconColor),
            ),
            12.w.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AutoSizeTextWidget(
                    text: title,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    colorText:
                        isDanger ? AppColors.dangerColor : colors.textTitle,
                  ),
                  if (subtitle != null) ...[
                    2.h.verticalSpace,
                    AutoSizeTextWidget(
                      text: subtitle!,
                      fontSize: 10.sp,
                      colorText: colors.textMuted,
                    ),
                  ],
                ],
              ),
            ),
            if (badgeCount > 0) ...[
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.dangerColor,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: AutoSizeTextWidget(
                  text: '$badgeCount',
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  colorText: Colors.white,
                ),
              ),
              8.w.horizontalSpace,
            ],
            Icon(
              Icons.chevron_right_rounded,
              size: 18.sp,
              color: colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class SportsProfileGuestPromptWidget extends StatelessWidget {
  const SportsProfileGuestPromptWidget({
    super.key,
    required this.onLoginTap,
    required this.onSettingsTap,
  });

  final VoidCallback onLoginTap;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(18.w),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: colors.borderSubtle),
            ),
            child: Column(
              children: [
                Container(
                  width: 56.w,
                  height: 56.w,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Icon(
                    Icons.sports_soccer_rounded,
                    size: 28.sp,
                    color: AppColors.primaryColor,
                  ),
                ),
                12.h.verticalSpace,
                AutoSizeTextWidget(
                  text: 'ابنِ ملفك الرياضي في صافرة',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  colorText: colors.textTitle,
                  textAlign: TextAlign.center,
                ),
                6.h.verticalSpace,
                AutoSizeTextWidget(
                  text:
                      'سجّل الدخول لإضافة صورتك ومركزك في الملعب، ومتابعة أهدافك وصناعاتك وبطولاتك وإنشاء فريقك الخاص.',
                  fontSize: 11.sp,
                  colorText: colors.textMuted,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                ),
                16.h.verticalSpace,
                DefaultButtonWidget(
                  text: 'تسجيل الدخول',
                  background: AppColors.primaryColor,
                  textColor: Colors.white,
                  onPressed: onLoginTap,
                ),
              ],
            ),
          ),
          12.h.verticalSpace,
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: colors.borderSubtle),
            ),
            child: _HubTile(
              icon: Icons.settings_outlined,
              title: 'الإعدادات والمظهر',
              onTap: onSettingsTap,
            ),
          ),
        ],
      ),
    );
  }
}
