
import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';

class VarReviewAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  const VarReviewAppBarWidget({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppBar(
      centerTitle: true,
      surfaceTintColor: Colors.transparent,
      leading: const BackButton(color: Colors.white),
      backgroundColor:
          context.isDarkMode ? colors.background : AppColors.secondaryColor,
      title: const AutoSizeTextWidget(
        text: 'VAR',
        colorText: Colors.white,
      ),
    );
  }
}