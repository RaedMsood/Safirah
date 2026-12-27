import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/state/data_state.dart';
import '../../../../core/state/state.dart';
import '../../../../injection.dart' as di;
import '../../../../services/auth/auth.dart';
import '../../data/data_source/sports_profile_remote_data_source.dart';
import '../../data/model/sports_profile_models.dart';
import '../../data/repository/sports_profile_repository.dart';

final sportsProfileRepositoryProvider =
    Provider<SportsProfileRepository>((ref) {
  if (di.sl.isRegistered<SportsProfileRepository>()) {
    return di.sl<SportsProfileRepository>();
  }
  return const SportsProfileRepository(
    remote: SportsProfileRemoteDataSource(),
  );
});

final mySportsProfileProvider = StateNotifierProvider<MySportsProfileNotifier,
    DataState<SportsProfileModel?>>((ref) {
  return MySportsProfileNotifier(ref.read(sportsProfileRepositoryProvider));
});

class MySportsProfileNotifier
    extends StateNotifier<DataState<SportsProfileModel?>> {
  final SportsProfileRepository _repo;

  MySportsProfileNotifier(this._repo)
      : super(DataState<SportsProfileModel?>.initial(null)) {
    if (Auth().loggedIn) {
      load();
    }
  }

  Future<void> load() async {
    if (!Auth().loggedIn) {
      state = DataState<SportsProfileModel?>.initial(null);
      return;
    }
    state = state.copyWith(state: States.loading);
    final res = await _repo.getMySportsProfile();
    if (!mounted) return;
    res.fold(
      (e) {
        // نحافظ على بطاقة افتراضية نظيفة من Auth حتى لو لم يُجهَّز الباك إند بعد
        final fallback = state.data ??
            SportsProfileModel(
              userId: Auth().user.user.id,
              name: Auth().name,
            );
        state = state.copyWith(
          state: States.error,
          exception: e,
          data: fallback,
        );
      },
      (profile) => state = state.copyWith(state: States.loaded, data: profile),
    );
  }

  Future<Either<DioException, SportsProfileModel>> updateProfile(
    UpdateSportsProfileRequest request,
  ) async {
    final res = await _repo.updateMySportsProfile(request);
    if (!mounted) return res;
    res.fold(
      (_) {},
      (updated) => state = state.copyWith(state: States.loaded, data: updated),
    );
    return res;
  }

  void clear() {
    state = DataState<SportsProfileModel?>.initial(null);
  }
}

final publicPlayerProfileProvider = StateNotifierProvider.autoDispose
    .family<PublicPlayerProfileNotifier, DataState<SportsProfileModel?>, int>(
  (ref, userId) => PublicPlayerProfileNotifier(
    ref.read(sportsProfileRepositoryProvider),
    userId,
  ),
);

class PublicPlayerProfileNotifier
    extends StateNotifier<DataState<SportsProfileModel?>> {
  final SportsProfileRepository _repo;
  final int userId;

  PublicPlayerProfileNotifier(this._repo, this.userId)
      : super(DataState<SportsProfileModel?>.initial(null)) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(state: States.loading);
    final res = await _repo.getPublicPlayerProfile(userId);
    if (!mounted) return;
    res.fold(
      (e) => state = state.copyWith(state: States.error, exception: e),
      (profile) => state = state.copyWith(state: States.loaded, data: profile),
    );
  }
}
