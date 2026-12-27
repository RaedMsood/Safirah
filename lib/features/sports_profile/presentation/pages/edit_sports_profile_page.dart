import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/helpers/flash_bar_helper.dart';
import '../../../../core/helpers/localized_number_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/buttons/default_button.dart';
import '../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../../../core/widgets/text_form_field.dart';
import '../../data/model/sports_profile_models.dart';
import '../riverpod/sports_profile_riverpod.dart';
import '../widgets/player_avatar_widget.dart';
import '../widgets/position_picker_dropdown_widget.dart';

class EditSportsProfilePage extends ConsumerStatefulWidget {
  const EditSportsProfilePage({
    super.key,
    required this.initialProfile,
  });

  final SportsProfileModel initialProfile;

  @override
  ConsumerState<EditSportsProfilePage> createState() =>
      _EditSportsProfilePageState();
}

class _EditSportsProfilePageState extends ConsumerState<EditSportsProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _jerseyController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _bioController;

  String? _primaryPosition;
  String? _secondaryPosition;
  String? _preferredFoot;
  String? _avatarLocalPath;
  bool _removeAvatar = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    _primaryPosition = p.primaryPosition;
    _secondaryPosition = p.secondaryPosition;
    _preferredFoot = p.preferredFoot;
    _jerseyController = TextEditingController(
      text: p.jerseyNumber?.toString() ?? '',
    );
    _heightController = TextEditingController(
      text: p.heightCm?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: p.weightKg?.toString() ?? '',
    );
    _bioController = TextEditingController(text: p.bio ?? '');
  }

  @override
  void dispose() {
    _jerseyController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 900,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _avatarLocalPath = picked.path;
      _removeAvatar = false;
    });
  }

  int? _parseOptionalInt(TextEditingController c) {
    final text = c.text.trim();
    if (text.isEmpty) return null;
    return LocalizedNumberHelper.parseInt(text);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final request = UpdateSportsProfileRequest(
      avatarLocalPath: _avatarLocalPath,
      removeAvatar: _removeAvatar,
      primaryPosition: _primaryPosition,
      secondaryPosition: _secondaryPosition,
      preferredFoot: _preferredFoot,
      jerseyNumber: _parseOptionalInt(_jerseyController),
      heightCm: _parseOptionalInt(_heightController),
      weightKg: _parseOptionalInt(_weightController),
      bio: _bioController.text.trim(),
    );

    final validationErr = request.validate();
    if (validationErr != null) {
      showFlashBarError(
        context: context,
        title: 'بيانات غير صالحة',
        text: validationErr,
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final res = await ref
          .read(mySportsProfileProvider.notifier)
          .updateProfile(request);
      if (!mounted) return;
      res.fold(
        (err) => showFlashBarError(
          context: context,
          title: 'تعذر حفظ الملف الرياضي',
          text: SportsProfileApiErrors.extractMessage(err),
        ),
        (_) {
          showFlashBarSuccess(
            context: context,
            message: 'تم تحديث ملفك الرياضي بنجاح',
          );
          Navigator.pop(context, true);
        },
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasCurrentAvatar = !_removeAvatar &&
        (_avatarLocalPath != null ||
            (widget.initialProfile.avatarUrl ?? '').isNotEmpty);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const SecondaryAppBarWidget(title: 'تعديل الملف الرياضي'),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(14.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // قسم الصورة الشخصية
                      Center(
                        child: Column(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(22.r),
                              onTap: _pickAvatar,
                              child: PlayerAvatarWidget(
                                imageUrl: _removeAvatar
                                    ? null
                                    : widget.initialProfile.avatarUrl,
                                localFilePath: _avatarLocalPath,
                                size: 88,
                                jerseyNumber:
                                    _parseOptionalInt(_jerseyController),
                              ),
                            ),
                            8.h.verticalSpace,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextButton(
                                  onPressed: _pickAvatar,
                                  child: AutoSizeTextWidget(
                                    text: hasCurrentAvatar
                                        ? 'تغيير الصورة'
                                        : 'إضافة صورة شخصية',
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w600,
                                    colorText: AppColors.primaryColor,
                                  ),
                                ),
                                if (hasCurrentAvatar)
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _avatarLocalPath = null;
                                        _removeAvatar = true;
                                      });
                                    },
                                    child: AutoSizeTextWidget(
                                      text: 'حذف الصورة',
                                      fontSize: 11.sp,
                                      colorText: AppColors.dangerColor,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      12.h.verticalSpace,

                      // المراكز في الملعب
                      AutoSizeTextWidget(
                        text: 'المركز الأساسي في الملعب',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        colorText: colors.textTitle,
                      ),
                      6.h.verticalSpace,
                      PositionPickerDropdownWidget(
                        selectedCode: _primaryPosition,
                        hintText: 'اختر مركزك الأساسي',
                        onChanged: (code) {
                          setState(() {
                            _primaryPosition = code;
                            if (_secondaryPosition == code) {
                              _secondaryPosition = null;
                            }
                          });
                        },
                      ),
                      12.h.verticalSpace,

                      AutoSizeTextWidget(
                        text: 'المركز الثانوي (اختياري)',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        colorText: colors.textTitle,
                      ),
                      6.h.verticalSpace,
                      PositionPickerDropdownWidget(
                        selectedCode: _secondaryPosition,
                        excludedCode: _primaryPosition,
                        hintText: 'اختر مركزاً ثانوياً',
                        onChanged: (code) =>
                            setState(() => _secondaryPosition = code),
                      ),
                      14.h.verticalSpace,

                      // القدم المفضلة
                      AutoSizeTextWidget(
                        text: 'القدم المفضلة',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        colorText: colors.textTitle,
                      ),
                      8.h.verticalSpace,
                      PreferredFootSelectorWidget(
                        selectedFoot: _preferredFoot,
                        onChanged: (foot) =>
                            setState(() => _preferredFoot = foot),
                      ),
                      14.h.verticalSpace,

                      // رقم القميص + الطول + الوزن
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AutoSizeTextWidget(
                                  text: 'رقم القميص',
                                  fontSize: 11.sp,
                                  colorText: colors.textSecondary,
                                ),
                                6.h.verticalSpace,
                                TextFormFieldWidget(
                                  controller: _jerseyController,
                                  hintText: '1 - 99',
                                  type: TextInputType.number,
                                  hintTextColor: colors.inputHint,
                                  onChanged: (_) => setState(() {}),
                                ),
                              ],
                            ),
                          ),
                          8.w.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AutoSizeTextWidget(
                                  text: 'الطول (سم)',
                                  fontSize: 11.sp,
                                  colorText: colors.textSecondary,
                                ),
                                6.h.verticalSpace,
                                TextFormFieldWidget(
                                  controller: _heightController,
                                  hintText: '175',
                                  type: TextInputType.number,
                                  hintTextColor: colors.inputHint,
                                ),
                              ],
                            ),
                          ),
                          8.w.horizontalSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AutoSizeTextWidget(
                                  text: 'الوزن (كجم)',
                                  fontSize: 11.sp,
                                  colorText: colors.textSecondary,
                                ),
                                6.h.verticalSpace,
                                TextFormFieldWidget(
                                  controller: _weightController,
                                  hintText: '70',
                                  type: TextInputType.number,
                                  hintTextColor: colors.inputHint,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      14.h.verticalSpace,

                      // النبذة الرياضية
                      AutoSizeTextWidget(
                        text: 'نبذة رياضية قصيرة (اختياري)',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        colorText: colors.textTitle,
                      ),
                      6.h.verticalSpace,
                      TextFormFieldWidget(
                        controller: _bioController,
                        hintText: 'اكتب نبذة مختصرة عن أسلوب لعبك...',
                        hintTextColor: colors.inputHint,
                        maxLine: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(14.w, 8.h, 14.w, 12.h),
              child: DefaultButtonWidget(
                text: 'حفظ الملف الرياضي',
                isLoading: _submitting,
                background: AppColors.primaryColor,
                textColor: Colors.white,
                onPressed: _submitting ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
