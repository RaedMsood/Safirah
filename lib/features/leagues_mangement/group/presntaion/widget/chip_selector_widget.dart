import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_theme_colors.dart';

class ChipSelectorWidget extends StatelessWidget {
  const ChipSelectorWidget(
      {super.key,
      required this.selectedIndex,
      required this.items,
      required this.onSelected});
  final List<String> items;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12.r),
      ),
      height: 56.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final isSelected = selectedIndex == i;
          return ChoiceChip(
            label: Text(items[i]),
            selected: isSelected,
            onSelected: (_) => onSelected(i),
            selectedColor: colors.activeTabBg,
            labelStyle: TextStyle(
              color: isSelected ? colors.activeTabFg : colors.textTitle,
            ),
            showCheckmark: true,
            checkmarkColor: colors.activeTabFg,
            backgroundColor: colors.nestedSurface,
            side: BorderSide(
              color: isSelected
                  ? colors.activeTabBg
                  : (context.isDarkMode
                      ? colors.borderSubtle
                      : Colors.transparent),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          );
        },
      ),
    );
  }
}
