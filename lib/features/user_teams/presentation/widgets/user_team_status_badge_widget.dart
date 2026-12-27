import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/buttons/default_button.dart';

class UserTeamStatusBadgeWidget extends StatelessWidget {
  const UserTeamStatusBadgeWidget({
    super.key,
    required this.text,
    required this.color,
  });

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: AutoSizeTextWidget(
        text: text,
        fontSize: 10.sp,
        fontWeight: FontWeight.w600,
        colorText: color,
      ),
    );
  }
}

class UserTeamErrorRetryWidget extends StatelessWidget {
  const UserTeamErrorRetryWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AutoSizeTextWidget(
              text: message,
              fontSize: 12.sp,
              colorText: colors.textSecondary,
              textAlign: TextAlign.center,
            ),
            12.h.verticalSpace,
            DefaultButtonWidget(
              text: 'إعادة المحاولة',
              width: 150.w,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class UserTeamEmptyHintWidget extends StatelessWidget {
  const UserTeamEmptyHintWidget({
    super.key,
    required this.text,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: AutoSizeTextWidget(
        text: text,
        fontSize: 11.sp,
        colorText: colors.textMuted,
        textAlign: TextAlign.center,
      ),
    );
  }
}
