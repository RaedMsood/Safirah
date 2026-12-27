import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/state/data_state.dart';
import '../../../../core/state/state.dart';
import '../../../../injection.dart' as di;
import '../../data/data_source/user_teams_remote_data_source.dart';
import '../../data/model/user_team_models.dart';
import '../../data/repository/user_teams_repository.dart';

final userTeamsRepositoryProvider = Provider<UserTeamsRepository>((ref) {
  if (di.sl.isRegistered<UserTeamsRepository>()) {
    return di.sl<UserTeamsRepository>();
  }
  return const UserTeamsRepository(remote: UserTeamsRemoteDataSource());
});

/// ======================== MY USER TEAMS ========================

final myUserTeamsProvider = StateNotifierProvider.autoDispose<
    MyUserTeamsNotifier, DataState<List<UserTeamModel>>>((ref) {
  return MyUserTeamsNotifier(ref.read(userTeamsRepositoryProvider));
});

class MyUserTeamsNotifier
    extends StateNotifier<DataState<List<UserTeamModel>>> {
  final UserTeamsRepository _repo;

  MyUserTeamsNotifier(this._repo)
      : super(DataState<List<UserTeamModel>>.initial(const [])) {
    load();
  }

  Future<void> load({String role = 'all'}) async {
    state = state.copyWith(state: States.loading);
    final res = await _repo.getMyTeams(role: role);
    if (!mounted) return;
    res.fold(
      (e) => state = state.copyWith(state: States.error, exception: e),
      (list) => state = state.copyWith(state: States.loaded, data: list),
    );
  }

  Future<Either<DioException, UserTeamModel>> createTeam({
    required String name,
    String? logoLocalPath,
  }) async {
    final res = await _repo.createUserTeam(
      name: name,
      logoLocalPath: logoLocalPath,
    );
    if (res.isRight()) {
      await load();
    }
    return res;
  }

  Future<Either<DioException, Unit>> deleteTeam(int teamId) async {
    final res = await _repo.deleteUserTeam(teamId);
    if (res.isRight()) {
      await load();
    }
    return res;
  }
}

/// ======================== USER TEAM DETAILS ========================

final userTeamDetailsProvider = StateNotifierProvider.autoDispose
    .family<UserTeamDetailsNotifier, DataState<UserTeamModel?>, int>(
  (ref, teamId) => UserTeamDetailsNotifier(
    ref.read(userTeamsRepositoryProvider),
    teamId,
  ),
);

class UserTeamDetailsNotifier
    extends StateNotifier<DataState<UserTeamModel?>> {
  final UserTeamsRepository _repo;
  final int teamId;

  UserTeamDetailsNotifier(this._repo, this.teamId)
      : super(DataState<UserTeamModel?>.initial(null)) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(state: States.loading);
    final res = await _repo.getUserTeamDetails(teamId);
    if (!mounted) return;
    res.fold(
      (e) => state = state.copyWith(state: States.error, exception: e),
      (team) => state = state.copyWith(state: States.loaded, data: team),
    );
  }

  Future<Either<DioException, UserTeamModel>> updateTeam({
    String? name,
    String? logoLocalPath,
  }) async {
    final res = await _repo.updateUserTeam(
      teamId: teamId,
      name: name,
      logoLocalPath: logoLocalPath,
    );
    if (res.isRight()) {
      await load();
    }
    return res;
  }

  Future<Either<DioException, Unit>> inviteUser(int userId) async {
    final res = await _repo.sendPlayerInvitation(teamId: teamId, userId: userId);
    if (res.isRight()) {
      await load();
    }
    return res;
  }

  Future<Either<DioException, Unit>> cancelInvitation(int invitationId) async {
    final res = await _repo.cancelPlayerInvitation(
      teamId: teamId,
      invitationId: invitationId,
    );
    if (res.isRight()) {
      await load();
    }
    return res;
  }

  Future<Either<DioException, Unit>> removeMember(int userId) async {
    final res = await _repo.removeMember(teamId: teamId, userId: userId);
    if (res.isRight()) {
      await load();
    }
    return res;
  }

  Future<Either<DioException, Unit>> leaveTeam() => _repo.leaveTeam(teamId);
}

/// ======================== INCOMING TEAM INVITATIONS ========================

final incomingTeamInvitationsProvider = StateNotifierProvider.autoDispose<
    IncomingTeamInvitationsNotifier, DataState<List<UserTeamInvitationModel>>>(
  (ref) => IncomingTeamInvitationsNotifier(
    ref.read(userTeamsRepositoryProvider),
  ),
);

class IncomingTeamInvitationsNotifier
    extends StateNotifier<DataState<List<UserTeamInvitationModel>>> {
  final UserTeamsRepository _repo;

  IncomingTeamInvitationsNotifier(this._repo)
      : super(DataState<List<UserTeamInvitationModel>>.initial(const [])) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(state: States.loading);
    final res = await _repo.getIncomingPlayerInvitations();
    if (!mounted) return;
    res.fold(
      (e) => state = state.copyWith(state: States.error, exception: e),
      (list) => state = state.copyWith(state: States.loaded, data: list),
    );
  }

  Future<Either<DioException, Unit>> respond({
    required int invitationId,
    required String action,
  }) async {
    final res = await _repo.respondToPlayerInvitation(
      invitationId: invitationId,
      action: action,
    );
    if (res.isRight()) {
      await load();
    }
    return res;
  }
}

/// ======================== CAPTAIN LEAGUE INVITATIONS ========================

final captainLeagueInvitationsProvider = StateNotifierProvider.autoDispose<
    CaptainLeagueInvitationsNotifier, DataState<CaptainLeagueInvitationsModel>>(
  (ref) => CaptainLeagueInvitationsNotifier(
    ref.read(userTeamsRepositoryProvider),
  ),
);

class CaptainLeagueInvitationsNotifier
    extends StateNotifier<DataState<CaptainLeagueInvitationsModel>> {
  final UserTeamsRepository _repo;

  CaptainLeagueInvitationsNotifier(this._repo)
      : super(
          DataState<CaptainLeagueInvitationsModel>.initial(
            const CaptainLeagueInvitationsModel(),
          ),
        ) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(state: States.loading);
    final res = await _repo.getCaptainLeagueInvitations();
    if (!mounted) return;
    res.fold(
      (e) => state = state.copyWith(state: States.error, exception: e),
      (data) => state = state.copyWith(state: States.loaded, data: data),
    );
  }

  Future<Either<DioException, Unit>> rejectLeagueInvite({
    required String leagueSyncId,
    required int invitationId,
  }) async {
    final res = await _repo.respondToLeagueInvitation(
      leagueSyncId: leagueSyncId,
      invitationId: invitationId,
      action: 'reject',
    );
    if (res.isRight()) {
      await load();
    }
    return res;
  }
}

/// ======================== ORGANIZER READY-TEAMS OVERVIEW ========================

final leagueTeamInvitationsOverviewProvider = StateNotifierProvider.autoDispose
    .family<LeagueTeamInvitationsOverviewNotifier,
        DataState<LeagueTeamInvitationsOverviewModel>, String>(
  (ref, leagueSyncId) => LeagueTeamInvitationsOverviewNotifier(
    ref.read(userTeamsRepositoryProvider),
    leagueSyncId,
  ),
);

class LeagueTeamInvitationsOverviewNotifier
    extends StateNotifier<DataState<LeagueTeamInvitationsOverviewModel>> {
  final UserTeamsRepository _repo;
  final String leagueSyncId;

  LeagueTeamInvitationsOverviewNotifier(this._repo, this.leagueSyncId)
      : super(
          DataState<LeagueTeamInvitationsOverviewModel>.initial(
            const LeagueTeamInvitationsOverviewModel(),
          ),
        ) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(state: States.loading);
    final res = await _repo.getLeagueTeamInvitationsOverview(
      leagueSyncId: leagueSyncId,
    );
    if (!mounted) return;
    res.fold(
      (e) => state = state.copyWith(state: States.error, exception: e),
      (data) => state = state.copyWith(state: States.loaded, data: data),
    );
  }

  Future<Either<DioException, Unit>> sendInvite(int userTeamId) async {
    final res = await _repo.sendLeagueTeamInvitation(
      leagueSyncId: leagueSyncId,
      userTeamId: userTeamId,
    );
    if (res.isRight()) {
      await load();
    }
    return res;
  }

  Future<Either<DioException, Unit>> cancelInvite(int invitationId) async {
    final res = await _repo.cancelLeagueTeamInvitation(
      leagueSyncId: leagueSyncId,
      invitationId: invitationId,
    );
    if (res.isRight()) {
      await load();
    }
    return res;
  }

  Future<Either<DioException, Unit>> reviewRequest({
    required int invitationId,
    required String action,
  }) async {
    final res = await _repo.reviewLeagueTeamJoinRequest(
      leagueSyncId: leagueSyncId,
      invitationId: invitationId,
      action: action,
    );
    if (res.isRight()) {
      await load();
    }
    return res;
  }

  Future<Either<DioException, Unit>> removeTeam(String teamSyncId) async {
    final res = await _repo.removeReadyTeamByOrganizer(
      leagueSyncId: leagueSyncId,
      teamSyncId: teamSyncId,
    );
    if (res.isRight()) {
      await load();
    }
    return res;
  }

  Future<Either<DioException, Unit>> approveReadyTeams() async {
    return _repo.approveReadyTeams(leagueSyncId: leagueSyncId);
  }
}

/// ======================== ELIGIBLE ROSTER MEMBERS ========================

final eligibleRosterMembersProvider = StateNotifierProvider.autoDispose.family<
    EligibleRosterMembersNotifier,
    DataState<EligibleRosterResponseModel>,
    (String leagueSyncId, int userTeamId)>(
  (ref, args) => EligibleRosterMembersNotifier(
    ref.read(userTeamsRepositoryProvider),
    args.$1,
    args.$2,
  ),
);

class EligibleRosterMembersNotifier
    extends StateNotifier<DataState<EligibleRosterResponseModel>> {
  final UserTeamsRepository _repo;
  final String leagueSyncId;
  final int userTeamId;

  EligibleRosterMembersNotifier(
    this._repo,
    this.leagueSyncId,
    this.userTeamId,
  ) : super(
          DataState<EligibleRosterResponseModel>.initial(
            const EligibleRosterResponseModel(),
          ),
        ) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(state: States.loading);
    final res = await _repo.getEligibleRosterMembers(
      leagueSyncId: leagueSyncId,
      userTeamId: userTeamId,
    );
    if (!mounted) return;
    res.fold(
      (e) => state = state.copyWith(state: States.error, exception: e),
      (data) => state = state.copyWith(state: States.loaded, data: data),
    );
  }
}
