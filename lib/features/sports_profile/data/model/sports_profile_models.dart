import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

int _toInt(dynamic v, {int fallback = 0}) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString().trim()) ?? fallback;
}

int? _toNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString().trim());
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

List<Map<String, dynamic>> _toMapList(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}

/// ======================== POSITIONS & FOOT CATALOG ========================

class FootballPositionOption {
  const FootballPositionOption({
    required this.code,
    required this.labelAr,
    required this.zoneAr,
    required this.accentColor,
  });

  final String code;
  final String labelAr;
  final String zoneAr;
  final Color accentColor;
}

class FootballPositions {
  const FootballPositions._();

  static const List<FootballPositionOption> all = [
    FootballPositionOption(
      code: 'GK',
      labelAr: 'حارس مرمى',
      zoneAr: 'حراسة',
      accentColor: Color(0xffC27803),
    ),
    FootballPositionOption(
      code: 'CB',
      labelAr: 'قلب دفاع',
      zoneAr: 'دفاع',
      accentColor: Color(0xff1D4ED8),
    ),
    FootballPositionOption(
      code: 'LB',
      labelAr: 'ظهير أيسر',
      zoneAr: 'دفاع',
      accentColor: Color(0xff1D4ED8),
    ),
    FootballPositionOption(
      code: 'RB',
      labelAr: 'ظهير أيمن',
      zoneAr: 'دفاع',
      accentColor: Color(0xff1D4ED8),
    ),
    FootballPositionOption(
      code: 'CDM',
      labelAr: 'وسط دفاعي',
      zoneAr: 'وسط',
      accentColor: Color(0xff15803D),
    ),
    FootballPositionOption(
      code: 'CM',
      labelAr: 'وسط مركزي',
      zoneAr: 'وسط',
      accentColor: Color(0xff15803D),
    ),
    FootballPositionOption(
      code: 'CAM',
      labelAr: 'صانع ألعاب',
      zoneAr: 'وسط',
      accentColor: Color(0xff15803D),
    ),
    FootballPositionOption(
      code: 'LW',
      labelAr: 'جناح أيسر',
      zoneAr: 'هجوم',
      accentColor: Color(0xffB91C1C),
    ),
    FootballPositionOption(
      code: 'RW',
      labelAr: 'جناح أيمن',
      zoneAr: 'هجوم',
      accentColor: Color(0xffB91C1C),
    ),
    FootballPositionOption(
      code: 'ST',
      labelAr: 'مهاجم صريح',
      zoneAr: 'هجوم',
      accentColor: Color(0xffB91C1C),
    ),
  ];

  static FootballPositionOption? byCode(String? code) {
    final normalized = code?.trim().toUpperCase();
    if (normalized == null || normalized.isEmpty) return null;
    for (final p in all) {
      if (p.code == normalized) return p;
    }
    return null;
  }

  static String labelOf(String? code) {
    final found = byCode(code);
    if (found != null) return '${found.labelAr} (${found.code})';
    return code ?? 'غير محدد';
  }
}

class PreferredFootValues {
  const PreferredFootValues._();

  static const String right = 'right';
  static const String left = 'left';
  static const String both = 'both';

  static const List<({String value, String labelAr})> all = [
    (value: right, labelAr: 'اليمنى'),
    (value: left, labelAr: 'اليسرى'),
    (value: both, labelAr: 'كلتاهما'),
  ];

  static String labelOf(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case right:
        return 'اليمنى';
      case left:
        return 'اليسرى';
      case both:
        return 'كلتاهما';
      default:
        return 'غير محدد';
    }
  }
}

/// ======================== STATS, BADGES, HISTORY ========================

class PlayerCareerStatsModel {
  final int matchesPlayed;
  final int goals;
  final int assists;
  final int yellowCards;
  final int redCards;
  final int leaguesPlayed;
  final int titlesWon;
  final int manOfTheMatchCount;

  const PlayerCareerStatsModel({
    this.matchesPlayed = 0,
    this.goals = 0,
    this.assists = 0,
    this.yellowCards = 0,
    this.redCards = 0,
    this.leaguesPlayed = 0,
    this.titlesWon = 0,
    this.manOfTheMatchCount = 0,
  });

  int get goalContributions => goals + assists;

  factory PlayerCareerStatsModel.fromJson(Map<String, dynamic> json) {
    return PlayerCareerStatsModel(
      matchesPlayed: _toInt(json['matches_played']),
      goals: _toInt(json['goals']),
      assists: _toInt(json['assists']),
      yellowCards: _toInt(json['yellow_cards']),
      redCards: _toInt(json['red_cards']),
      leaguesPlayed: _toInt(json['leagues_played']),
      titlesWon: _toInt(json['titles_won']),
      manOfTheMatchCount: _toInt(json['man_of_the_match_count']),
    );
  }
}

class SportsProfileBadgesModel {
  final int myTeamsCount;
  final int incomingTeamInvitationsCount;
  final int incomingLeagueInvitationsCount;
  final int myLeaguesCount;

  const SportsProfileBadgesModel({
    this.myTeamsCount = 0,
    this.incomingTeamInvitationsCount = 0,
    this.incomingLeagueInvitationsCount = 0,
    this.myLeaguesCount = 0,
  });

  int get totalPendingInvitations =>
      incomingTeamInvitationsCount + incomingLeagueInvitationsCount;

  factory SportsProfileBadgesModel.fromJson(Map<String, dynamic> json) {
    return SportsProfileBadgesModel(
      myTeamsCount: _toInt(json['my_teams_count']),
      incomingTeamInvitationsCount:
          _toInt(json['incoming_team_invitations_count']),
      incomingLeagueInvitationsCount:
          _toInt(json['incoming_league_invitations_count']),
      myLeaguesCount: _toInt(json['my_leagues_count']),
    );
  }
}

class PlayerTeamMembershipModel {
  final int id;
  final String name;
  final String? logoUrl;
  final String role; // captain | member

  const PlayerTeamMembershipModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.role = 'member',
  });

  bool get isCaptain => role.trim().toLowerCase() == 'captain';

  factory PlayerTeamMembershipModel.fromJson(Map<String, dynamic> json) {
    return PlayerTeamMembershipModel(
      id: _toInt(json['id']),
      name: _toStr(json['name'] ?? json['team_name']) ?? '',
      logoUrl: _toStr(json['logo_url'] ?? json['logo']),
      role: (_toStr(json['role']) ?? 'member').toLowerCase(),
    );
  }
}

class PlayerLeagueHistoryItemModel {
  final String leagueSyncId;
  final String leagueName;
  final String? teamName;
  final String? teamLogoUrl;
  final int matchesPlayed;
  final int goals;
  final int assists;
  final int yellowCards;
  final int redCards;
  final bool isChampion;

  const PlayerLeagueHistoryItemModel({
    required this.leagueSyncId,
    required this.leagueName,
    this.teamName,
    this.teamLogoUrl,
    this.matchesPlayed = 0,
    this.goals = 0,
    this.assists = 0,
    this.yellowCards = 0,
    this.redCards = 0,
    this.isChampion = false,
  });

  factory PlayerLeagueHistoryItemModel.fromJson(Map<String, dynamic> json) {
    return PlayerLeagueHistoryItemModel(
      leagueSyncId: _toStr(json['league_sync_id']) ?? '',
      leagueName: _toStr(json['league_name']) ?? '',
      teamName: _toStr(json['team_name']),
      teamLogoUrl: _toStr(json['team_logo_url']),
      matchesPlayed: _toInt(json['matches_played']),
      goals: _toInt(json['goals']),
      assists: _toInt(json['assists']),
      yellowCards: _toInt(json['yellow_cards']),
      redCards: _toInt(json['red_cards']),
      isChampion: _toBool(json['is_champion']),
    );
  }
}

/// ======================== MAIN SPORTS PROFILE MODEL ========================

class SportsProfileModel {
  final int userId;
  final String name;
  final String? cityName;
  final String? avatarUrl;
  final String? primaryPosition;
  final String? secondaryPosition;
  final String? preferredFoot;
  final int? jerseyNumber;
  final int? heightCm;
  final int? weightKg;
  final String? bio;
  final bool isProfileCompleted;
  final PlayerCareerStatsModel stats;
  final SportsProfileBadgesModel badges;
  final List<PlayerTeamMembershipModel> teams;
  final List<PlayerLeagueHistoryItemModel> leagueHistory;

  const SportsProfileModel({
    required this.userId,
    required this.name,
    this.cityName,
    this.avatarUrl,
    this.primaryPosition,
    this.secondaryPosition,
    this.preferredFoot,
    this.jerseyNumber,
    this.heightCm,
    this.weightKg,
    this.bio,
    this.isProfileCompleted = false,
    this.stats = const PlayerCareerStatsModel(),
    this.badges = const SportsProfileBadgesModel(),
    this.teams = const [],
    this.leagueHistory = const [],
  });

  factory SportsProfileModel.fromJson(Map<String, dynamic> json) {
    final statsRaw = json['stats'];
    final badgesRaw = json['badges'];
    final primary = _toStr(json['primary_position'])?.toUpperCase();
    final secondary = _toStr(json['secondary_position'])?.toUpperCase();

    return SportsProfileModel(
      userId: _toInt(json['user_id'] ?? json['id']),
      name: _toStr(json['name']) ?? 'لاعب',
      cityName: _toStr(json['city_name']),
      avatarUrl: _toStr(json['avatar_url'] ?? json['avatar']),
      primaryPosition: primary,
      secondaryPosition: secondary,
      preferredFoot: _toStr(json['preferred_foot'])?.toLowerCase(),
      jerseyNumber: _toNullableInt(json['jersey_number']),
      heightCm: _toNullableInt(json['height_cm']),
      weightKg: _toNullableInt(json['weight_kg']),
      bio: _toStr(json['bio']),
      isProfileCompleted: _toBool(
        json['is_profile_completed'],
        fallback: primary != null,
      ),
      stats: statsRaw is Map
          ? PlayerCareerStatsModel.fromJson(Map<String, dynamic>.from(statsRaw))
          : const PlayerCareerStatsModel(),
      badges: badgesRaw is Map
          ? SportsProfileBadgesModel.fromJson(
              Map<String, dynamic>.from(badgesRaw),
            )
          : const SportsProfileBadgesModel(),
      teams: _toMapList(json['teams'])
          .map(PlayerTeamMembershipModel.fromJson)
          .toList(),
      leagueHistory: _toMapList(json['league_history'])
          .map(PlayerLeagueHistoryItemModel.fromJson)
          .toList(),
    );
  }
}

class UpdateSportsProfileRequest {
  final String? avatarLocalPath;
  final bool removeAvatar;
  final String? primaryPosition;
  final String? secondaryPosition;
  final String? preferredFoot;
  final int? jerseyNumber;
  final int? heightCm;
  final int? weightKg;
  final String? bio;

  const UpdateSportsProfileRequest({
    this.avatarLocalPath,
    this.removeAvatar = false,
    this.primaryPosition,
    this.secondaryPosition,
    this.preferredFoot,
    this.jerseyNumber,
    this.heightCm,
    this.weightKg,
    this.bio,
  });

  String? validate() {
    final p1 = primaryPosition?.trim().toUpperCase();
    final p2 = secondaryPosition?.trim().toUpperCase();
    if (p1 != null && p1.isNotEmpty && p2 != null && p2.isNotEmpty && p1 == p2) {
      return 'المركز الثانوي يجب أن يختلف عن المركز الأساسي';
    }
    if (jerseyNumber != null && (jerseyNumber! < 1 || jerseyNumber! > 99)) {
      return 'رقم القميص يجب أن يكون بين 1 و 99';
    }
    if (heightCm != null && (heightCm! < 120 || heightCm! > 230)) {
      return 'الطول يجب أن يكون بين 120 و 230 سم';
    }
    if (weightKg != null && (weightKg! < 35 || weightKg! > 160)) {
      return 'الوزن يجب أن يكون بين 35 و 160 كجم';
    }
    if (bio != null && bio!.trim().length > 200) {
      return 'النبذة يجب ألا تتجاوز 200 حرف';
    }
    return null;
  }

  Map<String, dynamic> toFieldsMap() => {
        if (removeAvatar) 'remove_avatar': true,
        'primary_position': primaryPosition ?? '',
        'secondary_position': secondaryPosition ?? '',
        'preferred_foot': preferredFoot ?? '',
        if (jerseyNumber != null) 'jersey_number': jerseyNumber,
        if (heightCm != null) 'height_cm': heightCm,
        if (weightKg != null) 'weight_kg': weightKg,
        'bio': (bio ?? '').trim(),
      };
}

class SportsProfileApiErrors {
  const SportsProfileApiErrors._();

  static String extractMessage(
    Object? error, {
    String fallback = 'تعذر تحميل الملف الرياضي، حاول مرة أخرى',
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
