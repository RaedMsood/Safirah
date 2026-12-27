import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../../core/constants/app_icons.dart';
import '../../../../../../core/theme/app_theme_colors.dart';
import '../../../../../../generated/l10n.dart';

class ShowImageSourceWidget extends StatefulWidget {
  final List<File> images;

  final Function(List<File>) onImagePicked;

  const ShowImageSourceWidget(
      {super.key, required this.images, required this.onImagePicked});

  @override
  State<ShowImageSourceWidget> createState() => _ShowImageSourceWidgetState();
}

class _ShowImageSourceWidgetState extends State<ShowImageSourceWidget> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      widget.images.add(File(pickedFile.path));
      widget.onImagePicked(widget.images);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    return AlertDialog(
      title: Text(
        S.of(context).chooseImageSource,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: colors.textTitle,
        ),
        textAlign: TextAlign.center,
      ),
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      content: Padding(
        padding: EdgeInsets.only(top: 8.h),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  decoration: BoxDecoration(
                    color: colors.nestedSurface,
                    borderRadius: BorderRadius.circular(8.r),
                    border:
                        isDark ? Border.all(color: colors.borderSubtle) : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        AppIcons.takePhoto,
                        colorFilter: isDark
                            ? ColorFilter.mode(
                                colors.iconAccent,
                                BlendMode.srcIn,
                              )
                            : null,
                      ),
                      8.h.verticalSpace,
                      Text(
                        S.of(context).takePhoto,
                        style: TextStyle(
                          fontSize: 10.8.sp,
                          color: colors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            10.w.horizontalSpace,
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 6.h),
                  decoration: BoxDecoration(
                    color: colors.nestedSurface,
                    borderRadius: BorderRadius.circular(8.r),
                    border:
                        isDark ? Border.all(color: colors.borderSubtle) : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        AppIcons.gallery,
                        colorFilter: isDark
                            ? ColorFilter.mode(
                                colors.iconAccent,
                                BlendMode.srcIn,
                              )
                            : null,
                      ),
                      8.h.verticalSpace,
                      Text(
                        S.of(context).gallery,
                        style: TextStyle(
                          fontSize: 10.8.sp,
                          color: colors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
