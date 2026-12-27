import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/database/safirah_database.dart';
import '../../../match_term_event/data/model/terms_model.dart';
import '../../../team_and_player/data/model/team_model.dart';

class LeagueTypes {
  const LeagueTypes._();

  static const String groups = 'groups';
  static const String points = 'points';

  static String normalize(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    if (normalized == points) return points;
    return groups;
  }

  static bool isPoints(String? raw) => normalize(raw) == points;

  static bool isGroups(String? raw) => !isPoints(raw);
}

class LeagueRegistrationModes {
  const LeagueRegistrationModes._();

  static const String individual = 'individual';
  static const String readyTeams = 'ready_teams';

  static String normalize(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    if (normalized == readyTeams) return readyTeams;
    return individual;
  }

  static bool isReadyTeams(String? raw) => normalize(raw) == readyTeams;

  static bool isIndividual(String? raw) => !isReadyTeams(raw);
}

class LeagueVisibility {
  const LeagueVisibility._();

  static const String inviteOnly = 'invite_only';
  static const String public = 'public';
}

class LeagueStatusValues {
  const LeagueStatusValues._();

  static const String active = 'active';
  static const String suspended = 'suspended';
}

class LeagueAccessType {
  const LeagueAccessType._();

  static const String organizer = 'organizer';
  static const String staff = 'staff';
  static const String member = 'member';
  static const String visitor = 'visitor';
  static const String public = 'public';
}

class LeagueListScope {
  const LeagueListScope._();

  static const String all = 'all';
  static const String mine = 'mine';
}

class LeagueModel {
  final int? id;
  final String syncId;

  final String? name;
  final String? type;
  final String registrationMode;
  final int? organizerId;
  final String? scope;

  final DateTime? startDate;
  final DateTime? endDate;

  final int? maxTeams;
  final int? maxMainPlayers;
  final int? maxSubPlayers;

  final bool isPrivate;
  final String visibility;
  final String status;
  final String? suspendedReason;
  final bool hasGroups;
  final String? accessType;

  /// تاريخ إنشاء الدوري (مهم للترتيب: الأحدث أولاً)
  ///
  /// - في قاعدة البيانات غالبًا NOT NULL
  /// - في الـ API قد يكون غير موجود
  final DateTime? createdAt;

  final String? subscriptionPrice;

  final String? logoPath;

  final String? logoLocalPath;
  final String? nameOrganizer;
  final bool? canWatch;

  LeagueModel({
    this.id,
    String? syncId,
    this.name,
    this.type,
    String? registrationMode,
    this.organizerId,
    this.scope,
    this.startDate,
    this.endDate,
    this.maxTeams,
    this.maxMainPlayers,
    this.maxSubPlayers,
    this.isPrivate = false,
    String? visibility,
    String? status,
    this.suspendedReason,
    this.hasGroups = false,
    this.accessType,
    this.createdAt,
    this.subscriptionPrice,
    this.logoPath,
    this.logoLocalPath,
    this.nameOrganizer,
    this.canWatch = false,
  })  : syncId = (syncId != null && syncId.trim().isNotEmpty)
            ? syncId.trim()
            : const Uuid().v4(),
        registrationMode = LeagueRegistrationModes.normalize(registrationMode),
        visibility = _normalizeVisibility(visibility, hasGroups: hasGroups),
        status = (status != null && status.trim().isNotEmpty)
            ? status.trim().toLowerCase()
            : LeagueStatusValues.active;

  String get normalizedType => LeagueTypes.normalize(type);
  bool get isPointsLeague => LeagueTypes.isPoints(type);
  bool get isGroupsLeague => !isPointsLeague;
  String get typeLabelAr => isPointsLeague ? 'دوري نقاط' : 'دوري مجموعات';

  String get normalizedRegistrationMode =>
      LeagueRegistrationModes.normalize(registrationMode);
  bool get isReadyTeamsLeague =>
      LeagueRegistrationModes.isReadyTeams(registrationMode);
  bool get isIndividualLeague => !isReadyTeamsLeague;
  String get registrationModeLabelAr =>
      isReadyTeamsLeague ? 'فرق جاهزة' : 'لاعبين أفراد';

  bool get isPublic => visibility == LeagueVisibility.public;
  bool get isInviteOnly => !isPublic;
  bool get isSuspended => status == LeagueStatusValues.suspended;
  bool get isActive => !isSuspended;
  bool get isOrganizerAccess =>
      accessType?.trim().toLowerCase() == LeagueAccessType.organizer;
  bool get isMineScope {
    final normalized = accessType?.trim().toLowerCase();
    return normalized == LeagueAccessType.organizer ||
        normalized == LeagueAccessType.staff ||
        normalized == LeagueAccessType.member ||
        normalized == LeagueAccessType.visitor;
  }

  LeagueModel copyWith({
    int? id,
    String? syncId,
    String? name,
    String? type,
    String? registrationMode,
    int? organizerId,
    String? scope,
    DateTime? startDate,
    DateTime? endDate,
    int? maxTeams,
    int? maxMainPlayers,
    int? maxSubPlayers,
    bool? isPrivate,
    String? visibility,
    String? status,
    String? suspendedReason,
    bool clearSuspendedReason = false,
    bool? hasGroups,
    String? accessType,
    DateTime? createdAt,
    String? subscriptionPrice,
    String? logoPath,
    String? logoLocalPath,
    String? nameOrganizer,
    bool? canWatch,
  }) {
    final nextHasGroups = hasGroups ?? this.hasGroups;
    return LeagueModel(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      name: name ?? this.name,
      type: type ?? this.type,
      registrationMode: registrationMode ?? this.registrationMode,
      organizerId: organizerId ?? this.organizerId,
      scope: scope ?? this.scope,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      maxTeams: maxTeams ?? this.maxTeams,
      maxMainPlayers: maxMainPlayers ?? this.maxMainPlayers,
      maxSubPlayers: maxSubPlayers ?? this.maxSubPlayers,
      isPrivate: isPrivate ?? this.isPrivate,
      visibility: visibility ?? this.visibility,
      status: status ?? this.status,
      suspendedReason: clearSuspendedReason
          ? null
          : (suspendedReason ?? this.suspendedReason),
      hasGroups: nextHasGroups,
      accessType: accessType ?? this.accessType,
      createdAt: createdAt ?? this.createdAt,
      subscriptionPrice: subscriptionPrice ?? this.subscriptionPrice,
      logoPath: logoPath ?? this.logoPath,
      logoLocalPath: logoLocalPath ?? this.logoLocalPath,
      nameOrganizer: nameOrganizer ?? this.nameOrganizer,
      canWatch: canWatch ?? this.canWatch,
    );
  }

  // --------------------------
  // API JSON
  // --------------------------
  factory LeagueModel.fromJson(Map<String, dynamic> json) {
    final parsedHasGroups =
        _parseBool(json['has_groups'] ?? json['hasGroups']) ?? false;
    final rawVisibility = (json['visibility'] as String?)?.trim();
    final rawStatus = (json['status'] as String?)?.trim();
    final rawSuspendedReason =
        (json['suspended_reason'] ?? json['suspendedReason']) as String?;
    final rawAccessType =
        (json['access_type'] ?? json['accessType']) as String?;

    return LeagueModel(
      id: json['id'] as int?,
      syncId: (json['sync_id'] ?? json['syncId']) as String?,
      name: (json['league_name'] ?? json['name']) as String?,
      type: (json['league_type'] ?? json['type']) as String?,
      registrationMode:
          (json['registration_mode'] ?? json['registrationMode']) as String?,
      organizerId: json['organizer_id'] as int?,
      scope: (json['league_scope'] ?? json['scope']) as String?,
      startDate: _parseDate(json['start_date'] ?? json['startDate']),
      endDate: _parseDate(json['end_date'] ?? json['endDate']),
      maxTeams: (json['max_teams'] ?? json['maxTeams']) as int?,
      maxMainPlayers:
          (json['max_main_players'] ?? json['maxMainPlayers']) as int?,
      maxSubPlayers:
          (json['max_sub_players'] ?? json['maxSubPlayers']) as int?,
      isPrivate:
          _parseBool(json['is_private'] ?? json['isPrivate']) ?? false,
      visibility: rawVisibility,
      status: rawStatus ?? LeagueStatusValues.active,
      suspendedReason: rawSuspendedReason?.trim().isNotEmpty == true
          ? rawSuspendedReason!.trim()
          : null,
      hasGroups: parsedHasGroups,
      accessType: rawAccessType?.trim().isNotEmpty == true
          ? rawAccessType!.trim().toLowerCase()
          : null,
      createdAt: _parseDate(json['created_at'] ?? json['createdAt']),
      subscriptionPrice: json['subscription_price']?.toString(),
      logoPath: (json['logo_path'] ?? json['logoPath'] ?? json['logo_url'])
          as String?,
      canWatch: _parseBool(json['can_watch'] ?? json['canWatch']) ?? false,
      nameOrganizer: (json['organizer_name'] as String?)?.trim(),
      // logoLocalPath: لا يأتي من API
    );
  }

  /// JSON للـ API (بدون ملفات)
  Map<String, dynamic> toJson() => {
        'sync_id': syncId,
        'name': name,
        if (type != null) 'type': type,
        'registration_mode': normalizedRegistrationMode,
        if (organizerId != null) 'organizer_id': organizerId,
        if (scope != null) 'league_scope': scope,
        if (startDate != null) 'start_date': startDate!.toIso8601String(),
        if (endDate != null) 'end_date': endDate!.toIso8601String(),
        if (maxTeams != null) 'max_teams': maxTeams,
        if (maxMainPlayers != null) 'max_main_players': maxMainPlayers,
        if (maxSubPlayers != null) 'max_sub_players': maxSubPlayers,
        'is_private': isPrivate,
        'visibility': visibility,
        'status': status,
        'has_groups': hasGroups,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (subscriptionPrice != null) 'subscription_price': subscriptionPrice,
      };

  static List<LeagueModel> fromJsonLeagueList(List json) {
    return json
        .whereType<Map>()
        .map((e) => LeagueModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  LeaguesCompanion toCompanion() => LeaguesCompanion.insert(
        syncId: syncId,
        name: name ?? '',
        type: type != null ? Value(type!) : const Value.absent(),
        registrationMode: Value(normalizedRegistrationMode),
        organizerId:
            organizerId != null ? Value(organizerId!) : const Value.absent(),
        scope: scope != null ? Value(scope!) : const Value.absent(),
        startDate: startDate != null ? Value(startDate!) : const Value.absent(),
        endDate: endDate != null ? Value(endDate!) : const Value.absent(),
        maxTeams: maxTeams != null ? Value(maxTeams!) : const Value.absent(),
        maxMainPlayers: maxMainPlayers != null
            ? Value(maxMainPlayers!)
            : const Value.absent(),
        maxSubPlayers: maxSubPlayers != null
            ? Value(maxSubPlayers!)
            : const Value.absent(),
        isPrivate: Value(isPrivate),
        visibility: Value(visibility),
        status: Value(status),
        suspendedReason: suspendedReason != null
            ? Value(suspendedReason)
            : const Value.absent(),
        hasGroups: Value(hasGroups),
        accessType:
            accessType != null ? Value(accessType) : const Value.absent(),
        createdAt: createdAt != null ? Value(createdAt!) : const Value.absent(),
        subscriptionPrice: subscriptionPrice ?? '',
        logoPath: logoPath != null ? Value(logoPath!) : const Value.absent(),
        // ✅ NEW: لا تكتبها إلا إذا عندك قيمة (حتى ما تمسحها)
        logoLocalPath:
            logoLocalPath != null ? Value(logoLocalPath!) : const Value.absent(),
        nameOrganizer:
            nameOrganizer != null ? Value(nameOrganizer!) : const Value.absent(),
        canWatch: Value(canWatch ?? false),
      );

  /// Companion مخصص للبيانات القادمة من الريموت.
  ///
  /// مهم: لا نسمح أبدًا بتمرير `id` القادم من السيرفر إلى SQLite،
  /// لأن `leagues.id` محلي auto-increment ويجب أن يبقى تحت إدارة قاعدة البيانات.
  LeaguesCompanion toRemoteCompanion() => LeaguesCompanion(
        id: const Value.absent(),
        syncId: Value(syncId),
        name: Value(name ?? ''),
        type: type != null ? Value(type!) : const Value.absent(),
        registrationMode: Value(normalizedRegistrationMode),
        organizerId:
            organizerId != null ? Value(organizerId!) : const Value.absent(),
        scope: scope != null ? Value(scope!) : const Value.absent(),
        startDate: startDate != null ? Value(startDate!) : const Value.absent(),
        endDate: endDate != null ? Value(endDate!) : const Value.absent(),
        maxTeams: maxTeams != null ? Value(maxTeams!) : const Value.absent(),
        maxMainPlayers: maxMainPlayers != null
            ? Value(maxMainPlayers!)
            : const Value.absent(),
        maxSubPlayers: maxSubPlayers != null
            ? Value(maxSubPlayers!)
            : const Value.absent(),
        isPrivate: Value(isPrivate),
        visibility: Value(visibility),
        status: Value(status),
        suspendedReason: Value(suspendedReason),
        hasGroups: Value(hasGroups),
        accessType:
            accessType != null ? Value(accessType) : const Value.absent(),
        createdAt: createdAt != null ? Value(createdAt!) : const Value.absent(),
        subscriptionPrice: Value(subscriptionPrice ?? ''),
        logoPath: logoPath != null ? Value(logoPath!) : const Value.absent(),
        logoLocalPath:
            logoLocalPath != null ? Value(logoLocalPath!) : const Value.absent(),
        nameOrganizer:
            nameOrganizer != null ? Value(nameOrganizer!) : const Value.absent(),
        canWatch: Value(canWatch ?? false),
      );

  /// Upsert companion (use insertOnConflictUpdate)
  LeaguesCompanion toCompanionUpsert() => LeaguesCompanion(
        syncId: Value(syncId),
        name: Value(name ?? ''),
        type: type != null ? Value(type!) : const Value.absent(),
        registrationMode: Value(normalizedRegistrationMode),
        organizerId:
            organizerId != null ? Value(organizerId!) : const Value.absent(),
        scope: scope != null ? Value(scope!) : const Value.absent(),
        startDate: startDate != null ? Value(startDate!) : const Value.absent(),
        endDate: endDate != null ? Value(endDate!) : const Value.absent(),
        maxTeams: maxTeams != null ? Value(maxTeams!) : const Value.absent(),
        maxMainPlayers: maxMainPlayers != null
            ? Value(maxMainPlayers!)
            : const Value.absent(),
        maxSubPlayers: maxSubPlayers != null
            ? Value(maxSubPlayers!)
            : const Value.absent(),
        isPrivate: Value(isPrivate),
        visibility: Value(visibility),
        status: Value(status),
        suspendedReason: Value(suspendedReason),
        hasGroups: Value(hasGroups),
        accessType:
            accessType != null ? Value(accessType) : const Value.absent(),
        // لا نحدث createdAt عادةً، لكن إذا جاء من السيرفر نسمح بحفظه
        createdAt: createdAt != null ? Value(createdAt!) : const Value.absent(),
        subscriptionPrice: Value(subscriptionPrice ?? ''),
        logoPath: logoPath != null ? Value(logoPath!) : const Value.absent(),
        // ✅ NEW: لا تكتبها إلا إذا عندك قيمة (حتى ما تمسحها)
        logoLocalPath:
            logoLocalPath != null ? Value(logoLocalPath!) : const Value.absent(),
        nameOrganizer:
            nameOrganizer != null ? Value(nameOrganizer!) : const Value.absent(),
        canWatch: Value(canWatch ?? false),
      );

  LeaguesCompanion toRemoteCompanionUpsert() => LeaguesCompanion(
        id: const Value.absent(),
        syncId: Value(syncId),
        name: Value(name ?? ''),
        type: type != null ? Value(type!) : const Value.absent(),
        registrationMode: Value(normalizedRegistrationMode),
        organizerId:
            organizerId != null ? Value(organizerId!) : const Value.absent(),
        scope: scope != null ? Value(scope!) : const Value.absent(),
        startDate: startDate != null ? Value(startDate!) : const Value.absent(),
        endDate: endDate != null ? Value(endDate!) : const Value.absent(),
        maxTeams: maxTeams != null ? Value(maxTeams!) : const Value.absent(),
        maxMainPlayers: maxMainPlayers != null
            ? Value(maxMainPlayers!)
            : const Value.absent(),
        maxSubPlayers: maxSubPlayers != null
            ? Value(maxSubPlayers!)
            : const Value.absent(),
        isPrivate: Value(isPrivate),
        visibility: Value(visibility),
        status: Value(status),
        suspendedReason: Value(suspendedReason),
        hasGroups: Value(hasGroups),
        accessType:
            accessType != null ? Value(accessType) : const Value.absent(),
        createdAt: createdAt != null ? Value(createdAt!) : const Value.absent(),
        subscriptionPrice: Value(subscriptionPrice ?? ''),
        logoPath: logoPath != null ? Value(logoPath!) : const Value.absent(),
        logoLocalPath:
            logoLocalPath != null ? Value(logoLocalPath!) : const Value.absent(),
        nameOrganizer:
            nameOrganizer != null ? Value(nameOrganizer!) : const Value.absent(),
        canWatch: Value(canWatch ?? false),
      );

  static LeagueModel fromEntity(League e) => LeagueModel(
        id: e.id,
        syncId: e.syncId,
        name: e.name,
        type: e.type,
        registrationMode: e.registrationMode,
        organizerId: e.organizerId,
        scope: e.scope,
        startDate: e.startDate,
        endDate: e.endDate,
        maxTeams: e.maxTeams,
        maxMainPlayers: e.maxMainPlayers,
        maxSubPlayers: e.maxSubPlayers,
        isPrivate: e.isPrivate,
        visibility: e.visibility,
        status: e.status,
        suspendedReason: e.suspendedReason,
        hasGroups: e.hasGroups,
        accessType: e.accessType,
        subscriptionPrice: e.subscriptionPrice,
        logoPath: e.logoPath,
        createdAt: e.createdAt,
        // ✅ NEW
        logoLocalPath: e.logoLocalPath,
        nameOrganizer: e.nameOrganizer,
        canWatch: e.canWatch,
      );
}

String _normalizeVisibility(String? raw, {required bool hasGroups}) {
  final normalized = raw?.trim().toLowerCase();
  if (normalized == LeagueVisibility.public) {
    return LeagueVisibility.public;
  }
  if (normalized == LeagueVisibility.inviteOnly) {
    return LeagueVisibility.inviteOnly;
  }
  return hasGroups ? LeagueVisibility.public : LeagueVisibility.inviteOnly;
}

bool? _parseBool(dynamic v) {
  if (v == null) return null;
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final s = v.trim().toLowerCase();
    if (s == 'true' || s == '1') return true;
    if (s == 'false' || s == '0') return false;
  }
  return null;
}

DateTime? _parseDate(dynamic v) {
  if (v == null) return null;
  if (v is DateTime) return v;
  if (v is String && v.trim().isNotEmpty) return DateTime.tryParse(v);
  return null;
}

class LeagueBundleModel {
  final LeagueModel league;
  final List<TeamModel> teams;
  final List<TeamPlayerCategoryModel> categories;
  final List<LeagueTermModel> leagueTermModel;
  LeagueBundleModel({
    required this.league,
    required this.teams,
    required this.categories,
    required this.leagueTermModel,
  });

  factory LeagueBundleModel.fromJson(Map<String, dynamic> j) {
    final rawData = j['data'];
    final leagueJson = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : Map<String, dynamic>.from(j);
    final rawTerms = (leagueJson['league_terms'] ?? j['league_terms']) as List?;
    final rawTeams = (leagueJson['teams'] ?? j['teams']) as List?;
    final rawCategories =
        (leagueJson['team_player_categories'] ?? j['team_player_categories'])
            as List?;

    return LeagueBundleModel(
      league: LeagueModel.fromJson(leagueJson),
      leagueTermModel: (rawTerms ?? const [])
          .whereType<Map>()
          .map((e) => LeagueTermModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      teams: (rawTeams ?? const [])
          .whereType<Map>()
          .map((e) => TeamModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      categories: (rawCategories ?? const [])
          .whereType<Map>()
          .map((e) =>
              TeamPlayerCategoryModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}