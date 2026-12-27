import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/helpers/flash_bar_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../../core/widgets/auto_size_text_widget.dart';
import '../../../../core/widgets/secondary_app_bar_widget.dart';
import '../../../../core/widgets/text_form_field.dart';
import '../../data/model/user_team_models.dart';
import '../riverpod/user_teams_riverpod.dart';
import '../widgets/search_user_candidate_card_widget.dart';

class InvitePlayerToUserTeamPage extends ConsumerStatefulWidget {
  const InvitePlayerToUserTeamPage({super.key, required this.teamId});

  final int teamId;

  @override
  ConsumerState<InvitePlayerToUserTeamPage> createState() =>
      _InvitePlayerToUserTeamPageState();
}

class _InvitePlayerToUserTeamPageState
    extends ConsumerState<InvitePlayerToUserTeamPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _loading = false;
  String? _error;
  List<SearchUserCandidateModel> _results = const [];
  final Set<int> _sendingUserIds = <int>{};

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() {
        _results = const [];
        _error = null;
        _loading = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _search(value.trim());
    });
  }

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await ref.read(userTeamsRepositoryProvider).searchUsersForTeam(
          teamId: widget.teamId,
          search: query,
        );
    if (!mounted) return;
    res.fold(
      (e) => setState(() {
        _loading = false;
        _error = ReadyTeamsApiErrors.extractMessage(e);
      }),
      (list) => setState(() {
        _loading = false;
        _results = list;
      }),
    );
  }

  Future<void> _invite(SearchUserCandidateModel candidate) async {
    if (_sendingUserIds.contains(candidate.userId)) return;
    setState(() => _sendingUserIds.add(candidate.userId));
    final res = await ref
        .read(userTeamDetailsProvider(widget.teamId).notifier)
        .inviteUser(candidate.userId);
    if (!mounted) return;
    setState(() => _sendingUserIds.remove(candidate.userId));

    res.fold(
      (e) => showFlashBarError(
        context: context,
        title: 'تعذر إرسال الدعوة',
        text: ReadyTeamsApiErrors.extractMessage(e),
      ),
      (_) {
        showFlashBarSuccess(
          context: context,
          message: 'تم إرسال دعوة إلى ${candidate.name}',
        );
        setState(() {
          _results = _results
              .map(
                (u) => u.userId == candidate.userId
                    ? SearchUserCandidateModel(
                        userId: u.userId,
                        name: u.name,
                        phone: u.phone,
                        avatarUrl: u.avatarUrl,
                        alreadyMember: u.alreadyMember,
                        hasPendingInvite: true,
                      )
                    : u,
              )
              .toList();
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const SecondaryAppBarWidget(title: 'دعوة لاعبين للفريق'),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            children: [
              TextFormFieldWidget(
                controller: _searchController,
                hintText: 'ابحث بالاسم أو رقم الجوال...',
                hintTextColor: colors.inputHint,
                onChanged: _onQueryChanged,
              ),
              12.h.verticalSpace,
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                        ? Center(
                            child: AutoSizeTextWidget(
                              text: _error!,
                              fontSize: 11.5.sp,
                              colorText: AppColors.dangerColor,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : _results.isEmpty
                            ? Center(
                                child: AutoSizeTextWidget(
                                  text: _searchController.text.trim().length < 2
                                      ? 'اكتب حرفين على الأقل للبحث عن اللاعبين'
                                      : 'لا توجد نتائج مطابقة',
                                  fontSize: 11.5.sp,
                                  colorText: colors.textMuted,
                                ),
                              )
                            : ListView.separated(
                                itemCount: _results.length,
                                separatorBuilder: (_, __) => 8.h.verticalSpace,
                                itemBuilder: (_, i) {
                                  final candidate = _results[i];
                                  return SearchUserCandidateCardWidget(
                                    candidate: candidate,
                                    isSending: _sendingUserIds
                                        .contains(candidate.userId),
                                    onInvite: () => _invite(candidate),
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
