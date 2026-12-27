import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import '../../../../core/network/remote_request.dart';
import '../model/user_team_models.dart';

class UserTeamsRemoteDataSource {
  const UserTeamsRemoteDataSource();

  dynamic _unwrapData(Response res) {
    final raw = res.data;
    if (raw is Map && raw.containsKey('data')) {
      return raw['data'];
    }
    return raw;
  }

  List<Map<String, dynamic>> _unwrapList(Response res) {
    final unwrapped = _unwrapData(res);
    if (unwrapped is List) {
      return unwrapped
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (unwrapped is Map && unwrapped['data'] is List) {
      return (unwrapped['data'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  Map<String, dynamic> _unwrapMap(Response res) {
    final unwrapped = _unwrapData(res);
    if (unwrapped is Map) {
      return Map<String, dynamic>.from(unwrapped);
    }
    return const {};
  }

  // ===========================================================================
  // 1. User Teams (Private Clubs)
  // ===========================================================================

  Future<UserTeamModel> createUserTeam({
    required String name,
    String? logoLocalPath,
  }) async {
    final formData = FormData.fromMap({
      'name': name.trim(),
      if (logoLocalPath != null && logoLocalPath.trim().isNotEmpty)
        'logo': await MultipartFile.fromFile(
          logoLocalPath.trim(),
          filename: p.basename(logoLocalPath.trim()),
        ),
    });

    final res = await RemoteRequest.postData(
      path: '/league-application/user-teams',
      data: formData,
    );
    return UserTeamModel.fromJson(_unwrapMap(res));
  }

  Future<List<UserTeamModel>> getMyTeams({String role = 'all'}) async {
    final res = await RemoteRequest.getData(
      url: '/league-application/user-teams/my-teams',
      query: {if (role != 'all') 'role': role},
    );
    return _unwrapList(res).map(UserTeamModel.fromJson).toList();
  }

  Future<UserTeamModel> getUserTeamDetails(int teamId) async {
    final res = await RemoteRequest.getData(
      url: '/league-application/user-teams/$teamId',
    );
    return UserTeamModel.fromJson(_unwrapMap(res));
  }

  Future<UserTeamModel> updateUserTeam({
    required int teamId,
    String? name,
    String? logoLocalPath,
  }) async {
    final formData = FormData.fromMap({
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (logoLocalPath != null && logoLocalPath.trim().isNotEmpty)
        'logo': await MultipartFile.fromFile(
          logoLocalPath.trim(),
          filename: p.basename(logoLocalPath.trim()),
        ),
    });

    final res = await RemoteRequest.postData(
      path: '/league-application/user-teams/$teamId',
      data: formData,
    );
    return UserTeamModel.fromJson(_unwrapMap(res));
  }

  Future<void> deleteUserTeam(int teamId) async {
    await RemoteRequest.deleteData(
      path: '/league-application/user-teams/$teamId',
    );
  }

  Future<List<SearchUserCandidateModel>> searchUsersForTeam({
    required int teamId,
    required String search,
  }) async {
    final res = await RemoteRequest.getData(
      url: '/league-application/user-teams/search-users',
      query: {
        'team_id': teamId,
        'search': search.trim(),
      },
    );
    return _unwrapList(res).map(SearchUserCandidateModel.fromJson).toList();
  }

  Future<void> sendPlayerInvitation({
    required int teamId,
    required int userId,
  }) async {
    await RemoteRequest.postData(
      path: '/league-application/user-teams/$teamId/invitations',
      data: {'user_id': userId},
    );
  }

  Future<void> cancelPlayerInvitation({
    required int teamId,
    required int invitationId,
  }) async {
    await RemoteRequest.deleteData(
      path: '/league-application/user-teams/$teamId/invitations/$invitationId',
    );
  }

  Future<List<UserTeamInvitationModel>> getIncomingPlayerInvitations() async {
    final res = await RemoteRequest.getData(
      url: '/league-application/user-teams/invitations/incoming',
    );
    return _unwrapList(res).map(UserTeamInvitationModel.fromJson).toList();
  }

  Future<void> respondToPlayerInvitation({
    required int invitationId,
    required String action, // accept | reject
  }) async {
    await RemoteRequest.postData(
      path: '/league-application/user-teams/invitations/$invitationId/respond',
      data: {'action': action},
    );
  }

  Future<void> removeMember({
    required int teamId,
    required int userId,
  }) async {
    await RemoteRequest.deleteData(
      path: '/league-application/user-teams/$teamId/members/$userId',
    );
  }

  Future<void> leaveTeam(int teamId) async {
    await RemoteRequest.postData(
      path: '/league-application/user-teams/$teamId/leave',
    );
  }

  // ===========================================================================
  // 2. Ready-Teams League Invitations, Requests, Roster & Approval
  // ===========================================================================

  Future<List<LeagueReadyTeamSearchItem>> searchReadyTeamsForLeague({
    required String leagueSyncId,
    String search = '',
  }) async {
    final res = await RemoteRequest.getData(
      url: '/league-application/leagues/$leagueSyncId/ready-teams/search',
      query: {if (search.trim().isNotEmpty) 'search': search.trim()},
    );
    return _unwrapList(res).map(LeagueReadyTeamSearchItem.fromJson).toList();
  }

  Future<LeagueTeamInvitationsOverviewModel> getLeagueTeamInvitationsOverview({
    required String leagueSyncId,
  }) async {
    final res = await RemoteRequest.getData(
      url: '/league-application/leagues/$leagueSyncId/team-invitations',
    );
    return LeagueTeamInvitationsOverviewModel.fromJson(_unwrapMap(res));
  }

  Future<void> sendLeagueTeamInvitation({
    required String leagueSyncId,
    required int userTeamId,
  }) async {
    await RemoteRequest.postData(
      path: '/league-application/leagues/$leagueSyncId/team-invitations',
      data: {'user_team_id': userTeamId},
    );
  }

  Future<void> cancelLeagueTeamInvitation({
    required String leagueSyncId,
    required int invitationId,
  }) async {
    await RemoteRequest.deleteData(
      path:
          '/league-application/leagues/$leagueSyncId/team-invitations/$invitationId',
    );
  }

  Future<CaptainLeagueInvitationsModel> getCaptainLeagueInvitations() async {
    final res = await RemoteRequest.getData(
      url: '/league-application/user-teams/league-invitations',
    );
    return CaptainLeagueInvitationsModel.fromJson(_unwrapMap(res));
  }

  Future<EligibleRosterResponseModel> getEligibleRosterMembers({
    required String leagueSyncId,
    required int userTeamId,
  }) async {
    final res = await RemoteRequest.getData(
      url:
          '/league-application/leagues/$leagueSyncId/user-teams/$userTeamId/eligible-members',
    );
    return EligibleRosterResponseModel.fromJson(_unwrapMap(res));
  }

  Future<void> respondToLeagueInvitation({
    required String leagueSyncId,
    required int invitationId,
    required String action, // accept | reject
    List<SelectedRosterPlayerInput>? players,
  }) async {
    await RemoteRequest.postData(
      path:
          '/league-application/leagues/$leagueSyncId/team-invitations/$invitationId/respond',
      data: {
        'action': action,
        if (players != null) 'players': players.map((e) => e.toJson()).toList(),
      },
    );
  }

  Future<void> submitLeagueTeamJoinRequest({
    required String leagueSyncId,
    required int userTeamId,
    required List<SelectedRosterPlayerInput> players,
  }) async {
    await RemoteRequest.postData(
      path: '/league-application/leagues/$leagueSyncId/team-requests',
      data: {
        'user_team_id': userTeamId,
        'players': players.map((e) => e.toJson()).toList(),
      },
    );
  }

  Future<void> reviewLeagueTeamJoinRequest({
    required String leagueSyncId,
    required int invitationId,
    required String action, // approve | reject
  }) async {
    await RemoteRequest.postData(
      path:
          '/league-application/leagues/$leagueSyncId/team-requests/$invitationId/review',
      data: {'action': action},
    );
  }

  Future<void> updateTeamRosterInLeague({
    required String leagueSyncId,
    required String teamSyncId,
    required List<SelectedRosterPlayerInput> players,
  }) async {
    await RemoteRequest.putData(
      path: '/league-application/leagues/$leagueSyncId/teams/$teamSyncId/roster',
      data: {
        'players': players.map((e) => e.toJson()).toList(),
      },
    );
  }

  Future<void> withdrawTeamFromLeague({
    required String leagueSyncId,
    required String teamSyncId,
  }) async {
    await RemoteRequest.postData(
      path:
          '/league-application/leagues/$leagueSyncId/teams/$teamSyncId/withdraw',
    );
  }

  Future<void> removeReadyTeamByOrganizer({
    required String leagueSyncId,
    required String teamSyncId,
  }) async {
    await RemoteRequest.deleteData(
      path: '/league-application/leagues/$leagueSyncId/teams/$teamSyncId',
    );
  }

  Future<void> approveReadyTeams({
    required String leagueSyncId,
  }) async {
    await RemoteRequest.postData(
      path: '/league-application/leagues/$leagueSyncId/approve-ready-teams',
    );
  }
}
