import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../generated/l10n.dart';

class ConfirmLeavePageDialogWidget extends StatelessWidget {
  const ConfirmLeavePageDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AlertDialog(
      title: Text(
        S.of(context).confirmLeavePageTitle,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: colors.textTitle,
        ),
      ),
      content: Text(
        S.of(context).confirmLeavePageDescription,
        style: TextStyle(
          fontSize: 11.8.sp,
          fontWeight: FontWeight.w400,
          color: colors.textSecondary,
        ),
      ),
      backgroundColor: colors.surface,
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: Text(
            S.of(context).confirmLeavePageContinue,
            style: TextStyle(
              color: colors.secondaryButtonFg,
              fontSize: 11.sp,
            ),
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primaryButtonBg,
            foregroundColor: colors.primaryButtonFg,
          ),
          child: Text(
            ' ${S.of(context).confirmLeavePageBack} ',
            style: TextStyle(fontSize: 11.sp),
          ),
        ),
      ],
    );
  }

  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const ConfirmLeavePageDialogWidget(),
    );

    return result ?? false;
  }
}
