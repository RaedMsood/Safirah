import 'package:flutter/material.dart';
import '../../../../../core/theme/app_theme_colors.dart';

class MatchDetailsTabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final PreferredSizeWidget child;

  MatchDetailsTabHeaderDelegate({
    required this.child,
  });

  @override
  double get minExtent => child.preferredSize.height;

  @override
  double get maxExtent => child.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      width: double.infinity,
      color: context.isDarkMode ? context.appColors.background : Colors.white,
      child: child,
    );
  }

  @override
  bool shouldRebuild(MatchDetailsTabHeaderDelegate oldDelegate) {
    return child != oldDelegate.child;
  }
}
