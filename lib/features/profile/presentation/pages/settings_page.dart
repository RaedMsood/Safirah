import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/helpers/navigateTo.dart';
import '../../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../../../../core/widgets/show_modal_bottom_sheet_widget.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../services/auth/auth.dart';
import '../../../sync_status/presentation/pages/sync_status_page.dart';
import '../riverpod/setting_riverpod.dart';
import '../widgets/change_phone_number_widget.dart';
import '../widgets/list_tile_profile_widget.dart';
import '../widgets/change_currency_bottom_sheet.dart';
import '../widgets/theme_mode_bottom_sheet.dart';
import 'logout_or_delete_account_bottom_sheet.dart';

class SettingsPage extends ConsumerStatefulWidget {
  final VoidCallback? onSuccess;

  const SettingsPage({super.key, this.onSuccess});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: SecondaryAppBarWidget(
        title: S.of(context).settings,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12.sp),
        child: Column(
          spacing: 12.h,
          children: [
            ListTileProfileWidget(
              title: 'المظهر',
              leadingIcon: themeMode == ThemeMode.dark
                  ? Icons.dark_mode_rounded
                  : themeMode == ThemeMode.light
                      ? Icons.light_mode_rounded
                      : Icons.brightness_auto_rounded,
              trailingText: ThemeModeBottomSheet.labelFor(themeMode),
              onTap: () {
                scrollShowModalBottomSheetWidget(
                  title: 'مظهر التطبيق',
                  fontSize: 15.sp,
                  context: context,
                  page: const ThemeModeBottomSheet(),
                );
              },
            ),
            ListTileProfileWidget(
              title: S.of(context).currency,
              icon: AppIcons.currency,
              onTap: () {
                scrollShowModalBottomSheetWidget(
                  title: S.of(context).changeCurrency,
                  fontSize: 15.sp,
                  context: context,
                  page: const ChangeCurrencyBottomSheet(),
                );
              },
            ),
            ListTileProfileWidget(
              title: 'حالة المزامنة',
              icon: AppIcons.warning,
              onTap: () {
                navigateTo(context, const SyncStatusPage());
              },
            ),
            Visibility(
              visible: Auth().loggedIn,
              child: Column(
                spacing: 12.h,
                children: [
                  ListTileProfileWidget(
                    title: S.of(context).deleteAccount,
                    icon: AppIcons.trash,
                    onTap: () {
                      showModalBottomSheetWidget(
                        context: context,
                        page: LogoutOrDeleteAccountBottomSheet(
                          deleteAccount: true,
                          onSuccess: () {
                            _refresh();
                            widget.onSuccess?.call();
                          },
                        ),
                      );
                    },
                  ),
                  ListTileProfileWidget(
                    title: S.of(context).changePhoneNumber,
                    icon: AppIcons.phone,
                    onTap: () {
                      scrollShowModalBottomSheetWidget(
                        title: S.of(context).changePhoneNumber,
                        fontSize: 15.sp,
                        context: context,
                        page: ChangePhoneNumberWidget(
                          phoneNumberOnSuccess: () {
                            widget.onSuccess?.call();
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
