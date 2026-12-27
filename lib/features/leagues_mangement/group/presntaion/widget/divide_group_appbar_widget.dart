import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';

class DivideGroupAppBarWidget extends StatelessWidget
    implements PreferredSizeWidget {
  const DivideGroupAppBarWidget({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppBar(
      leading: BackButton(
        color: context.isDarkMode ? colors.iconPrimary : Colors.white,
      ),
      backgroundColor:
          context.isDarkMode ? colors.background : AppColors.secondaryColor,
      title: AutoSizeTextWidget(
        text: 'تقسيم المجموعات',
        colorText: context.isDarkMode ? colors.textTitle : Colors.white,
      ),
      centerTitle: true,
    );
  }
}

