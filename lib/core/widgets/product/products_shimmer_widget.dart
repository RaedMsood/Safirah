import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import '../../constants/app_icons.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme_colors.dart';
import '../rating_bar_widget.dart';
import '../shimmer_widget.dart';

class ProductsShimmerWidget extends StatelessWidget {
  const ProductsShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final placeholderBase = isDark ? colors.surfaceElevated : null;

    return MasonryGridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      mainAxisSpacing: 6.h,
      crossAxisSpacing: 6.w,
      gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 1.r,
                    ),
                  ],
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(8.r),
                  topLeft: Radius.circular(8.r),
                ),
                child: ShimmerPlaceholderWidget(
                  height: 200.h,
                  borderRadius: 0,
                  baseColor: placeholderBase,
                ),
              ),
              Padding(
                padding: EdgeInsets.all(4.sp),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    1.h.verticalSpace,
                    ShimmerPlaceholderWidget(
                      height: 12.h,
                      width: 130.w,
                      baseColor: placeholderBase,
                    ),
                    4.h.verticalSpace,
                    ShimmerWidget(
                      child: RatingBarWidget(
                        evaluation: 5,
                        itemSize: 11.6.sp,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: ShimmerPlaceholderWidget(
                            height: 10.6.h,
                            width: 80.w,
                            baseColor: placeholderBase,
                          ),
                        ),
                        ShimmerWidget(
                          child: SvgPicture.asset(
                            AppIcons.cartActive,
                            height: 22.6.h,
                            colorFilter: ColorFilter.mode(
                              isDark
                                  ? colors.surfaceElevated
                                  : AppColors.greySwatch.shade800,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
