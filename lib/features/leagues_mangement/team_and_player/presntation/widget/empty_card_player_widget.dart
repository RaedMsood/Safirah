import 'package:flutter/material.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';

class EmptyCardPlayerWidget extends StatelessWidget {
  const EmptyCardPlayerWidget({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? colors.nestedSurface : const Color(0xFFF6F7FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? colors.borderSubtle : const Color(0xFFE6E6E6),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: colors.iconMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
