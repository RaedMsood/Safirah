import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/online_images_widget.dart';
import '../../data/model/league_model.dart';

class LeagueCardImageWidget extends StatelessWidget {
  final LeagueModel leagueModel;
  final String fallbackImageUrl;
  final double? size;

  const LeagueCardImageWidget({
    super.key,
    required this.leagueModel,
    required this.fallbackImageUrl,
    this.size,
  });

  String? get _validLocalPath {
    final local = leagueModel.logoLocalPath?.trim();
    if (local != null && local.isNotEmpty && File(local).existsSync()) {
      return local;
    }
    return null;
  }

  String? get _validRemoteOrPath {
    final primary = leagueModel.logoPath?.trim();
    if (primary != null && primary.isNotEmpty && primary.toLowerCase() != 'null') {
      return primary;
    }
    final fallback = fallbackImageUrl.trim();
    if (fallback.isNotEmpty && fallback.toLowerCase() != 'null') {
      return fallback;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final double boxSize = size ?? 58.w;
    final double radius = 14.r;

    final localPath = _validLocalPath;
    if (localPath != null) {
      return _framedBox(
        size: boxSize,
        radius: radius,
        borderColor: colors.borderSubtle,
        child: Image.file(
          File(localPath),
          fit: BoxFit.cover,
          width: boxSize,
          height: boxSize,
          errorBuilder: (_, __, ___) =>
              _buildEmblemFallback(context, boxSize, radius, isDark),
        ),
      );
    }

    final remotePath = _validRemoteOrPath;
    if (remotePath != null) {
      return _framedBox(
        size: boxSize,
        radius: radius,
        borderColor: colors.borderSubtle,
        child: OnlineImagesWidget(
          imageUrl: remotePath,
          fit: BoxFit.cover,
          size: Size(boxSize, boxSize),
          borderRadius: radius,
          backgroundColor: colors.nestedSurface,
        ),
      );
    }

    return _buildEmblemFallback(context, boxSize, radius, isDark);
  }

  Widget _framedBox({
    required double size,
    required double radius,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 1),
        child: child,
      ),
    );
  }

  Widget _buildEmblemFallback(
    BuildContext context,
    double boxSize,
    double radius,
    bool isDark,
  ) {
    final colors = context.appColors;
    final isSuspended = leagueModel.isSuspended;

    final Color bgColor = isSuspended
        ? (isDark
            ? AppColors.dangerColor.withValues(alpha: 0.14)
            : AppColors.dangerSwatch.shade50)
        : colors.nestedSurface;

    return Container(
      width: boxSize,
      height: boxSize,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: isSuspended
              ? AppColors.dangerColor.withValues(alpha: 0.35)
              : colors.borderSubtle,
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        AppIcons.logo,
        width: boxSize * 0.56,
        height: boxSize * 0.56,
        colorFilter: isSuspended
            ? ColorFilter.mode(AppColors.dangerColor, BlendMode.srcIn)
            : null,
      ),
    );
  }
}
