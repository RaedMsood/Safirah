import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/network/errors/repo_guard.dart';
import '../data_source/user_teams_remote_data_source.dart';
import '../model/user_team_models.dart';

class UserTeamsRepository {
  final UserTeamsRemoteDataSource remote;

  const UserTeamsRepository({required this.remote});

  Future<Either<DioException, UserTeamModel>> createUserTeam({
    required String name,
    String? logoLocalPath,
  }) =>
      RepoGuard.run(
        action: () => remote.createUserTeam(
          name: name,
          logoLocalPath: logoLocalPath,
        ),
      );

  Future<Either<DioException, List<UserTeamModel>>> getMyTeams({
    String role = 'all',
  }) =>
      RepoGuard.run(action: () => remote.getMyTeams(role: role));

  Future<Either<DioException, UserTeamModel>> getUserTeamDetails(int teamId) =>
      RepoGuard.run(action: () => remote.getUserTeamDetails(teamId));

  Future<Either<DioException, UserTeamModel>> updateUserTeam({
    required int teamId,
    String? name,
    String? logoLocalPath,
  }) =>
      RepoGuard.run(
        action: () => remote.updateUserTeam(
          teamId: teamId,
          name: name,
          logoLocalPath: logoLocalPath,
        ),
      );

  Future<Either<DioException, Unit>> deleteUserTeam(int teamId) =>
      RepoGuard.run(
        action: () async {
          await remote.deleteUserTeam(teamId);
          return unit;
        },
      );

  Future<Either<DioException, List<SearchUserCandidateModel>>>
      searchUsersForTeam({
    required int teamId,
    required String search,
  }) =>
          RepoGuard.run(
            action: () => remote.searchUsersForTeam(
              teamId: teamId,
              search: search,
            ),
          );

  Future<Either<DioException, Unit>> sendPlayerInvitation({
    required int teamId,
    required int userId,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.sendPlayerInvitation(teamId: teamId, userId: userId);
          return unit;
        },
      );

  Future<Either<DioException, Unit>> cancelPlayerInvitation({
    required int teamId,
    required int invitationId,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.cancelPlayerInvitation(
            teamId: teamId,
            invitationId: invitationId,
          );
          return unit;
        },
      );

  Future<Either<DioException, List<UserTeamInvitationModel>>>
      getIncomingPlayerInvitations() => RepoGuard.run(
            action: () => remote.getIncomingPlayerInvitations(),
          );

  Future<Either<DioException, Unit>> respondToPlayerInvitation({
    required int invitationId,
    required String action,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.respondToPlayerInvitation(
            invitationId: invitationId,
            action: action,
          );
          return unit;
        },
      );

  Future<Either<DioException, Unit>> removeMember({
    required int teamId,
    required int userId,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.removeMember(teamId: teamId, userId: userId);
          return unit;
        },
      );

  Future<Either<DioException, Unit>> leaveTeam(int teamId) => RepoGuard.run(
        action: () async {
          await remote.leaveTeam(teamId);
          return unit;
        },
      );

  Future<Either<DioException, List<LeagueReadyTeamSearchItem>>>
      searchReadyTeamsForLeague({
    required String leagueSyncId,
    String search = '',
  }) =>
          RepoGuard.run(
            action: () => remote.searchReadyTeamsForLeague(
              leagueSyncId: leagueSyncId,
              search: search,
            ),
          );

  Future<Either<DioException, LeagueTeamInvitationsOverviewModel>>
      getLeagueTeamInvitationsOverview({
    required String leagueSyncId,
  }) =>
          RepoGuard.run(
            action: () => remote.getLeagueTeamInvitationsOverview(
              leagueSyncId: leagueSyncId,
            ),
          );

  Future<Either<DioException, Unit>> sendLeagueTeamInvitation({
    required String leagueSyncId,
    required int userTeamId,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.sendLeagueTeamInvitation(
            leagueSyncId: leagueSyncId,
            userTeamId: userTeamId,
          );
          return unit;
        },
      );

  Future<Either<DioException, Unit>> cancelLeagueTeamInvitation({
    required String leagueSyncId,
    required int invitationId,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.cancelLeagueTeamInvitation(
            leagueSyncId: leagueSyncId,
            invitationId: invitationId,
          );
          return unit;
        },
      );

  Future<Either<DioException, CaptainLeagueInvitationsModel>>
      getCaptainLeagueInvitations() => RepoGuard.run(
            action: () => remote.getCaptainLeagueInvitations(),
          );

  Future<Either<DioException, EligibleRosterResponseModel>>
      getEligibleRosterMembers({
    required String leagueSyncId,
    required int userTeamId,
  }) =>
          RepoGuard.run(
            action: () => remote.getEligibleRosterMembers(
              leagueSyncId: leagueSyncId,
              userTeamId: userTeamId,
            ),
          );

  Future<Either<DioException, Unit>> respondToLeagueInvitation({
    required String leagueSyncId,
    required int invitationId,
    required String action,
    List<SelectedRosterPlayerInput>? players,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.respondToLeagueInvitation(
            leagueSyncId: leagueSyncId,
            invitationId: invitationId,
            action: action,
            players: players,
          );
          return unit;
        },
      );

  Future<Either<DioException, Unit>> submitLeagueTeamJoinRequest({
    required String leagueSyncId,
    required int userTeamId,
    required List<SelectedRosterPlayerInput> players,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.submitLeagueTeamJoinRequest(
            leagueSyncId: leagueSyncId,
            userTeamId: userTeamId,
            players: players,
          );
          return unit;
        },
      );

  Future<Either<DioException, Unit>> reviewLeagueTeamJoinRequest({
    required String leagueSyncId,
    required int invitationId,
    required String action,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.reviewLeagueTeamJoinRequest(
            leagueSyncId: leagueSyncId,
            invitationId: invitationId,
            action: action,
          );
          return unit;
        },
      );

  Future<Either<DioException, Unit>> updateTeamRosterInLeague({
    required String leagueSyncId,
    required String teamSyncId,
    required List<SelectedRosterPlayerInput> players,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.updateTeamRosterInLeague(
            leagueSyncId: leagueSyncId,
            teamSyncId: teamSyncId,
            players: players,
          );
          return unit;
        },
      );

  Future<Either<DioException, Unit>> withdrawTeamFromLeague({
    required String leagueSyncId,
    required String teamSyncId,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.withdrawTeamFromLeague(
            leagueSyncId: leagueSyncId,
            teamSyncId: teamSyncId,
          );
          return unit;
        },
      );

  Future<Either<DioException, Unit>> removeReadyTeamByOrganizer({
    required String leagueSyncId,
    required String teamSyncId,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.removeReadyTeamByOrganizer(
            leagueSyncId: leagueSyncId,
            teamSyncId: teamSyncId,
          );
          return unit;
        },
      );

  Future<Either<DioException, Unit>> approveReadyTeams({
    required String leagueSyncId,
  }) =>
      RepoGuard.run(
        action: () async {
          await remote.approveReadyTeams(leagueSyncId: leagueSyncId);
          return unit;
        },
      );
}
