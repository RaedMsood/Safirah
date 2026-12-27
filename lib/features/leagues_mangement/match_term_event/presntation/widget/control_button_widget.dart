import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/flash_bar_helper.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:safirah/core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/buttons/default_button.dart';
import '../../../../../core/widgets/text_form_field.dart';
import '../../../../../main.dart';
import '../state_mangement/riverpod.dart';

class ControlButtonWidget extends ConsumerStatefulWidget {
  final String matchSyncId;
  final String leagueSyncId;
  final String  roundSyncId;

  const ControlButtonWidget({
    super.key,
    required this.matchSyncId,
    required this.leagueSyncId,
    required this.roundSyncId,
  });

  @override
  ConsumerState<ControlButtonWidget> createState() => _ControlButtonWidgetState();
}

class _ControlButtonWidgetState extends ConsumerState<ControlButtonWidget> {
  bool _isFinishing = false;

  @override
  Widget build(BuildContext context) {
    final counterState = ref.watch(matchTermCounterProvider(widget.matchSyncId));
    final currentTerm =
        ref.watch(getCurrentMatchTermProvider(widget.matchSyncId));
    final notifier =
        ref.read(matchTermCounterProvider(widget.matchSyncId).notifier);

    final termSyncId = currentTerm.data?.syncId ?? '';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: DefaultButtonWidget(
          text: _buttonText(counterState, currentTerm),
          onPressed: () async {
            if (_isFinishing) return;
            _isFinishing = true;

            try {
              await _handleMatchAction(
                context,
                counterState,
                currentTerm,
                notifier,
                termSyncId,
              );
            } finally {
              _isFinishing = false;
            }
          },
        ),
      ),
    );
  }

  String _buttonText(dynamic counter, dynamic currentTerm) {
    if (currentTerm.data == null) return 'انتهت المباراة';

    if (counter.data.isPaused) return 'استئناف المباراة';
    if (counter.data.isRunning) return 'توقيف المباراة';
    return currentTerm.data!.termName??'';
  }

  Future<void> _handleMatchAction(
    BuildContext context,
    dynamic counter,
    dynamic currentTerm,
    dynamic notifier,
    String termSyncId,
  ) async {
    if (currentTerm.data == null || currentTerm.data!.termName == 'انتهت المباراة') {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('انتهت المباراة')),
      );
      return;
    }

    final term = currentTerm.data!;
    final matchTermSyncId = term.syncId;

    if (!counter.data.isRunning && !counter.data.isPaused) {
      await _startTerm(notifier, term);
      return;
    }

    if (counter.data.isRunning && !counter.data.isPaused) {
      if (matchTermSyncId.isNotEmpty) {
        notifier.stop(matchTermSyncId);
      }
      if (!mounted) return;
      showFlashBarSuccess(
        message:
            'تم توقيف المباراة، الوقت الضائع محسوب بالكامل',
        context: context,
      );
      return;
    }

    if (counter.data.isPaused) {
      if (matchTermSyncId.isNotEmpty) {
        notifier.resume(matchTermSyncId);
      }
      if (!mounted) return;
      showFlashBarSuccess(
        message: 'تم استئناف المباراة، تم احتساب الوقت الضائع',
        context: context,
      );
    }
  }

  Future<void> _startTerm(dynamic notifier, dynamic currentTerm) async {
    await notifier.start(
      roundSyncId: widget.roundSyncId,
      leagueSyncId: widget.leagueSyncId,
      currentTerm: currentTerm,
      onAskExtraTime: (title, wastedMinutes) async {
        final controller = TextEditingController();
        final completer = Completer<int?>();
        final context = appNavigatorKey.currentContext;
        if (context == null) return null;

        SchedulerBinding.instance.addPostFrameCallback((_) {
          showDialog<int?>(
            context: context,
            barrierDismissible: false,
            builder: (ctx) {
              final colors = ctx.appColors;
              final isDark = ctx.isDarkMode;
              return AlertDialog(
                backgroundColor: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: Text(
                  'إضافة وقت إضافي',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: colors.textTitle,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    TextFormFieldWidget(
                      controller: controller,
                      type: TextInputType.number,
                      fillColor: isDark
                          ? colors.inputFillNested
                          : AppColors.scaffoldColor,
                    ),
                  ],
                ),
                actions: [
                  Row(
                    spacing: 4.w,
                    children: [
                      DefaultButtonWidget(
                        width: 110.w,
                        height: 40.h,
                        text: 'إنهاء الشوط',
                        background: isDark ? colors.cardActionBg : null,
                        textColor: isDark ? colors.cardActionFg : null,
                        border: isDark
                            ? Border.all(color: colors.cardActionBorder)
                            : null,
                        onPressed: () => Navigator.pop(ctx, null),
                      ),
                      DefaultButtonWidget(
                        width: 110.w,
                        height: 40.h,
                        text: 'إضافة',
                        background: AppColors.primaryColor,
                        onPressed: () => Navigator.pop(
                            ctx, int.tryParse(controller.text) ?? 0),
                      ),
                    ],
                  ),
                ],
              );
            },
          ).then((value) => completer.complete(value));
        });
        return completer.future;
      },
    );
  }
}


class SponsorForm extends StatefulWidget {
  const SponsorForm({super.key});

  @override
  State<SponsorForm> createState() => _SponsorFormState();
}
class _SponsorFormState extends State<SponsorForm> {
  final TextEditingController _sponsorNameController = TextEditingController();
  final TextEditingController _sponsorLinkController = TextEditingController();
  final TextEditingController _sponsorDescriptionController = TextEditingController();
  final String _selectedPackage = 'فضي';

  @override
  void initState() {
    super.initState();
    _sponsorNameController.text = 'المبيدات الحشرية';
    _sponsorLinkController.text = 'https://youtu.be/85r4BmSp4Qg';
    _sponsorDescriptionController.text = 'أضافة وصف';
  }

  @override
  void dispose() {
    _sponsorNameController.dispose();
    _sponsorLinkController.dispose();
    _sponsorDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final fieldBg = isDark ? colors.nestedSurface : const Color(0xFFF6F7F7);
    final labelColor = isDark ? colors.textPrimary : const Color(0xFF383B42);
    final inputTextColor = isDark ? colors.textPrimary : const Color(0xFF8E95A2);

    return Scaffold(
      backgroundColor: isDark ? colors.background : const Color(0xFF1D1750),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            margin: const EdgeInsets.symmetric(horizontal: 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Section
                Container(
                  padding: const EdgeInsets.only(top: 31),
                  child: Column(
                    children: [
                      // Title
                      const Text(
                        'تحديد الرعاة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 11),
                      // League Info Section
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 45),
                        child: Column(
                          children: [
                            Container(
                              width: 390,
                              constraints: const BoxConstraints(maxWidth: double.infinity),
                              child: const Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'دوري طوفان الاقصى',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w500,
                                      height: 0.8,
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'رعاية احترافي لدوري كرة القدم الخاص بك! 🏆⚽',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w400,
                                      height: 1.6,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 44),
                // Form Section
                Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(0),
                      topRight: Radius.circular(0),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(21, 15, 21, 84),
                  child: Column(
                    children: [
                      // Sponsor Name Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'أسم الراعي',
                            style: TextStyle(
                              color: labelColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: fieldBg,
                            ),
                            child: TextField(
                              controller: _sponsorNameController,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 12,
                                color: inputTextColor,
                                fontWeight: FontWeight.w400,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Sponsor Link Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'إضافة رابط الراعي',
                            style: TextStyle(
                              color: labelColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: fieldBg,
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Image.network(
                                    'https://api.builder.io/api/v1/image/assets/2ec56fb55adc4d6fa0aff31e75533dda/8df9ab8e85906aacd4ac7877db99ef4bc033172e?placeholderIfAbsent=true',
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) =>
                                        const SizedBox.shrink(),
                                  ),
                                ),
                                const SizedBox(width: 73),
                                Transform.rotate(
                                  angle: -1.5707963267948966,
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: colors.iconMuted,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 40),
                                Expanded(
                                  child: TextField(
                                    controller: _sponsorLinkController,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: inputTextColor,
                                      fontWeight: FontWeight.w400,
                                      height: 2,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Sponsorship Package Dropdown
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'باقة الرعي',
                            style: TextStyle(
                              color: labelColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: fieldBg,
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: 9,
                                  top: 13,
                                  child: SizedBox(
                                    width: 219,
                                    height: 21,
                                    child: Text(
                                      _selectedPackage,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: inputTextColor,
                                        fontWeight: FontWeight.w400,
                                        fontFamily: 'IBM Plex Sans Arabic',
                                      ),
                                      textAlign: TextAlign.right,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  child: Transform.rotate(
                                    angle: -1.5707963267948966,
                                    child: Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: colors.iconMuted,
                                      ),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    // Handle dropdown tap
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    height: 48,
                                    color: Colors.transparent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Sponsor Description Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'أضافة وصف للراعي',
                            style: TextStyle(
                              color: labelColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'IBM Plex Sans Arabic',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: fieldBg,
                            ),
                            padding: const EdgeInsets.fromLTRB(12, 13, 9, 49),
                            child: TextField(
                              controller: _sponsorDescriptionController,
                              textAlign: TextAlign.right,
                              maxLines: 3,
                              style: TextStyle(
                                fontSize: 12,
                                color: inputTextColor,
                                fontWeight: FontWeight.w400,
                                fontFamily: 'IBM Plex Sans Arabic',
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Upload Sponsor Image
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'رفع صورة للراعي',
                              style: TextStyle(
                                color: labelColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'IBM Plex Sans Arabic',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: fieldBg,
                              ),
                              height: 86,
                              padding: const EdgeInsets.fromLTRB(12, 31, 12, 31),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Icon(
                                    Icons.photo_library_outlined,
                                    size: 24,
                                    color: isDark
                                        ? colors.iconAccent
                                        : const Color(0xFF8E95A2),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Upload Sponsor Logo
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'رفع شعار الراعي',
                              style: TextStyle(
                                color: labelColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'IBM Plex Sans Arabic',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: fieldBg,
                              ),
                              height: 86,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: isDark
                                    ? colors.cardActionBg
                                    : const Color(0xFFEDF0FF),
                                border: isDark
                                    ? Border.all(color: colors.cardActionBorder)
                                    : null,
                              ),
                              child: TextButton(
                                onPressed: () {
                                  // Handle back action
                                },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  'عودة',
                                  style: TextStyle(
                                    color: isDark
                                        ? colors.secondaryButtonFg
                                        : const Color(0xFF4B38F3),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'IBM Plex Sans Arabic',
                                    height: 24/14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 19),
                          Expanded(
                            child: Container(
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: colors.primaryButtonBg,
                              ),
                              child: TextButton(
                                onPressed: () {
                                  // Handle save action
                                },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  'حفظ',
                                  style: TextStyle(
                                    color: colors.primaryButtonFg,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: 'IBM Plex Sans Arabic',
                                    height: 24/14,
                                  ),
                                ),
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
          ),
        ),
      ),
    );
  }
}
