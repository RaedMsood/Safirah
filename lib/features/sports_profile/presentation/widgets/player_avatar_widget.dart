import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';

class PlayerAvatarWidget extends StatelessWidget {
  const PlayerAvatarWidget({
    super.key,
    this.imageUrl,
    this.localFilePath,
    this.size = 74,
    this.jerseyNumber,
    this.borderRadius = 20,
  });

  final String? imageUrl;
  final String? localFilePath;
  final double size;
  final int? jerseyNumber;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasLocal = localFilePath != null &&
        localFilePath!.trim().isNotEmpty &&
        File(localFilePath!.trim()).existsSync();
    final hasRemote = imageUrl != null && imageUrl!.trim().isNotEmpty;

    Widget fallback() => Center(
          child: Padding(
            padding: EdgeInsets.all((size * 0.22).w),
            child: SvgPicture.asset(AppIcons.logo, fit: BoxFit.contain),
          ),
        );

    Widget content;
    if (hasLocal) {
      content = Image.file(
        File(localFilePath!.trim()),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
      );
    } else if (hasRemote) {
      content = CachedNetworkImage(
        imageUrl: imageUrl!.trim(),
        fit: BoxFit.cover,
        placeholder: (_, __) => fallback(),
        errorWidget: (_, __, ___) => fallback(),
      );
    } else {
      content = fallback();
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size.w,
          height: size.w,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.nestedSurface,
            borderRadius: BorderRadius.circular(borderRadius.r),
            border: Border.all(color: colors.borderSubtle, width: 1.2),
          ),
          child: content,
        ),
        if (jerseyNumber != null)
          Positioned(
            bottom: -6.h,
            left: -6.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: colors.surface, width: 1.5),
              ),
              child: AutoSizeTextWidget(
                text: '#$jerseyNumber',
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                colorText: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}
