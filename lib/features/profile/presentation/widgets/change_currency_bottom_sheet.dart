import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/state/app_restart_controller.dart';
import '../../../../../core/state/check_state_in_get_api_data_widget.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../../core/widgets/radio_widget.dart';
import '../riverpod/currency_riverpod.dart';

class ChangeCurrencyBottomSheet extends ConsumerWidget {
  const ChangeCurrencyBottomSheet({super.key});

  @override
  Widget build(BuildContext context, ref) {
    var state = ref.watch(getAllCurrencies);
    var currencyState = ref.watch(currencyProvider);
    var currencyStateNotifier = ref.watch(currencyProvider.notifier);
    final colors = context.appColors;
    final textColor =
        context.adaptiveColor(const Color(0xFF4F4A59), colors.textTitle);
    return Padding(
      padding: EdgeInsets.all(12.sp),
      child: CheckStateInGetApiDataWidget(
        state: state,
        widgetOfLoading: CircularProgressIndicator(
          color: colors.primary,
          strokeWidth: 2.8.w,
        ),
        refresh: () {
          ref.invalidate(getAllCurrencies);
        },
        widgetOfData: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8.h,
          children: state.data.map((items) {
            final isSelected = currencyState == items.code;
            return InkWell(
              onTap: () async {
                await currencyStateNotifier.changeCurrency(items.code);
                AppRestartController.restartApp(context);
              },
              child: Container(
                height: 46.h,
                decoration: BoxDecoration(
                  color: colors.nestedSurface,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: isSelected && context.isDarkMode
                        ? colors.primary
                        : (context.isDarkMode
                            ? colors.border.withValues(alpha: 0.45)
                            : Colors.transparent),
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          AutoSizeTextWidget(
                            text: items.code,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            colorText: textColor,
                          ),
                          10.w.horizontalSpace,
                          Flexible(
                            child: AutoSizeTextWidget(
                              text: items.symbol,
                              fontSize: 12.sp,
                              colorText: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    RadioWidget(selected: isSelected),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
