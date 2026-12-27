import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import '../../../../core/network/remote_request.dart';
import '../model/sports_profile_models.dart';

class SportsProfileRemoteDataSource {
  const SportsProfileRemoteDataSource();

  Map<String, dynamic> _unwrapMap(Response res) {
    final raw = res.data;
    if (raw is Map && raw['data'] is Map) {
      return Map<String, dynamic>.from(raw['data'] as Map);
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return const {};
  }

  Future<SportsProfileModel> getMySportsProfile() async {
    final res = await RemoteRequest.getData(
      url: '/league-application/player-profile/me',
    );
    return SportsProfileModel.fromJson(_unwrapMap(res));
  }

  Future<SportsProfileModel> updateMySportsProfile(
    UpdateSportsProfileRequest request,
  ) async {
    final fields = request.toFieldsMap();
    final avatarPath = request.avatarLocalPath?.trim();
    final hasAvatar = avatarPath != null && avatarPath.isNotEmpty;

    dynamic body;
    if (hasAvatar) {
      final form = FormData();
      fields.forEach((k, v) {
        form.fields.add(MapEntry(k, v.toString()));
      });
      form.files.add(
        MapEntry(
          'avatar',
          await MultipartFile.fromFile(
            avatarPath,
            filename: p.basename(avatarPath),
          ),
        ),
      );
      body = form;
    } else {
      body = fields;
    }

    final res = await RemoteRequest.postData(
      path: '/league-application/player-profile/me',
      data: body,
    );
    return SportsProfileModel.fromJson(_unwrapMap(res));
  }

  Future<SportsProfileModel> getPublicPlayerProfile(int userId) async {
    final res = await RemoteRequest.getData(
      url: '/league-application/player-profile/$userId',
    );
    return SportsProfileModel.fromJson(_unwrapMap(res));
  }
}
