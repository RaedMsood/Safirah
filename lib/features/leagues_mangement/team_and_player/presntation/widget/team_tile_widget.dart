import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';

import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/online_images_widget.dart';

class TeamTileWidget extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final VoidCallback onTap;

  const TeamTileWidget(
      {super.key, required this.name,
        this.avatarUrl,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final avatarBg =
        context.isDarkMode ? colors.surfaceElevated : Colors.grey[300];
    final imageUrl = avatarUrl?.trim() ?? '';

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            imageUrl.isEmpty
                ? CircleAvatar(
                    backgroundColor: avatarBg,
                  )
                : OnlineImagesWidget(
                    imageUrl: imageUrl,
                    circularImage: true,
                    circularRadius: 20.r,
                    size: Size(40.r, 40.r),
                    backgroundColor: avatarBg,
                  ),
            const SizedBox(width: 10),
            Expanded(child: AutoSizeTextWidget(text: name, fontSize: 14.sp)),
          ],
        ),
      ),
    );
  }
}
