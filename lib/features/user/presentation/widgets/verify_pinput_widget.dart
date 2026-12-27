import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theme/app_theme_colors.dart';

class VerifyPinputWidget extends StatefulWidget {
  final TextEditingController verifyController;

  const VerifyPinputWidget({
    super.key,
    required this.verifyController,
  });

  @override
  State<VerifyPinputWidget> createState() => _VerifyPinputWidgetState();
}

class _VerifyPinputWidgetState extends State<VerifyPinputWidget>
    with WidgetsBindingObserver {
  late final FocusNode _focus;
  bool _wasFocused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus = FocusNode();
    _focus.addListener(() => _wasFocused = _focus.hasFocus);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _wasFocused && mounted) {
      Future.microtask(() {
        if (!mounted) return;
        FocusScope.of(context).requestFocus(_focus);
        SystemChannels.textInput.invokeMethod('TextInput.show');
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final fillColor = context.adaptiveColor(
      const Color(0xfff4f6f9),
      colors.nestedSurface,
    );
    final pinTextStyle = TextStyle(
      fontSize: 16.sp,
      color: colors.textTitle,
      fontWeight: FontWeight.w600,
    );

    return Pinput(
      controller: widget.verifyController,
      focusNode: _focus,
      autofocus: true,
      length: 6,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      autofillHints: const [AutofillHints.oneTimeCode],
      defaultPinTheme: PinTheme(
        width: 62.w,
        height: 44.h,
        textStyle: pinTextStyle,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(4.sp),
          border: Border.all(
            color: context.adaptiveColor(Colors.black12, colors.border),
          ),
        ),
      ),
      focusedPinTheme: PinTheme(
        width: 62.w,
        height: 44.h,
        textStyle: pinTextStyle,
        decoration: BoxDecoration(
          color: fillColor,
          border: Border.all(
            color: context.isDarkMode ? colors.primary : Colors.black12,
          ),
          borderRadius: BorderRadius.circular(4.sp),
        ),
      ),
    );
  }
}
