import '../../../../../../core/network/remote_request.dart';
import '../../../../../../core/network/urls.dart';
import '../../../../leagues/data/model/league_edit_models.dart';
import '../../model/team_model.dart';

class TeamAndPlayerRemoteDataSource {
  const TeamAndPlayerRemoteDataSource();

  Future<List<LeaguePlayerModel>> getLeaguePlayers({
    required String leagueSyncId,
  }) async {
    final response = await RemoteRequest.getData(
      url:
          '${AppURL.baseURL}/league-application/leagues/$leagueSyncId/league-players',
    );
    return LeaguePlayerModel.fromJsonLeaguePlayerList(
        response.data['data']['data']);
  }

  Future<List<TeamModel>> getTeams({
    required String leagueSyncId,
  }) async {
    final response = await RemoteRequest.getData(
      url: '${AppURL.baseURL}/league-application/teams',
      query: {
        'league_sync_id': leagueSyncId,
      },
    );
    return TeamModel.fromJsonList(response.data['data']);
  }

  Future<List<InvitationsPlayersModel>> getLeagueInvitationsPlayers({
    required String leagueSyncId,
  }) async {
    final response = await RemoteRequest.getData(
      url:
          '${AppURL.baseURL}/league-application/leagues/$leagueSyncId/invitations',
    );
    return InvitationsPlayersModel.fromJsonInvitationsPlayersList(
        response.data['data']['data']);
  }

  Future<LeaguePlayerStatsModel> getLeaguePlayersStatistics({
    required String leagueSyncId,
  }) async {
    final response = await RemoteRequest.getData(
      url: '${AppURL.baseURL}/league-application/league-statistics',
      query: {
        'league_sync_id': leagueSyncId,
      },
    );
    return LeaguePlayerStatsModel.fromJson(response.data['data']);
  }

  Future<RemoveLeaguePlayerResultModel> removeLeaguePlayer({
    required String leagueSyncId,
    required String leaguePlayerSyncId,
  }) async {
    final res = await RemoteRequest.deleteData(
      path:
          '/league-application/leagues/$leagueSyncId/league-players/$leaguePlayerSyncId',
    );
    final raw = res.data;
    final data = (raw is Map && raw['data'] is Map)
        ? Map<String, dynamic>.from(raw['data'] as Map)
        : (raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{});
    return RemoveLeaguePlayerResultModel.fromJson(
      data,
      fallbackSyncId: leaguePlayerSyncId,
    );
  }
}
