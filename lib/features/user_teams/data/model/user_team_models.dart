import 'package:dio/dio.dart';

int _parseInt(dynamic v, {int fallback = 0}) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString().trim()) ?? fallback;
}

int? _parseNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString().trim());
}

bool _parseBool(dynamic v, {bool fallback = false}) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().trim().toLowerCase();
  if (s == 'true' || s == '1' || s == 'yes') return true;
  if (s == 'false' || s == '0' || s == 'no') return false;
  return fallback;
}

String? _parseString(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

DateTime? _parseDate(dynamic v) {
  if (v == null) return null;
  if (v is DateTime) return v;
  return DateTime.tryParse(v.toString().trim());
}

List<Map<String, dynamic>> _parseMapList(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}

/// ======================== USER TEAMS (PRIVATE CLUBS) ========================

class UserTeamMemberModel {
  final int userId;
  final String name;
  final String? avatarUrl;
  final String role; // captain | member
  final DateTime? joinedAt;

  const UserTeamMemberModel({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.role = 'member',
    this.joinedAt,
  });

  bool get isCaptain => role.trim().toLowerCase() == 'captain';

  factory UserTeamMemberModel.fromJson(Map<String, dynamic> json) {
    return UserTeamMemberModel(
      userId: _parseInt(json['user_id'] ?? json['id']),
      name: _parseString(json['name'] ?? json['user_name']) ?? 'لاعب',
      avatarUrl: _parseString(json['avatar_url'] ?? json['avatar']),
      role: (_parseString(json['role'] ?? json['team_role']) ?? 'member')
          .toLowerCase(),
      joinedAt: _parseDate(json['joined_at'] ?? json['created_at']),
    );
  }
}

class UserTeamInvitationModel {
  final int id;
  final int? teamId;
  final String? teamName;
  final String? teamLogoUrl;
  final String? captainName;
  final int membersCount;
  final int? userId;
  final String? userName;
  final String? avatarUrl;
  final String status; // pending | accepted | rejected | cancelled
  final DateTime? createdAt;

  const UserTeamInvitationModel({
    required this.id,
    this.teamId,
    this.teamName,
    this.teamLogoUrl,
    this.captainName,
    this.membersCount = 0,
    this.userId,
    this.userName,
    this.avatarUrl,
    this.status = 'pending',
    this.createdAt,
  });

  factory UserTeamInvitationModel.fromJson(Map<String, dynamic> json) {
    return UserTeamInvitationModel(
      id: _parseInt(json['id']),
      teamId: _parseNullableInt(json['team_id'] ?? json['user_team_id']),
      teamName: _parseString(json['team_name']),
      teamLogoUrl: _parseString(json['team_logo_url'] ?? json['logo_url']),
      captainName: _parseString(json['captain_name']),
      membersCount: _parseInt(json['members_count']),
      userId: _parseNullableInt(json['user_id']),
      userName: _parseString(json['user_name'] ?? json['name']),
      avatarUrl: _parseString(json['avatar_url'] ?? json['avatar']),
      status: (_parseString(json['status']) ?? 'pending').toLowerCase(),
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class UserTeamModel {
  final int id;
  final String name;
  final String? logoUrl;
  final int captainUserId;
  final String? captainName;
  final String myRole; // captain | member
  final int membersCount;
  final int pendingInvitationsCount;
  final DateTime? createdAt;
  final List<UserTeamMemberModel> members;
  final List<UserTeamInvitationModel> pendingInvitations;

  const UserTeamModel({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.captainUserId,
    this.captainName,
    this.myRole = 'member',
    this.membersCount = 0,
    this.pendingInvitationsCount = 0,
    this.createdAt,
    this.members = const [],
    this.pendingInvitations = const [],
  });

  bool get isCaptain => myRole.trim().toLowerCase() == 'captain';

  factory UserTeamModel.fromJson(Map<String, dynamic> json) {
    final membersList = _parseMapList(json['members'])
        .map(UserTeamMemberModel.fromJson)
        .toList();
    final invitesList = _parseMapList(json['pending_invitations'])
        .map(UserTeamInvitationModel.fromJson)
        .toList();

    return UserTeamModel(
      id: _parseInt(json['id']),
      name: _parseString(json['name'] ?? json['team_name']) ?? '',
      logoUrl: _parseString(json['logo_url'] ?? json['logo']),
      captainUserId: _parseInt(json['captain_user_id']),
      captainName: _parseString(json['captain_name']),
      myRole: (_parseString(json['my_role'] ?? json['role']) ?? 'member')
          .toLowerCase(),
      membersCount: _parseInt(
        json['members_count'],
        fallback: membersList.length,
      ),
      pendingInvitationsCount: _parseInt(
        json['pending_invitations_count'],
        fallback: invitesList.length,
      ),
      createdAt: _parseDate(json['created_at']),
      members: membersList,
      pendingInvitations: invitesList,
    );
  }
}

class SearchUserCandidateModel {
  final int userId;
  final String name;
  final String? phone;
  final String? avatarUrl;
  final bool alreadyMember;
  final bool hasPendingInvite;

  const SearchUserCandidateModel({
    required this.userId,
    required this.name,
    this.phone,
    this.avatarUrl,
    this.alreadyMember = false,
    this.hasPendingInvite = false,
  });

  bool get canInvite => !alreadyMember && !hasPendingInvite;

  factory SearchUserCandidateModel.fromJson(Map<String, dynamic> json) {
    return SearchUserCandidateModel(
      userId: _parseInt(json['user_id'] ?? json['id']),
      name: _parseString(json['name'] ?? json['user_name']) ?? 'مستخدم',
      phone: _parseString(json['phone'] ?? json['phone_number']),
      avatarUrl: _parseString(json['avatar_url'] ?? json['avatar']),
      alreadyMember: _parseBool(json['already_member']),
      hasPendingInvite: _parseBool(json['has_pending_invite']),
    );
  }
}

/// ======================== READY-TEAMS LEAGUE MODELS ========================

class LeagueReadyTeamSearchItem {
  final int id;
  final String name;
  final String? logoUrl;
  final int captainUserId;
  final String? captainName;
  final int membersCount;
  final bool isEligible;
  final String? invitationStatus; // null | pending | accepted | rejected

  const LeagueReadyTeamSearchItem({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.captainUserId,
    this.captainName,
    this.membersCount = 0,
    this.isEligible = false,
    this.invitationStatus,
  });

  bool get isPending => invitationStatus == 'pending';
  bool get isAccepted => invitationStatus == 'accepted';
  bool get canInvite => isEligible && !isPending && !isAccepted;

  factory LeagueReadyTeamSearchItem.fromJson(Map<String, dynamic> json) {
    return LeagueReadyTeamSearchItem(
      id: _parseInt(json['id'] ?? json['user_team_id']),
      name: _parseString(json['name'] ?? json['team_name']) ?? '',
      logoUrl: _parseString(json['logo_url'] ?? json['team_logo_url']),
      captainUserId: _parseInt(json['captain_user_id']),
      captainName: _parseString(json['captain_name']),
      membersCount: _parseInt(json['members_count']),
      isEligible: _parseBool(json['is_eligible']),
      invitationStatus: _parseString(json['invitation_status'])?.toLowerCase(),
    );
  }
}

class LeagueTeamInvitationModel {
  final int id;
  final String? leagueSyncId;
  final String? leagueName;
  final String? leagueType;
  final int maxMainPlayers;
  final int maxSubPlayers;
  final String direction; // organizer_invite | team_request
  final String status; // pending | accepted | rejected | cancelled
  final int userTeamId;
  final String teamName;
  final String? teamLogoUrl;
  final String? captainName;
  final int membersCount;
  final int? selectedPlayersCount;
  final DateTime? createdAt;

  const LeagueTeamInvitationModel({
    required this.id,
    this.leagueSyncId,
    this.leagueName,
    this.leagueType,
    this.maxMainPlayers = 0,
    this.maxSubPlayers = 0,
    this.direction = 'organizer_invite',
    this.status = 'pending',
    required this.userTeamId,
    required this.teamName,
    this.teamLogoUrl,
    this.captainName,
    this.membersCount = 0,
    this.selectedPlayersCount,
    this.createdAt,
  });

  int get requiredTotal => maxMainPlayers + maxSubPlayers;
  bool get isPending => status == 'pending';
  bool get isTeamRequest => direction == 'team_request';

  factory LeagueTeamInvitationModel.fromJson(Map<String, dynamic> json) {
    return LeagueTeamInvitationModel(
      id: _parseInt(json['id']),
      leagueSyncId: _parseString(json['league_sync_id'] ?? json['leagueSyncId']),
      leagueName: _parseString(json['league_name']),
      leagueType: _parseString(json['league_type']),
      maxMainPlayers: _parseInt(json['max_main_players']),
      maxSubPlayers: _parseInt(json['max_sub_players']),
      direction:
          (_parseString(json['direction']) ?? 'organizer_invite').toLowerCase(),
      status: (_parseString(json['status']) ?? 'pending').toLowerCase(),
      userTeamId: _parseInt(json['user_team_id'] ?? json['team_id']),
      teamName: _parseString(json['team_name'] ?? json['name']) ?? '',
      teamLogoUrl: _parseString(json['team_logo_url'] ?? json['logo_url']),
      captainName: _parseString(json['captain_name']),
      membersCount: _parseInt(json['members_count']),
      selectedPlayersCount: _parseNullableInt(json['selected_players_count']),
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class LeagueTeamCapacitySummary {
  final int maxTeams;
  final int acceptedTeamsCount;
  final int pendingOrganizerInvitesCount;
  final int availableInviteSlots;
  final int maxMainPlayers;
  final int maxSubPlayers;
  final int requiredPlayersPerTeam;

  const LeagueTeamCapacitySummary({
    this.maxTeams = 0,
    this.acceptedTeamsCount = 0,
    this.pendingOrganizerInvitesCount = 0,
    this.availableInviteSlots = 0,
    this.maxMainPlayers = 0,
    this.maxSubPlayers = 0,
    this.requiredPlayersPerTeam = 0,
  });

  bool get hasOpenInviteSlot => availableInviteSlots > 0;
  bool get isTeamsCountComplete => maxTeams > 0 && acceptedTeamsCount >= maxTeams;

  factory LeagueTeamCapacitySummary.fromJson(Map<String, dynamic> json) {
    final maxTeams = _parseInt(json['max_teams']);
    final accepted = _parseInt(json['accepted_teams_count']);
    final pendingInv = _parseInt(json['pending_organizer_invites_count']);
    final main = _parseInt(json['max_main_players']);
    final sub = _parseInt(json['max_sub_players']);
    final computedSlots = maxTeams - accepted - pendingInv;

    return LeagueTeamCapacitySummary(
      maxTeams: maxTeams,
      acceptedTeamsCount: accepted,
      pendingOrganizerInvitesCount: pendingInv,
      availableInviteSlots: _parseInt(
        json['available_invite_slots'],
        fallback: computedSlots < 0 ? 0 : computedSlots,
      ),
      maxMainPlayers: main,
      maxSubPlayers: sub,
      requiredPlayersPerTeam: _parseInt(
        json['required_players_per_team'],
        fallback: main + sub,
      ),
    );
  }
}

class LeagueTeamInvitationsOverviewModel {
  final LeagueTeamCapacitySummary summary;
  final List<LeagueTeamInvitationModel> organizerInvites;
  final List<LeagueTeamInvitationModel> teamRequests;

  const LeagueTeamInvitationsOverviewModel({
    this.summary = const LeagueTeamCapacitySummary(),
    this.organizerInvites = const [],
    this.teamRequests = const [],
  });

  factory LeagueTeamInvitationsOverviewModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final summaryRaw = json['summary'];
    return LeagueTeamInvitationsOverviewModel(
      summary: summaryRaw is Map
          ? LeagueTeamCapacitySummary.fromJson(
              Map<String, dynamic>.from(summaryRaw),
            )
          : const LeagueTeamCapacitySummary(),
      organizerInvites: _parseMapList(json['organizer_invites'])
          .map(LeagueTeamInvitationModel.fromJson)
          .toList(),
      teamRequests: _parseMapList(json['team_requests'])
          .map(LeagueTeamInvitationModel.fromJson)
          .toList(),
    );
  }
}

class CaptainLeagueInvitationsModel {
  final List<LeagueTeamInvitationModel> incomingInvites;
  final List<LeagueTeamInvitationModel> outgoingRequests;

  const CaptainLeagueInvitationsModel({
    this.incomingInvites = const [],
    this.outgoingRequests = const [],
  });

  factory CaptainLeagueInvitationsModel.fromJson(Map<String, dynamic> json) {
    return CaptainLeagueInvitationsModel(
      incomingInvites: _parseMapList(json['incoming_invites'])
          .map(LeagueTeamInvitationModel.fromJson)
          .toList(),
      outgoingRequests: _parseMapList(json['outgoing_requests'])
          .map(LeagueTeamInvitationModel.fromJson)
          .toList(),
    );
  }
}

class EligibleRosterMemberModel {
  final int userId;
  final String name;
  final String? avatarUrl;
  final String teamRole; // captain | member
  final bool isSelectedInThisTeam;
  final String? selectedStatus; // main | sub | null
  final bool isConflictInAnotherTeam;
  final String? conflictTeamName;

  const EligibleRosterMemberModel({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.teamRole = 'member',
    this.isSelectedInThisTeam = false,
    this.selectedStatus,
    this.isConflictInAnotherTeam = false,
    this.conflictTeamName,
  });

  bool get isCaptain => teamRole.trim().toLowerCase() == 'captain';

  factory EligibleRosterMemberModel.fromJson(Map<String, dynamic> json) {
    return EligibleRosterMemberModel(
      userId: _parseInt(json['user_id'] ?? json['id']),
      name: _parseString(json['name'] ?? json['user_name']) ?? 'لاعب',
      avatarUrl: _parseString(json['avatar_url'] ?? json['avatar']),
      teamRole:
          (_parseString(json['team_role'] ?? json['role']) ?? 'member')
              .toLowerCase(),
      isSelectedInThisTeam: _parseBool(json['is_selected_in_this_team']),
      selectedStatus: _parseString(json['selected_status'])?.toLowerCase(),
      isConflictInAnotherTeam: _parseBool(json['is_conflict_in_another_team']),
      conflictTeamName: _parseString(json['conflict_team_name']),
    );
  }
}

class EligibleRosterResponseModel {
  final int maxMainPlayers;
  final int maxSubPlayers;
  final int requiredTotal;
  final List<EligibleRosterMemberModel> members;

  const EligibleRosterResponseModel({
    this.maxMainPlayers = 0,
    this.maxSubPlayers = 0,
    this.requiredTotal = 0,
    this.members = const [],
  });

  factory EligibleRosterResponseModel.fromJson(Map<String, dynamic> json) {
    final main = _parseInt(json['max_main_players']);
    final sub = _parseInt(json['max_sub_players']);
    return EligibleRosterResponseModel(
      maxMainPlayers: main,
      maxSubPlayers: sub,
      requiredTotal: _parseInt(json['required_total'], fallback: main + sub),
      members: _parseMapList(json['members'])
          .map(EligibleRosterMemberModel.fromJson)
          .toList(),
    );
  }
}

class SelectedRosterPlayerInput {
  final int userId;
  final String status; // main | sub

  const SelectedRosterPlayerInput({
    required this.userId,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'status': status,
      };
}

class IncompleteTeamRosterModel {
  final String teamSyncId;
  final String teamName;
  final int currentCount;
  final int requiredCount;

  const IncompleteTeamRosterModel({
    required this.teamSyncId,
    required this.teamName,
    required this.currentCount,
    required this.requiredCount,
  });

  factory IncompleteTeamRosterModel.fromJson(Map<String, dynamic> json) {
    return IncompleteTeamRosterModel(
      teamSyncId: _parseString(json['team_sync_id']) ?? '',
      teamName: _parseString(json['team_name']) ?? 'فريق',
      currentCount: _parseInt(json['current_count']),
      requiredCount: _parseInt(json['required_count']),
    );
  }
}

class ReadyTeamsApiErrors {
  const ReadyTeamsApiErrors._();

  static const String leagueSlotsFull = 'LEAGUE_SLOTS_FULL';
  static const String teamNotEnoughPlayers = 'TEAM_NOT_ENOUGH_PLAYERS';
  static const String invalidPlayersCount = 'INVALID_PLAYERS_COUNT';
  static const String duplicatePlayerInLeague = 'DUPLICATE_PLAYER_IN_LEAGUE';
  static const String rosterLocked = 'ROSTER_LOCKED';
  static const String teamsCountIncomplete = 'TEAMS_COUNT_INCOMPLETE';
  static const String teamRosterIncomplete = 'TEAM_ROSTER_INCOMPLETE';

  static String? extractErrorCode(Object? error) {
    if (error is! DioException) return null;
    final data = error.response?.data;
    if (data is Map) {
      return _parseString(data['error_code'] ?? data['errorCode'] ?? data['code'])
          ?.toUpperCase();
    }
    return null;
  }

  static String extractMessage(Object? error, {String fallback = 'حدث خطأ، حاول مرة أخرى'}) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final msg = _parseString(data['message']);
        if (msg != null) return msg;
      }
      final dioMsg = _parseString(error.message);
      if (dioMsg != null) return dioMsg;
    }
    return fallback;
  }

  static List<IncompleteTeamRosterModel> extractIncompleteTeams(Object? error) {
    if (error is! DioException) return const [];
    final root = error.response?.data;
    if (root is! Map) return const [];
    final data = root['data'];
    if (data is! Map) return const [];
    return _parseMapList(data['incomplete_teams'])
        .map(IncompleteTeamRosterModel.fromJson)
        .toList();
  }
}
