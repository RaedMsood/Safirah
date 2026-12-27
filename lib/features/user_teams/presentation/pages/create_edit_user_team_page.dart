import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/helpers/flash_bar_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/buttons/default_button.dart';
import '../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../../../core/widgets/text_form_field.dart';
import '../../data/model/user_team_models.dart';
import '../riverpod/user_teams_riverpod.dart';
import '../widgets/user_team_avatar_widget.dart';

class CreateEditUserTeamPage extends ConsumerStatefulWidget {
  const CreateEditUserTeamPage({super.key, this.existingTeam});

  final UserTeamModel? existingTeam;

  @override
  ConsumerState<CreateEditUserTeamPage> createState() =>
      _CreateEditUserTeamPageState();
}

class _CreateEditUserTeamPageState
    extends ConsumerState<CreateEditUserTeamPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final ImagePicker _picker = ImagePicker();
  String? _logoLocalPath;
  bool _submitting = false;

  bool get _isEdit => widget.existingTeam != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingTeam?.name ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (picked == null || !mounted) return;
    setState(() => _logoLocalPath = picked.path);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      final name = _nameController.text.trim();
      final res = _isEdit
          ? await ref
              .read(userTeamDetailsProvider(widget.existingTeam!.id).notifier)
              .updateTeam(name: name, logoLocalPath: _logoLocalPath)
          : await ref
              .read(myUserTeamsProvider.notifier)
              .createTeam(name: name, logoLocalPath: _logoLocalPath);

      if (!mounted) return;
      res.fold(
        (err) => showFlashBarError(
          context: context,
          title: _isEdit ? 'تعذر تعديل الفريق' : 'تعذر إنشاء الفريق',
          text: ReadyTeamsApiErrors.extractMessage(err),
        ),
        (team) {
          showFlashBarSuccess(
            context: context,
            message: _isEdit
                ? 'تم تحديث بيانات الفريق بنجاح'
                : 'تم إنشاء الفريق بنجاح',
          );
          Navigator.pop(context, team);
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

    return Scaffold(
      backgroundColor: colors.background,
      appBar: SecondaryAppBarWidget(
        title: _isEdit ? 'تعديل الفريق' : 'إنشاء فريق خاص',
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(16.r),
                        onTap: _pickLogo,
                        child: UserTeamAvatarWidget(
                          imageUrl: widget.existingTeam?.logoUrl,
                          localFilePath: _logoLocalPath,
                          size: 84,
                          borderRadius: 16,
                        ),
                      ),
                      8.h.verticalSpace,
                      TextButton(
                        onPressed: _pickLogo,
                        child: AutoSizeTextWidget(
                          text: _logoLocalPath != null ||
                                  (widget.existingTeam?.logoUrl ?? '')
                                      .isNotEmpty
                              ? 'تغيير شعار الفريق'
                              : 'اختيار شعار الفريق (اختياري)',
                          fontSize: 11.5.sp,
                          colorText: AppColors.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                16.h.verticalSpace,
                AutoSizeTextWidget(
                  text: 'اسم الفريق',
                  fontSize: 12.sp,
                  colorText: colors.textTitle,
                ),
                8.h.verticalSpace,
                TextFormFieldWidget(
                  controller: _nameController,
                  hintText: 'مثال: فريق الصقور',
                  hintTextColor: colors.inputHint,
                  fieldValidator: (v) {
                    if (v == null || v.toString().trim().isEmpty) {
                      return 'يرجى إدخال اسم الفريق';
                    }
                    if (v.toString().trim().length < 2) {
                      return 'اسم الفريق قصير جداً';
                    }
                    return null;
                  },
                ),
                10.h.verticalSpace,
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: colors.borderSubtle),
                  ),
                  child: AutoSizeTextWidget(
                    text: _isEdit
                        ? 'تعديل بيانات الفريق لا يؤثر على الدوريات المعتمدة سابقاً.'
                        : 'سيتم تسجيلك تلقائياً ككابتن وعضو في الفريق، ويمكنك دعوة اللاعبين فور الإنشاء.',
                    fontSize: 10.5.sp,
                    colorText: colors.textMuted,
                    maxLines: 3,
                  ),
                ),
                const Spacer(),
                DefaultButtonWidget(
                  text: _isEdit ? 'حفظ التعديلات' : 'إنشاء الفريق',
                  isLoading: _submitting,
                  background: AppColors.primaryColor,
                  textColor: Colors.white,
                  onPressed: _submitting ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
