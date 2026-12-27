import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/network/errors/repo_guard.dart';
import '../data_source/sports_profile_remote_data_source.dart';
import '../model/sports_profile_models.dart';

class SportsProfileRepository {
  final SportsProfileRemoteDataSource remote;

  const SportsProfileRepository({required this.remote});

  Future<Either<DioException, SportsProfileModel>> getMySportsProfile() =>
      RepoGuard.run(action: () => remote.getMySportsProfile());

  Future<Either<DioException, SportsProfileModel>> updateMySportsProfile(
    UpdateSportsProfileRequest request,
  ) =>
      RepoGuard.run(action: () => remote.updateMySportsProfile(request));

  Future<Either<DioException, SportsProfileModel>> getPublicPlayerProfile(
    int userId,
  ) =>
      RepoGuard.run(action: () => remote.getPublicPlayerProfile(userId));
}
