import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/database/safirah_database.dart';
import '../../../../../core/state/pagination_data/paginated_model.dart';
import '../model/league_edit_models.dart';
import '../model/league_model.dart';
import '../model/league_status_model.dart';
import '../model/rule_league_model.dart';
import '../service/league_service.dart';
import '../../../team_and_player/data/model/team_model.dart';
import 'package:rxdart/rxdart.dart';



class LeagueLocalDataSource {
  final Safirah db;
  final LeagueService _service;

  LeagueLocalDataSource(this.db) : _service = const LeagueService();
  //
  // Future<String> insertLeague(LeaguesCompanion league) async {
  //   final syncId =
  //       league.syncId.present && league.syncId.value.trim().isNotEmpty
  //           ? league.syncId.value
  //           : const Uuid().v7();
  //
  //   await db.into(db.leagues).insert(
  //         league.copyWith(
  //           syncId: Value(syncId),
  //         ),
  //       );
  //
  //   return syncId;
  // }

  Future<String> insertLeague(
      LeaguesCompanion league, {
        String? logoLocalPath,
      }) async {

    final syncId =
    league.syncId.present && league.syncId.value.trim().isNotEmpty
        ? league.syncId.value.trim()
        : const Uuid().v7();

    try {
   final x=   await db.into(db.leagues).insertReturning(
        league.copyWith(
          syncId: Value(syncId),
          logoLocalPath:
          (logoLocalPath != null && logoLocalPath.trim().isNotEmpty)
              ? Value(logoLocalPath.trim())
              : league.logoLocalPath,
        ),

      );
      print(x.logoLocalPath);
      return syncId;
    } catch (e, st) {

      // ignore: avoid_print
      print('❌ insertLeague failed: $e\n$st');
      rethrow;
    }
  }
  /// Wrapper للتوافق: يستدعي أول صفحة بحجم كبير (سلوك قريب من القديم)
  Future<List<LeagueModel>> getAllLeaguesNoPagination() async {
    final leagues = await db.select(db.leagues).get();
    return leagues.map(LeagueModel.fromEntity).toList();
  }

  Future<LeagueModel> getLeague(String leagueSyncId) async {
    final league = await (db.select(db.leagues)
          ..where((t) => t.syncId.equals(leagueSyncId)))
        .getSingleOrNull();
    return LeagueModel.fromEntity(league!);
  }

  /// حساب قيود تعديل الدوري محلياً من Drift كقراءة سريعة أو احتياطية
  Future<LeagueEditConstraintsModel> computeLocalEditConstraints(
    String leagueSyncId,
  ) async {
    final leagueRow = await (db.select(db.leagues)
          ..where((t) => t.syncId.equals(leagueSyncId))
          ..limit(1))
        .getSingleOrNull();
    final statusRow = await (db.select(db.leagueStatus)
          ..where((t) => t.leagueSyncId.equals(leagueSyncId))
          ..limit(1))
        .getSingleOrNull();

    final regMode = LeagueRegistrationModes.normalize(
      leagueRow?.registrationMode,
    );
    final canEditStructure = !(statusRow?.hasPlayersAssigned ?? false);

    final leaguePlayers = await (db.select(db.leaguePlayers)
          ..where((t) => t.leagueSyncId.equals(leagueSyncId)))
        .get();
    final teamsRows = await (db.select(db.teams)
          ..where((t) => t.leagueSyncId.equals(leagueSyncId)))
        .get();

    final teamSyncIds = teamsRows.map((e) => e.syncId).toList();
    final playersInTeams = teamSyncIds.isEmpty
        ? <Player>[]
        : await (db.select(db.players)
              ..where((p) => p.teamSyncId.isIn(teamSyncIds)))
            .get();

    final totalByTeam = <String, int>{};
    final mainByTeam = <String, int>{};
    final subByTeam = <String, int>{};
    for (final p in playersInTeams) {
      totalByTeam[p.teamSyncId] = (totalByTeam[p.teamSyncId] ?? 0) + 1;
      if (p.status.trim().toLowerCase() == 'sub') {
        subByTeam[p.teamSyncId] = (subByTeam[p.teamSyncId] ?? 0) + 1;
      } else {
        mainByTeam[p.teamSyncId] = (mainByTeam[p.teamSyncId] ?? 0) + 1;
      }
    }

    int maxOf(Iterable<int> values) {
      var m = 0;
      for (final v in values) {
        if (v > m) m = v;
      }
      return m;
    }

    final isReady = LeagueRegistrationModes.isReadyTeams(regMode);
    final acceptedTeamsCount = isReady ? teamsRows.length : 0;

    return LeagueEditConstraintsModel(
      canEditStructure: canEditStructure,
      registrationMode: regMode,
      currentAcceptedPlayersCount: leaguePlayers.length,
      acceptedTeamsCount: acceptedTeamsCount,
      pendingOrganizerInvitesCount: 0,
      minAllowedTeams:
          isReady ? (acceptedTeamsCount > 2 ? acceptedTeamsCount : 2) : 2,
      maxPlayersInAnyTeam: maxOf(totalByTeam.values),
      maxMainInAnyTeam: maxOf(mainByTeam.values),
      maxSubInAnyTeam: maxOf(subByTeam.values),
    );
  }

  /// تطبيق استجابة تعديل الدوري من السيرفر ذرّياً (Atomic Transaction):
  /// 1) تحديث صف الدوري (مع الحفاظ على الحقول المحلية مثل accessType/logoLocalPath عند اللزوم).
  /// 2) مطابقة الفرق: إضافة/تحديث الفرق الواردة، وحذف الفرق الزائدة مع فك تسكين لاعبيها ليصبحوا "بدون فريق".
  /// 3) مطابقة فئات القرعة: إضافة/تحديث الفئات الواردة، وحذف الزائدة مع تصفير team_player_category_id للاعبين المرتبطين بها.
  Future<void> applyLeagueUpdateFromRemote({
    required LeagueUpdateResponseModel response,
    String? logoLocalPath,
  }) async {
    final league = response.league;
    final leagueSyncId = league.syncId.trim();
    if (leagueSyncId.isEmpty) return;

    await db.transaction(() async {
      final existingLeague = await (db.select(db.leagues)
            ..where((t) => t.syncId.equals(leagueSyncId))
            ..limit(1))
          .getSingleOrNull();

      final companion = league
          .copyWith(
            accessType: league.accessType ?? existingLeague?.accessType,
            logoLocalPath: (logoLocalPath != null &&
                    logoLocalPath.trim().isNotEmpty)
                ? logoLocalPath.trim()
                : existingLeague?.logoLocalPath,
          )
          .toRemoteCompanionUpsert()
          .copyWith(updatedAt: Value(DateTime.now()));

      await db.into(db.leagues).insert(
            companion,
            onConflict: DoUpdate(
              (_) => companion,
              target: [db.leagues.syncId],
            ),
          );

      // 2) مطابقة فرق الدوري
      final incomingTeams = response.teams;
      if (incomingTeams != null) {
        final keepTeamSyncIds = <String>{};
        for (final t in incomingTeams) {
          final tid = t.syncId.trim();
          if (tid.isEmpty) continue;
          keepTeamSyncIds.add(tid);
          await db.into(db.teams).insert(
                TeamsCompanion(
                  syncId: Value(tid),
                  leagueSyncId: Value(leagueSyncId),
                  teamName: Value(t.teamName.trim()),
                  logoUrl: Value(t.logoUrl),
                  status: Value(t.status.isEmpty ? 'placeholder' : t.status),
                  sourceUserTeamId: t.sourceUserTeamId != null
                      ? Value(t.sourceUserTeamId)
                      : const Value.absent(),
                  captainUserId: t.captainUserId != null
                      ? Value(t.captainUserId)
                      : const Value.absent(),
                  updatedAt: Value(DateTime.now()),
                ),
                onConflict: DoUpdate(
                  (_) => TeamsCompanion(
                    teamName: Value(t.teamName.trim()),
                    logoUrl: Value(t.logoUrl),
                    status: Value(t.status.isEmpty ? 'placeholder' : t.status),
                    sourceUserTeamId: t.sourceUserTeamId != null
                        ? Value(t.sourceUserTeamId)
                        : const Value.absent(),
                    captainUserId: t.captainUserId != null
                        ? Value(t.captainUserId)
                        : const Value.absent(),
                    updatedAt: Value(DateTime.now()),
                  ),
                  target: [db.teams.syncId],
                ),
              );
        }

        // حذف الفرق التي أزالها السيرفر وفك تسكين لاعبيها ليصبحوا "بدون فريق"
        final existingTeams = await (db.select(db.teams)
              ..where((t) => t.leagueSyncId.equals(leagueSyncId)))
            .get();
        final removedTeamSyncIds = existingTeams
            .map((e) => e.syncId)
            .where((sid) => !keepTeamSyncIds.contains(sid))
            .toList();

        if (removedTeamSyncIds.isNotEmpty) {
          await (db.delete(db.players)
                ..where((p) => p.teamSyncId.isIn(removedTeamSyncIds)))
              .go();
          await (db.delete(db.teams)
                ..where((t) => t.syncId.isIn(removedTeamSyncIds)))
              .go();
        }
      }

      // 3) مطابقة فئات القرعة (لدوري اللاعبين الأفراد)
      final incomingCategories = response.categories;
      if (incomingCategories != null) {
        final existingCats = await (db.select(db.teamPlayerCategories)
              ..where((c) => c.leagueSyncId.equals(leagueSyncId)))
            .get();
        final existingBySyncId = {
          for (final c in existingCats) c.syncId: c,
        };
        final keepCatSyncIds = <String>{};

        for (final cat in incomingCategories) {
          final cid = cat.syncId.trim();
          if (cid.isEmpty) continue;
          keepCatSyncIds.add(cid);

          final found = existingBySyncId[cid];
          if (found != null) {
            await (db.update(db.teamPlayerCategories)
                  ..where((c) => c.id.equals(found.id)))
                .write(
              TeamPlayerCategoriesCompanion(
                name: Value(cat.name),
              ),
            );
          } else {
            await db.into(db.teamPlayerCategories).insert(
                  TeamPlayerCategoriesCompanion.insert(
                    syncId: cid,
                    leagueSyncId: leagueSyncId,
                    name: cat.name,
                  ),
                );
          }
        }

        final removedCats = existingCats
            .where((c) => !keepCatSyncIds.contains(c.syncId))
            .toList();
        if (removedCats.isNotEmpty) {
          final removedCatIds = removedCats.map((c) => c.id).toList();
          await (db.update(db.leaguePlayers)
                ..where((lp) =>
                    lp.leagueSyncId.equals(leagueSyncId) &
                    lp.teamPlayerCategoryId.isIn(removedCatIds)))
              .write(
            LeaguePlayersCompanion(
              teamPlayerCategoryId: const Value(null),
              updatedAt: Value(DateTime.now()),
            ),
          );
          await (db.delete(db.teamPlayerCategories)
                ..where((c) => c.id.isIn(removedCatIds)))
              .go();
        }
      }
    });
  }

  Future<bool> updateLeague(League league) =>
      db.update(db.leagues).replace(league);

  Future<int> deleteLeague(int id) =>
      (db.delete(db.leagues)..where((t) => t.id.equals(id))).go();

  Future<int> deleteLeagueBySyncId(String leagueSyncId) {
    final normalized = leagueSyncId.trim();
    if (normalized.isEmpty) return Future.value(0);
    return (db.delete(db.leagues)..where((t) => t.syncId.equals(normalized)))
        .go();
  }

  /// يرقّي الدوري محلياً إلى public عند تقسيم المجموعات (ما لم يكن موقوفاً من الإدارة).
  Future<void> markLeagueAsPublicLocally(String leagueSyncId) async {
    final normalized = leagueSyncId.trim();
    if (normalized.isEmpty) return;

    await (db.update(db.leagues)
          ..where((t) =>
              t.syncId.equals(normalized) &
              t.status.equals(LeagueStatusValues.suspended).not()))
        .write(
      LeaguesCompanion(
        visibility: const Value(LeagueVisibility.public),
        hasGroups: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> insertRule(LeagueRulesCompanion companion) {
    return db.into(db.leagueRules).insert(companion);
  }

  Future<List<LeagueRuleModel  >> getRulesByLeague(String leagueSyncId) async{
    final rule =await  (db.select(db.leagueRules)
          ..where((tbl) => tbl.leagueSyncId.equals(leagueSyncId)))
        .get();
    return rule.map(LeagueRuleModel.fromEntity).toList();
  }

  Future<int> deleteRule(String leagueSyncId) {
    return (db.delete(db.leagueRules)
          ..where((tbl) => tbl.leagueSyncId.equals(leagueSyncId)))
        .go();
  }

  Future<List<LeagueRuleModel>> insertRules({
    required List<LeagueRuleModel> rule,
    required String leagueSyncId,
  }) async {
    if (rule.isEmpty) return <LeagueRuleModel>[];

    return db.transaction(() async {
      await db.batch((batch) {
        batch.insertAll(
          db.leagueRules,
          rule.map((r) => r.toCompanion(leagueSyncId)).toList(),
        );
      });

      // رجّع القواعد المخزنة فعليًا للدوري (وبالتالي تحمل ids إن وُجدت)
      final stored = await (db.select(db.leagueRules)
            ..where((tbl) => tbl.leagueSyncId.equals(leagueSyncId)))
          .get();
      return stored.map(LeagueRuleModel.fromEntity).toList();
    });
  }

  Stream<List<League>> watchLeagues() => db.select(db.leagues).watch();

  Future<void> replaceAllLeagues(List<LeagueModel> leagues) async {
    await db.batch((batch) {
      batch.deleteWhere(db.leagues, (t) => const Constant(true));
      batch.insertAll(
        db.leagues,
        leagues.map((m) => m.toRemoteCompanion()).toList(),
      );
    });
  }

  /// إنشاء فئات اللاعبين (categories) ا��خاصة بالدوري وإرجاع السجلات المُضافة.
  Future<List<TeamPlayerCategoryModel>> createCategoriesOnLeagueCreate({
    required String leagueSyncId,
    required int maxMainPlayers,
    required int maxSubPlayers,
  }) async {
    final catsCount = _service.calculateCategoriesCount(
      maxMainPlayers: maxMainPlayers,
      maxSubPlayers: maxSubPlayers,
    );
    if (catsCount <= 0) return <TeamPlayerCategoryModel>[];
    final labels = _service.alphaLabels(catsCount);
    final companions = labels
        .map(
          (name) => TeamPlayerCategoriesCompanion.insert(
              leagueSyncId: leagueSyncId,
              name: name,
              syncId: const Uuid().v4()),
        )
        .toList();

    // insertAll لا يرجع IDs، لذلك ندرج واحداً واحداً ثم نرجع السجلات المقروءة.
    for (final c in companions) {
      await db.into(db.teamPlayerCategories).insert(c);
    }

    final rows = await (db.select(db.teamPlayerCategories)
          ..where((t) => t.leagueSyncId.equals(leagueSyncId))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    return rows.map(TeamPlayerCategoryModel.fromEntity).toList();
  }

  /// إنشاء الفرق (teams) الافتراضية الخاصة بالدوري وإرجاع السجلات المُضافة.
  Future<List<TeamModel>> createTeamsOnLeagueCreate({
    required String leagueSyncId,
    required int maxTeams,
  }) async {
    if (maxTeams <= 0) return <TeamModel>[];

    final companions = List.generate(
      maxTeams,
      (i) => TeamsCompanion.insert(
        leagueSyncId: leagueSyncId,
        syncId: const Uuid().v4(),
        teamName: 'الفريق ${i + 1}',
      ),
    );

    for (final c in companions) {
      await db.into(db.teams).insert(c);
    }

    final rows = await (db.select(db.teams)
          ..where((t) => t.leagueSyncId.equals(leagueSyncId))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    return rows.map(TeamModel.fromEntity).toList();
  }

  Future<void> updateLeagueStatus({
    required String leagueSyncId,
    bool? hasGroups,
    bool? hasTeamsInGroups,
    bool? hasMatches,
    bool? hasKnockout,

    bool? hasPlayersAssigned,
  }) async {
    try {
      final updateData = LeagueStatusCompanion(
        leagueSyncId: Value(leagueSyncId),
        updatedAt: Value(DateTime.now()),
        hasGroups: hasGroups != null ? Value(hasGroups) : const Value.absent(),
        hasTeamsInGroups: hasTeamsInGroups != null
            ? Value(hasTeamsInGroups)
            : const Value.absent(),
        hasMatches:
            hasMatches != null ? Value(hasMatches) : const Value.absent(),
        hasKnockout:
        hasKnockout != null ? Value(hasKnockout) : const Value.absent(),
        hasPlayersAssigned: hasPlayersAssigned != null
            ? Value(hasPlayersAssigned)
            : const Value.absent(),
      );

      await db.into(db.leagueStatus).insertOnConflictUpdate(updateData);

      print('✅ League status upserted for leagueId=$leagueSyncId');
    } catch (e, st) {
      print('❌ updateLeagueStatus ERROR: $e\n$st');
      rethrow;
    }
  }

  Future<LeagueStatusModel> getLeagueStatus(String leagueSyncId) async {
    final row = await (db.select(db.leagueStatus)
          ..where((tbl) => tbl.leagueSyncId.equals(leagueSyncId)))
        .getSingleOrNull();

    print(row);
    if (row == null) {
      return LeagueStatusModel(
        leagueSyncId: leagueSyncId,
      );
    }
    return LeagueStatusModel.fromEntity(row);
  }

  // Future<void> upsertLeaguesFromRemote(List<LeagueModel> leagues) async {
  //   if (leagues.isEmpty) return;
  //
  //   await db.transaction(() async {
  //     for (final m in leagues) {
  //       await db.into(db.leagues).insertOnConflictUpdate(m.toCompanionUpsert());
  //     }
  //   });
  // }
  Future<void> upsertLeaguesFromRemote(List<LeagueModel> leagues) async {
    if (leagues.isEmpty) return;

    await db.transaction(() async {
      for (final m in leagues) {
        await db.into(db.leagues).insert(
              m.toRemoteCompanion(),
              onConflict: DoUpdate(
                (old) => m.toRemoteCompanionUpsert(),
                target: [db.leagues.syncId],
              ),
            );
      }
    });
  }

  /// مزامنة الصفحة الأولى من الدوريات القادمة من السيرفر مع تنظيف الكاش المحلي
  /// من الدوريات المختفية أو الموقوفة إدارياً، مع حماية الدوريات المنشأة أوفلاين
  /// التي ما تزال معلّقة في [SyncQueue] أو زيارات الرابط المؤقتة.
  Future<void> syncFirstPageLeaguesFromRemote(
    List<LeagueModel> remoteLeagues, {
    String scope = LeagueListScope.all,
    Set<String> preserveSyncIds = const <String>{},
  }) async {
    final normalizedScope =
        scope.trim().isEmpty ? LeagueListScope.all : scope.trim().toLowerCase();

    await db.transaction(() async {
      final keepSyncIds = <String>{
        ...preserveSyncIds.map((e) => e.trim()).where((e) => e.isNotEmpty),
      };

      for (final m in remoteLeagues) {
        final sid = m.syncId.trim();
        if (sid.isEmpty) continue;
        keepSyncIds.add(sid);

        await db.into(db.leagues).insert(
              m.toRemoteCompanion(),
              onConflict: DoUpdate(
                (old) => m.toRemoteCompanionUpsert(),
                target: [db.leagues.syncId],
              ),
            );
      }

      if (normalizedScope != LeagueListScope.all) {
        return;
      }

      // حماية الدوريات المنشأة محلياً والتي لم تُرفع بعد إلى السيرفر
      final pendingSyncIds = await _getPendingLeagueSyncIds();
      keepSyncIds.addAll(pendingSyncIds);

      if (keepSyncIds.isEmpty) {
        await db.delete(db.leagues).go();
      } else {
        await (db.delete(db.leagues)
              ..where((t) => t.syncId.isNotIn(keepSyncIds.toList())))
            .go();
      }
    });
  }

  Future<Set<String>> _getPendingLeagueSyncIds() async {
    final rows = await (db.select(db.syncQueue)
          ..where((t) => t.entityType.equals('league') & t.synced.equals(false)))
        .get();

    final ids = <String>{};
    for (final row in rows) {
      try {
        final decoded = jsonDecode(row.payload);
        if (decoded is Map) {
          final direct = decoded['league_sync_id']?.toString().trim();
          if (direct != null && direct.isNotEmpty) {
            ids.add(direct);
            continue;
          }
          final league = decoded['league'];
          if (league is Map) {
            final nested =
                (league['sync_id'] ?? league['syncId'])?.toString().trim();
            if (nested != null && nested.isNotEmpty) {
              ids.add(nested);
            }
          }
        }
      } catch (_) {
        // تجاهل أي payload غير صالح
      }
    }
    return ids;
  }

  Stream<LeagueStatusModel> watchLeagueStatus({
    required String leagueSyncId,
  }) {
    return (db.select(db.leagueStatus)
      ..where((t) => t.leagueSyncId.equals(leagueSyncId)))
        .watchSingleOrNull()
        .map((row) {
      if (row == null) {
        return LeagueStatusModel(leagueSyncId: leagueSyncId);
      }
      return LeagueStatusModel.fromEntity(row);
    });
  }

  // --- Server-driven pagination meta for leagues ---
  static const String _leaguesResource = 'leagues';

  String _normalizeListScope(String scope) {
    final normalized = scope.trim().toLowerCase();
    return normalized == LeagueListScope.mine
        ? LeagueListScope.mine
        : LeagueListScope.all;
  }

  Future<void> upsertLeaguesPaginationMetaByScope({
    required String scope,
    required int lastPage,
    required int perPage,
    required int total,
  }) async {
    final normalizedScope = _normalizeListScope(scope);
    await db.into(db.paginationMeta).insertOnConflictUpdate(
          PaginationMetaCompanion.insert(
            resource: _leaguesResource,
            scope: Value(normalizedScope),
            key: const Value.absent(),
            parentKey: const Value.absent(),
            lastPage: Value(lastPage),
            perPage: Value(perPage),
            total: Value(total),
          ),
        );
  }

  Stream<PaginationModel<LeagueModel>> watchLeaguesUnifiedPagination({
    String scope = LeagueListScope.all,
    required int currentPage,
    int pageSize = 15,
  }) {
    final normalizedScope = _normalizeListScope(scope);
    final safePage = currentPage < 1 ? 1 : currentPage;
    final safePageSize = pageSize < 1 ? 1 : pageSize;
    final limit = safePage * safePageSize;

    final query = db.select(db.leagues);
    if (normalizedScope == LeagueListScope.mine) {
      query.where(
        (l) => l.accessType.isIn(const [
          LeagueAccessType.organizer,
          LeagueAccessType.staff,
          LeagueAccessType.member,
          LeagueAccessType.visitor,
        ]),
      );
    }
    query
      ..orderBy([
        (l) => OrderingTerm.desc(l.createdAt),
        (l) => OrderingTerm.desc(l.id),
      ])
      ..limit(limit);

    final leaguesStream = query
        .watch()
        .map((rows) => rows.map(LeagueModel.fromEntity).toList());

    final metaStream = (db.select(db.paginationMeta)
          ..where((t) => t.resource.equals(_leaguesResource))
          ..where((t) => t.scope.equals(normalizedScope))
          ..where((t) => t.key.isNull())
          ..where((t) => t.parentKey.isNull())
          ..limit(1))
        .watchSingleOrNull()
        .startWith(null);

    return Rx.combineLatest2<List<LeagueModel>, PaginationMetaData?,
        PaginationModel<LeagueModel>>(
      leaguesStream,
      metaStream,
      (rows, meta) {
        final total = meta?.total ?? rows.length;
        final lastPage = meta?.lastPage ??
            (total == 0 ? 0 : ((total + safePageSize - 1) ~/ safePageSize));
        final perPage = meta?.perPage ?? safePageSize;

        return PaginationModel<LeagueModel>(
          currentPage: safePage,
          lastPage: lastPage,
          perPage: perPage,
          total: total,
          data: rows,
        );
      },
    ).distinct((prev, next) {
      if (prev.currentPage != next.currentPage ||
          prev.lastPage != next.lastPage ||
          prev.total != next.total ||
          prev.data.length != next.data.length) {
        return false;
      }
      for (var i = 0; i < prev.data.length; i++) {
        final a = prev.data[i];
        final b = next.data[i];
        if (a.syncId != b.syncId ||
            a.name != b.name ||
            a.status != b.status ||
            a.visibility != b.visibility ||
            a.logoPath != b.logoPath ||
            a.logoLocalPath != b.logoLocalPath ||
            a.subscriptionPrice != b.subscriptionPrice ||
            a.maxTeams != b.maxTeams ||
            a.maxMainPlayers != b.maxMainPlayers ||
            a.maxSubPlayers != b.maxSubPlayers ||
            a.nameOrganizer != b.nameOrganizer) {
          return false;
        }
      }
      return true;
    });
  }
  Future<void> upsertLeagueBundle({
    required String leagueSyncId,
    required LeagueBundleModel bundle,
    String? fallbackAccessType,
    bool deleteMissingTeams = false,
    bool deleteMissingTerms = false,
    bool deleteMissingCategories = false,
  }) async {
    await db.transaction(() async {
      final existingLeague = await (db.select(db.leagues)
            ..where((t) => t.syncId.equals(leagueSyncId))
            ..limit(1))
          .getSingleOrNull();

      final incomingAccessType = bundle.league.accessType?.trim();
      final effectiveAccessType =
          (incomingAccessType != null && incomingAccessType.isNotEmpty)
              ? incomingAccessType
              : (existingLeague?.accessType ?? fallbackAccessType);

      final normalizedLeague = bundle.league.copyWith(
        syncId: leagueSyncId,
        accessType: effectiveAccessType,
      );

      // 1) League upsert
      await db.into(db.leagues).insert(
        normalizedLeague.toRemoteCompanion(),
        onConflict: DoUpdate(
          (old) => normalizedLeague.toRemoteCompanionUpsert(),
          target: [db.leagues.syncId],
        ),
      );

      if (normalizedLeague.hasGroups) {
        await db.into(db.leagueStatus).insertOnConflictUpdate(
              LeagueStatusCompanion(
                leagueSyncId: Value(leagueSyncId),
                hasGroups: const Value(true),
                updatedAt: Value(DateTime.now()),
              ),
            );
      }

      // 2) Terms + LeagueTerms upsert (من نفس payload)
      final keepTermSyncIds = <String>{};

      for (final lt in bundle.leagueTermModel) {
        final leagueTermSid = (lt.syncId).trim();
        final termSid = (lt.termSyncId).trim();

        // term nested
        final term = lt.term; // TermModel?
        final termNestedSid = (term?.syncId ?? '').trim();

        final effectiveTermSid = termSid.isNotEmpty ? termSid : termNestedSid;
        if (effectiveTermSid.isEmpty) continue;

        keepTermSyncIds.add(effectiveTermSid);

        await db.into(db.leagueTerms).insert(
          LeagueTermsCompanion(
            syncId: Value(leagueTermSid),
            leagueSyncId: Value(leagueSyncId),
            termSyncId: Value(effectiveTermSid),
            durationMinutes: Value(lt.durationMinutes),
            updatedAt: Value(DateTime.now()),
          ),
          onConflict: DoUpdate(
            (old) => LeagueTermsCompanion(
              durationMinutes: Value(lt.durationMinutes),
              updatedAt: Value(DateTime.now()),
            ),
            target: [db.leagueTerms.leagueSyncId, db.leagueTerms.termSyncId],
          ),
        );
      }

      // 3) Delete missing league_terms (اختياري)
      if (deleteMissingTerms) {
        if (keepTermSyncIds.isEmpty) {
          await (db.delete(db.leagueTerms)
            ..where((t) => t.leagueSyncId.equals(leagueSyncId)))
              .go();
        } else {
          await (db.delete(db.leagueTerms)
            ..where((t) =>
            t.leagueSyncId.equals(leagueSyncId) &
            t.termSyncId.isNotIn(keepTermSyncIds)))
              .go();
        }
      }
    });
  }
  Stream<LeagueModel?> watchLeague(String leagueSyncId) {
    return (db.select(db.leagues)..where((t) => t.syncId.equals(leagueSyncId)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : LeagueModel.fromEntity(row))
        .distinct();
  }

  /// مراقبة قواعد الدوري من قاعدة البيانات المحلية.
  ///
  /// - مرتب حسب `createdAt` ثم `id` لضمان ثبات ترتيب العرض.
  /// - يرجع `LeagueRuleModel` جاهز للاستخدام في الدومين.
  Stream<List<LeagueRuleModel>> watchLeagueRules({
    required String leagueSyncId,
  }) {
    return (db.select(db.leagueRules)
          ..where((t) => t.leagueSyncId.equals(leagueSyncId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.createdAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch()
        .map((rows) => rows.map(LeagueRuleModel.fromEntity).toList())
        .distinct();
  }

  /// Upsert لقواعد الدوري القادمة من السيرفر (أو أي مصدر)
  ///
  /// - يعمل upsert باستخدام المفتاح المنطقي: (leagueSyncId + syncId).
  /// - خيار [deleteMissing] يسمح بحذف القواعد المحلية التي لم تعد موجودة
  ///   ضمن [rules] لنفس الدوري.
  /// - يقوم بـ trim للقيم الأساسية لتفادي إدخالات غير نظيفة.
  Future<void> upsertLeagueRulesFromRemote({
    required String leagueSyncId,
    required List<LeagueRuleModel> rules,
    bool deleteMissing = false,
  }) async {
    final lid = leagueSyncId.trim();
    if (lid.isEmpty) return;

    // نظّف البيانات وامنع إدخالات syncId/description الفارغة
    final normalized = rules
        .map(
          (r) => r.copyWith(
            leagueSyncId: lid,
            syncId: r.syncId.trim(),
            description: r.description.trim(),
          ),
        )
        .where((r) => r.syncId.isNotEmpty && r.description.isNotEmpty)
        .toList();

    await db.transaction(() async {
      final keepSyncIds = <String>{};

      for (final r in normalized) {
        keepSyncIds.add(r.syncId);

        await db.into(db.leagueRules).insert(
              r.toCompanion(lid),
              onConflict: DoUpdate(
                (old) => LeagueRulesCompanion(
                  description: Value(r.description),
                  isMandatory: Value(r.isMandatory),
                  // لا نلمس createdAt عند التحديث
                ),
                // ✅ مفتاح منطقي: rule per league + syncId
                target: [db.leagueRules.leagueSyncId, db.leagueRules.syncId],
              ),
            );
      }

      if (deleteMissing) {
        if (keepSyncIds.isEmpty) {
          await (db.delete(db.leagueRules)
                ..where((t) => t.leagueSyncId.equals(lid)))
              .go();
        } else {
          await (db.delete(db.leagueRules)
                ..where((t) =>
                    t.leagueSyncId.equals(lid) & t.syncId.isNotIn(keepSyncIds)))
              .go();
        }
      }
    });
  }
}
