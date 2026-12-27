import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_theme_colors.dart';

class UserTeamAvatarWidget extends StatelessWidget {
  const UserTeamAvatarWidget({
    super.key,
    this.imageUrl,
    this.localFilePath,
    this.size = 48,
    this.borderRadius = 12,
  });

  final String? imageUrl;
  final String? localFilePath;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasLocal = localFilePath != null &&
        localFilePath!.trim().isNotEmpty &&
        File(localFilePath!.trim()).existsSync();
    final hasRemote = imageUrl != null && imageUrl!.trim().isNotEmpty;

    Widget fallback() {
      return Center(
        child: Padding(
          padding: EdgeInsets.all((size * 0.22).w),
          child: SvgPicture.asset(
            AppIcons.logo,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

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

    return Container(
      width: size.w,
      height: size.w,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.nestedSurface,
        borderRadius: BorderRadius.circular(borderRadius.r),
        border: Border.all(color: colors.borderSubtle, width: 1),
      ),
      child: content,
    );
  }
}
