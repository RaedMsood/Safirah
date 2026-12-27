import 'package:flutter/material.dart';
import '../theme/app_theme_colors.dart';

class DropdownHelper {
  static final DropdownHelper _instance = DropdownHelper._internal();

  factory DropdownHelper() {
    return _instance;
  }

  DropdownHelper._internal();

  OverlayEntry? overlayEntry;

  void toggleDropdown({
    required BuildContext context,
    required Widget items,
    GestureTapDownCallback? onTapDown,
    double? top = 0,
  }) {
    if (overlayEntry == null) {
      overlayEntry = _createOverlayEntry(
        context: context,
        items: items,
        onTapDown: onTapDown,
        top: top,
      );
      Overlay.of(context).insert(overlayEntry!);
    } else {
      overlayEntry!.remove();
      overlayEntry = null;
    }
  }

  OverlayEntry _createOverlayEntry({
    required BuildContext context,
    required Widget items,
    GestureTapDownCallback? onTapDown,
    double? top = 0,
  }) {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(builder: (overlayContext) {
      final colors = overlayContext.appColors;
      final isDark = overlayContext.isDarkMode;

      return Stack(
        children: [
          GestureDetector(
            onTapDown: onTapDown ??
                (_) {
                  toggleDropdown(context: context, items: items);
                },
            behavior: HitTestBehavior.translucent,
            child: IgnorePointer(
              ignoring: overlayEntry == null,
              child: Container(
                color: Colors.transparent,
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: offset.dy + renderBox.size.height - top!,
            width: MediaQuery.of(context).size.width,
            child: Material(
              elevation: isDark ? 0.0 : 2.0,
              color: colors.surface,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.55,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: isDark
                      ? Border(
                          bottom: BorderSide(
                            color: colors.borderSubtle,
                            width: 1,
                          ),
                        )
                      : null,
                ),
                child: items,
              ),
            ),
          ),
        ],
      );
    });
  }
}
