import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/state/check_state_in_get_api_data_widget.dart';
import '../../../../../core/state/state.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_theme_colors.dart';
import '../../../../../core/widgets/auto_size_text_widget.dart';
import '../../data/model/league_model.dart';
import '../riverpod/riverpod.dart';
import 'league_card_widget.dart';

class LeaguesListWidget extends ConsumerStatefulWidget {
  const LeaguesListWidget({
    super.key,
    this.scope = LeagueListScope.all,
  });

  final String scope;

  @override
  ConsumerState<LeaguesListWidget> createState() => _LeaguesListWidgetState();
}

class _LeaguesListWidgetState extends ConsumerState<LeaguesListWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0) return;

    final reachedBottom = position.pixels >= position.maxScrollExtent - 120;
    if (!reachedBottom) return;

    final state = ref.read(leaguesListProvider(widget.scope));
    if (state.stateData == States.loadingMore ||
        state.stateData == States.loading) {
      return;
    }
    if (state.data.lastPage <= 0 ||
        state.data.currentPage >= state.data.lastPage) {
      return;
    }

    ref
        .read(leaguesListProvider(widget.scope).notifier)
        .getDataBookingType(moreData: true);
  }

  Future<void> _onRefresh() {
    return ref
        .read(leaguesListProvider(widget.scope).notifier)
        .getDataBookingType(moreData: false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final leagueState = ref.watch(leaguesListProvider(widget.scope));
    final items = leagueState.data.data;
    final isLoadingMore = leagueState.stateData == States.loadingMore;

    return CheckStateInGetApiDataWidget(
      state: leagueState,
      refresh: _onRefresh,
      widgetOfData: RefreshIndicator(
        color: AppColors.primaryColor,
        backgroundColor: context.isDarkMode ? colors.surface : null,
        onRefresh: _onRefresh,
        child: items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 80.h),
                children: [
                  Center(
                    child: AutoSizeTextWidget(
                      text: 'لا توجد دوريات متاحة حالياً',
                      fontSize: 13.sp,
                      colorText: colors.textSecondary,
                    ),
                  ),
                ],
              )
            : ListView.separated(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                itemBuilder: (_, i) {
                  if (i == items.length) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                    );
                  }
                  final item = items[i];
                  return LeagueCardWidget(
                    key: ValueKey(item.syncId),
                    leagueModel: item,
                    imageUrl: item.logoPath ?? '',
                  );
                },
                separatorBuilder: (_, __) => SizedBox(height: 10.h),
                itemCount: items.length + (isLoadingMore ? 1 : 0),
              ),
      ),
    );
  }
}
