import 'package:dio/dio.dart';
import '../../../team_and_player/data/model/team_model.dart';
import 'league_model.dart';

int _toInt(dynamic v, {int fallback = 0}) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString().trim()) ?? fallback;
}

bool _toBool(dynamic v, {bool fallback = false}) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().trim().toLowerCase();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return fallback;
}

String? _toStr(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

class LeagueEditConstraintsModel {
  final bool canEditStructure;
  final String registrationMode;
  final int currentAcceptedPlayersCount;
  final int acceptedTeamsCount;
  final int pendingOrganizerInvitesCount;
  final int minAllowedTeams;
  final int maxPlayersInAnyTeam;
  final int maxMainInAnyTeam;
  final int maxSubInAnyTeam;

  const LeagueEditConstraintsModel({
    this.canEditStructure = true,
    this.registrationMode = LeagueRegistrationModes.individual,
    this.currentAcceptedPlayersCount = 0,
    this.acceptedTeamsCount = 0,
    this.pendingOrganizerInvitesCount = 0,
    this.minAllowedTeams = 2,
    this.maxPlayersInAnyTeam = 0,
    this.maxMainInAnyTeam = 0,
    this.maxSubInAnyTeam = 0,
  });

  bool get isReadyTeams =>
      LeagueRegistrationModes.isReadyTeams(registrationMode);

  /// التحقق المحلي السريع قبل الإرسال للسيرفر
  String? validateCandidate({
    required int newMaxTeams,
    required int newMaxMain,
    required int newMaxSub,
  }) {
    if (newMaxTeams < 2) {
      return 'يجب أن يكون عدد الفرق فريقين على الأقل';
    }
    if (newMaxMain < 1) {
      return 'يجب أن يكون عدد اللاعبين الأساسيين لاعباً واحداً على الأقل';
    }
    if (newMaxSub < 0) {
      return 'عدد اللاعبين الاحتياط لا يمكن أن يكون سالباً';
    }

    final newTotalPerTeam = newMaxMain + newMaxSub;

    if (isReadyTeams) {
      final reserved = acceptedTeamsCount + pendingOrganizerInvitesCount;
      final minRequired = reserved > minAllowedTeams ? reserved : minAllowedTeams;
      if (newMaxTeams < minRequired) {
        return 'لا يمكن تقليل عدد الفرق لأقل من $minRequired (الفرق المقبولة + الدعوات المعلقة)';
      }
      if (newTotalPerTeam < maxPlayersInAnyTeam) {
        return 'يوجد فريق مقبول مسجّل فيه $maxPlayersInAnyTeam لاعب، لا يمكن تقليل الحد أقل من ذلك';
      }
      if (newMaxMain < maxMainInAnyTeam) {
        return 'يوجد فريق مقبول فيه $maxMainInAnyTeam لاعب أساسي، لا يمكن تقليل الأساسيين أقل من ذلك';
      }
      if (newMaxSub < maxSubInAnyTeam) {
        return 'يوجد فريق مقبول فيه $maxSubInAnyTeam لاعب احتياط، لا يمكن تقليل الاحتياط أقل من ذلك';
      }
    } else {
      final newCapacity = newMaxTeams * newTotalPerTeam;
      if (newCapacity < currentAcceptedPlayersCount) {
        final excess = currentAcceptedPlayersCount - newCapacity;
        return 'السعة الجديدة ($newCapacity) أقل من عدد اللاعبين المقبولين حالياً ($currentAcceptedPlayersCount). احذف $excess لاعب أولاً أو زد عدد اللاعبين لكل فريق.';
      }
      if (newTotalPerTeam < maxPlayersInAnyTeam) {
        return 'يوجد فريق مسكّن فيه حالياً $maxPlayersInAnyTeam لاعب. فكّ تسكين اللاعبين الزائدين أو زد الحد لكل فريق.';
      }
    }

    return null;
  }

  factory LeagueEditConstraintsModel.fromJson(Map<String, dynamic> json) {
    final regMode = LeagueRegistrationModes.normalize(
      _toStr(json['registration_mode'] ?? json['registrationMode']),
    );
    final accepted = _toInt(json['accepted_teams_count']);
    final pending = _toInt(json['pending_organizer_invites_count']);
    final fallbackMin = LeagueRegistrationModes.isReadyTeams(regMode)
        ? ((accepted + pending) > 2 ? (accepted + pending) : 2)
        : 2;

    return LeagueEditConstraintsModel(
      canEditStructure: _toBool(json['can_edit_structure'], fallback: true),
      registrationMode: regMode,
      currentAcceptedPlayersCount:
          _toInt(json['current_accepted_players_count']),
      acceptedTeamsCount: accepted,
      pendingOrganizerInvitesCount: pending,
      minAllowedTeams:
          _toInt(json['min_allowed_teams'], fallback: fallbackMin),
      maxPlayersInAnyTeam: _toInt(json['max_players_in_any_team']),
      maxMainInAnyTeam: _toInt(json['max_main_in_any_team']),
      maxSubInAnyTeam: _toInt(json['max_sub_in_any_team']),
    );
  }
}

class LeagueUpdateRequestModel {
  final String leagueSyncId;
  final String? name;
  final String? logoLocalPath;
  final String? subscriptionPrice;
  final String? type; // groups | points
  final int? maxTeams;
  final int? maxMainPlayers;
  final int? maxSubPlayers;

  const LeagueUpdateRequestModel({
    required this.leagueSyncId,
    this.name,
    this.logoLocalPath,
    this.subscriptionPrice,
    this.type,
    this.maxTeams,
    this.maxMainPlayers,
    this.maxSubPlayers,
  });

  Map<String, dynamic> toFieldsMap() => {
        if (name != null && name!.trim().isNotEmpty) 'name': name!.trim(),
        if (subscriptionPrice != null)
          'subscription_price': subscriptionPrice!.trim(),
        if (type != null && type!.trim().isNotEmpty)
          'type': LeagueTypes.normalize(type),
        if (maxTeams != null) 'max_teams': maxTeams,
        if (maxMainPlayers != null) 'max_main_players': maxMainPlayers,
        if (maxSubPlayers != null) 'max_sub_players': maxSubPlayers,
      };
}

class LeagueUpdateResponseModel {
  final LeagueModel league;
  final List<TeamModel>? teams;
  final List<TeamPlayerCategoryModel>? categories;
  final int? unassignedPlayersCount;

  const LeagueUpdateResponseModel({
    required this.league,
    this.teams,
    this.categories,
    this.unassignedPlayersCount,
  });

  factory LeagueUpdateResponseModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackLeagueSyncId,
  }) {
    final leagueMap = json['league'] is Map
        ? Map<String, dynamic>.from(json['league'] as Map)
        : json;

    var league = LeagueModel.fromJson(leagueMap);
    if (league.syncId.trim().isEmpty) {
      league = league.copyWith(syncId: fallbackLeagueSyncId);
    }

    List<TeamModel>? teams;
    if (json['teams'] is List) {
      teams = (json['teams'] as List)
          .whereType<Map>()
          .map(
            (e) => TeamModel.fromJson(Map<String, dynamic>.from(e))
                .copyWith(leagueSyncId: league.syncId),
          )
          .toList();
    }

    List<TeamPlayerCategoryModel>? categories;
    final rawCats =
        json['team_player_categories'] ?? json['categories'];
    if (rawCats is List) {
      categories = rawCats
          .whereType<Map>()
          .map(
            (e) => TeamPlayerCategoryModel.fromJson(
              Map<String, dynamic>.from(e),
            ).copyWith(leagueSyncId: league.syncId),
          )
          .toList();
    }

    return LeagueUpdateResponseModel(
      league: league,
      teams: teams,
      categories: categories,
      unassignedPlayersCount: json['unassigned_players_count'] != null
          ? _toInt(json['unassigned_players_count'])
          : null,
    );
  }
}

class RemoveLeaguePlayerResultModel {
  final String removedLeaguePlayerSyncId;
  final int remainingPlayersCount;
  final int leagueCapacity;

  const RemoveLeaguePlayerResultModel({
    required this.removedLeaguePlayerSyncId,
    this.remainingPlayersCount = 0,
    this.leagueCapacity = 0,
  });

  factory RemoveLeaguePlayerResultModel.fromJson(
    Map<String, dynamic> json, {
    required String fallbackSyncId,
  }) {
    return RemoveLeaguePlayerResultModel(
      removedLeaguePlayerSyncId:
          _toStr(json['removed_league_player_sync_id']) ?? fallbackSyncId,
      remainingPlayersCount: _toInt(json['remaining_players_count']),
      leagueCapacity: _toInt(json['league_capacity']),
    );
  }
}

class LeagueEditApiErrors {
  const LeagueEditApiErrors._();

  static const String structureLocked = 'LEAGUE_STRUCTURE_LOCKED';
  static const String capacityBelowPlayers = 'LEAGUE_CAPACITY_BELOW_PLAYERS';
  static const String maxTeamsBelowReserved = 'MAX_TEAMS_BELOW_RESERVED';
  static const String teamExceedsNewLimit = 'TEAM_EXCEEDS_NEW_LIMIT';
  static const String readyTeamExceedsNewLimit = 'READY_TEAM_EXCEEDS_NEW_LIMIT';
  static const String individualLeagueOnly = 'INDIVIDUAL_LEAGUE_ONLY';
  static const String rosterLocked = 'ROSTER_LOCKED';

  static String? extractCode(Object? error) {
    if (error is! DioException) return null;
    final data = error.response?.data;
    if (data is Map) {
      return _toStr(data['error_code'] ?? data['errorCode'] ?? data['code'])
          ?.toUpperCase();
    }
    return null;
  }

  static String extractMessage(
    Object? error, {
    String fallback = 'حدث خطأ أثناء تنفيذ العملية، حاول مرة أخرى',
  }) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final msg = _toStr(data['message']);
        if (msg != null) return msg;
      }
      final dioMsg = _toStr(error.message);
      if (dioMsg != null) return dioMsg;
    }
    return fallback;
  }
}
