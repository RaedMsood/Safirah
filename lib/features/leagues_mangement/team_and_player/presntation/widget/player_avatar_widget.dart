import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';

class PlayerAvatarWidget extends StatelessWidget {
  const PlayerAvatarWidget({
    super.key,
    this.avatarUrl,
    this.radius,
    this.iconSize,
  });

  final String? avatarUrl;
  final double? radius;
  final double? iconSize;

  Widget _buildFallback(BuildContext context, double effectiveRadius) {
    final isDark = context.isDarkMode;
    final accent =
        isDark ? context.appColors.primary : AppColors.secondaryColor;
    return CircleAvatar(
      radius: effectiveRadius,
      backgroundColor: accent.withValues(alpha: isDark ? .16 : .10),
      child: Icon(
        Icons.person_rounded,
        color: accent,
        size: iconSize ?? effectiveRadius,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = radius ?? 22.r;
    final url = (avatarUrl ?? '').trim();
    if (url.isEmpty) {
      return _buildFallback(context, effectiveRadius);
    }

    final dimension = effectiveRadius * 2;
    return ClipOval(
      child: Image.network(
        url,
        width: dimension,
        height: dimension,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            _buildFallback(context, effectiveRadius),
      ),
    );
  }
}

