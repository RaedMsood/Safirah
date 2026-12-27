import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/database/sync_service.dart';
import '../../../../../core/database/sync_trigger.dart';
import '../../../../../core/network/connectivity_service.dart';
import '../../../../../core/network/errors/repo_guard.dart';
import '../../../../../core/network/errors/sync_dio_exception.dart';
import '../../../../../core/state/pagination_data/paginated_model.dart';
import '../../../../../features/authorization/data/data_source/authorization_local_data_source.dart';
import '../../../../../injection.dart' as di;
import '../../../../../services/auth/auth.dart';
import '../../../home/data/models/banners_model.dart';
import '../../../home/data/models/news_item_model.dart';
import '../../../team_and_player/data/model/team_model.dart';
import '../data_source/league_remote_data_source.dart';
import '../data_source/local_data_source.dart';
import '../model/league_edit_models.dart';
import '../model/league_model.dart';
import '../model/league_status_model.dart';
import '../model/report_model.dart';
import '../model/rule_league_model.dart';

class LeagueRepository {
  final LeagueLocalDataSource local;
  final LeagueRemoteDataSource remote;
  final ConnectivityService connectivity;
  final SyncService syncService;

  LeagueRepository({
    required this.local,
    required this.remote,
    required this.connectivity,
    required this.syncService,
  });

  Stream<PaginationModel<LeagueModel>> watchLeagues({
    String scope = LeagueListScope.all,
    int page = 1,
    int perPage = 15,
  }) {
    final normalizedScope =
        scope.trim().isEmpty ? LeagueListScope.all : scope.trim().toLowerCase();
    final safePage = page < 1 ? 1 : page;
    final safePerPage = perPage < 1 ? 1 : perPage;

    return local.watchLeaguesUnifiedPagination(
      scope: normalizedScope,
      currentPage: safePage,
      pageSize: safePerPage,
    );
  }

  Future<Either<DioException, PaginationModel<LeagueModel>?>> fetchLeaguesPage({
    String scope = LeagueListScope.all,
    int page = 1,
    int perPage = 15,
  }) async {
    return RepoGuard.run<PaginationModel<LeagueModel>?>(action: () async {
      final normalizedScope =
          scope.trim().isEmpty ? LeagueListScope.all : scope.trim().toLowerCase();
      final safePage = page < 1 ? 1 : page;
      final safePerPage = perPage < 1 ? 1 : perPage;

      if (!await connectivity.isOnline()) return null;

      final remotePage = await remote.fetchLeagues(
        page: safePage,
        perPage: safePerPage,
        scope: normalizedScope,
      );

      if (safePage == 1) {
        final preserveIds = await _getPendingLinkVisitsSafe();
        await local.syncFirstPageLeaguesFromRemote(
          remotePage.data,
          scope: normalizedScope,
          preserveSyncIds: preserveIds,
        );
      } else {
        await local.upsertLeaguesFromRemote(remotePage.data);
      }

      await local.upsertLeaguesPaginationMetaByScope(
        scope: normalizedScope,
        lastPage: remotePage.lastPage,
        perPage: remotePage.perPage,
        total: remotePage.total,
      );

      if (di.sl.isRegistered<SyncTrigger>()) {
        di.sl<SyncTrigger>().syncIfOnlineInBackground();
      }

      return remotePage;
    });
  }

  Stream<PaginationModel<LeagueModel>> getLeagues({
    String scope = LeagueListScope.all,
    int page = 1,
    int perPage = 15,
  }) {
    Future(() => fetchLeaguesPage(
          scope: scope,
          page: page,
          perPage: perPage,
        ));

    return watchLeagues(
      scope: scope,
      page: page,
      perPage: perPage,
    );
  }

  Future<Either<DioException, String>> createLeague(
      LeagueModel model, List<LeagueRuleModel> leagueRule) async {
    String stage = 'start';
    String? createdLeagueSyncId;
    try {
      stage = 'prepare_model';
      final uuid = const Uuid().v7();
      final ensuredBase =
          model.syncId.trim().isNotEmpty ? model : model.copyWith(syncId: uuid);
      final ensured = ensuredBase.copyWith(
        type: ensuredBase.normalizedType,
        registrationMode: ensuredBase.normalizedRegistrationMode,
        isPrivate: false,
        visibility: LeagueVisibility.inviteOnly,
        status: LeagueStatusValues.active,
        hasGroups: false,
        accessType: LeagueAccessType.organizer,
      );

      print(
        'ℹ️ createLeague start: syncId=${ensured.syncId}, '
        'name=${ensured.name}, rules=${leagueRule.length}, '
        'maxTeams=${ensured.maxTeams}, maxMainPlayers=${ensured.maxMainPlayers}, '
        'maxSubPlayers=${ensured.maxSubPlayers}, visibility=${ensured.visibility}, '
        'hasLogo=${(ensured.logoLocalPath ?? '').trim().isNotEmpty}',
      );

      stage = 'insert_league';
      final leagueSyncId = await local.insertLeague(
        ensured.toCompanion(),
        logoLocalPath: ensured.logoLocalPath,
      );
      createdLeagueSyncId = leagueSyncId;
      print('✅ createLeague insertLeague done: leagueSyncId=$leagueSyncId');

      stage = 'seed_creator_as_organizer';
      final auth = Auth();
      if (auth.loggedIn) {
        await di.sl<AuthorizationLocalDataSource>().seedCreatorAsOrganizer(
          leagueSyncId: leagueSyncId,
          userName: auth.name,
          userId: auth.user.user.id,
        );
        print(
          '✅ createLeague seedCreatorAsOrganizer done: '
          'leagueSyncId=$leagueSyncId, userId=${auth.user.user.id}',
        );
      } else {
        print('ℹ️ createLeague skipped organizer seeding: user not logged in');
      }

      stage = 'create_teams';
      final teams = ensured.isReadyTeamsLeague
          ? <TeamModel>[]
          : await local.createTeamsOnLeagueCreate(
              leagueSyncId: leagueSyncId,
              maxTeams: model.maxTeams ?? 0,
            );
      print(
        '✅ createLeague createTeamsOnLeagueCreate done: '
        'leagueSyncId=$leagueSyncId, teams=${teams.length}',
      );

      stage = 'create_categories';
      final categories = ensured.isReadyTeamsLeague
          ? <TeamPlayerCategoryModel>[]
          : await local.createCategoriesOnLeagueCreate(
              leagueSyncId: leagueSyncId,
              maxSubPlayers: model.maxSubPlayers ?? 0,
              maxMainPlayers: model.maxMainPlayers ?? 0,
            );
      print(
        '✅ createLeague createCategoriesOnLeagueCreate done: '
        'leagueSyncId=$leagueSyncId, categories=${categories.length}',
      );

      stage = 'update_league_status';
      await local.updateLeagueStatus(
        leagueSyncId: leagueSyncId,
        hasGroups: false,
        hasKnockout: false,
        hasTeamsInGroups: false,
        hasMatches: false,
        hasPlayersAssigned: false,
      );
      print('✅ createLeague updateLeagueStatus done: leagueSyncId=$leagueSyncId');

      stage = 'insert_rules';
      final rule =   await local.insertRules(
        leagueSyncId: leagueSyncId,
        rule: leagueRule.map((r) => r.copyWith(leagueSyncId: leagueSyncId)).toList(),
      );
      print(
        '✅ createLeague insertRules done: '
        'leagueSyncId=$leagueSyncId, rules=${rule.length}',
      );
      try {
        stage = 'prepare_sync_payload';
        final payloads = {
          'league_sync_id': leagueSyncId,
          'league': ensured.copyWith(syncId: leagueSyncId).toJson(),
          'team_player_categories': categories.map((c) => c.toJson()).toList(),
          'teams': teams.map((t) => t.toJson()).toList(),
          'league_rules': rule.map((t) => t.toJson()).toList(),
          if (ensured.logoLocalPath != null &&
              ensured.logoLocalPath!.isNotEmpty)
            '__files': [
              {'field': 'logo', 'path': ensured.logoLocalPath},
              {'field': 'logo_path', 'path': ensured.logoLocalPath},
              {'field': 'league[logo_path]', 'path': ensured.logoLocalPath},
            ]
        };

        stage = 'enqueue_sync_operation';
        await syncService.enqueueOperation(
          entityType: 'league',
          operation: SyncService.operationCreate,
          payload: payloads,
        );
        print('✅ createLeague enqueueOperation done: leagueSyncId=$leagueSyncId');

        try {
          stage = 'trigger_background_sync';
          di.sl<SyncTrigger>().syncIfOnlineInBackground();
          print('ℹ️ createLeague background sync triggered: leagueSyncId=$leagueSyncId');
        } on DioException catch (e) {
          print(
            '❌ createLeague background sync DioException '
            '[stage=$stage, leagueSyncId=$leagueSyncId]: '
            '${e.message} path=${e.requestOptions.path} response=${e.response?.data}',
          );
          return Left(SyncDioException.from(e));
        }
      } catch (e, st) {
        print(
          '❌ createLeague sync preparation/enqueue failed '
          '[stage=$stage, leagueSyncId=$leagueSyncId]: $e\n$st',
        );
        // keep offline-first stable
      }

      print('✅ createLeague success: leagueSyncId=$leagueSyncId');
      return Right(leagueSyncId);
    } on DioException catch (e, st) {
      print(
        '❌ createLeague DioException '
        '[stage=$stage, leagueSyncId=$createdLeagueSyncId]: '
        '${e.message} path=${e.requestOptions.path} response=${e.response?.data}\n$st',
      );
      // خطأ عادي (ليس من محاولات المزامنة الفورية هنا)
      return Left(e);
    } catch (e, st) {
      print(
        '❌ createLeague failed '
        '[stage=$stage, leagueSyncId=$createdLeagueSyncId]: $e\n$st',
      );
      return Left(
        DioException(
          requestOptions: RequestOptions(path: '/league/create'),
          error: e,
          stackTrace: st,
        ),
      );
    }
  }

  Future<Either<DioException, Unit>> replaceRulesForLeague(
      {required String leagueSyncId,
      required List<LeagueRuleModel> rules}) async {
    try {
      await local.insertRules(
        leagueSyncId: leagueSyncId,
        rule: rules,
      );
      await syncService.enqueueOperation(
        entityType: 'rule',
        operation: SyncService.operationCreate,
        payload:

          rules.first.toJson(),

      );
      di.sl<SyncTrigger>().syncIfOnlineInBackground();
      return right(unit); // نجاح
    } on DioException catch (e) {
      return left(e); // خطأ من نوع Dio
    } catch (e) {
      return left(DioException(
        requestOptions: RequestOptions(path: '/leagueRules'),
        error: e.toString(),
      ));
    }
  }

  Future<Either<DioException, LeagueModel>> getLeague({
    required String leagueSyncId,
  }) async {
    try {
      final r = await local.getLeague(leagueSyncId);
      return Right(r);
    } on DioException catch (e) {
      return Left(e);
    } catch (e) {
      return Left(DioException(
        requestOptions: RequestOptions(path: '/leagues/byPrivacy'),
        error: e,
      ));
    }
  }

  Future<Either<DioException, Unit>> updateLeagueStatus({
    required String leagueSyncId,
    bool? hasGroups,
    bool? hasTeamsInGroups,
    bool? hasMatches,
    bool? hasKnockout,
    bool? hasPlayersAssigned,
  }) async {
    return RepoGuard.run<Unit>(
      action: () async {
        await local.updateLeagueStatus(
          leagueSyncId: leagueSyncId,
          hasGroups: hasGroups,
          hasTeamsInGroups: hasTeamsInGroups,
          hasMatches: hasMatches,
          hasKnockout: hasKnockout,
          hasPlayersAssigned: hasPlayersAssigned,
        );
        if (hasGroups == true) {
          await local.markLeagueAsPublicLocally(leagueSyncId);
        }
        await syncService.enqueueOperation(
          entityType: 'leagueStatus',
          operation: SyncService.operationUpdate,
          payload: {
            'league_sync_id': leagueSyncId,
            'has_groups': hasGroups,
            'has_teams_in_groups': hasTeamsInGroups,
            'has_matches': hasMatches,
            'has_players_assigned': hasPlayersAssigned,
            'has_knockout': hasKnockout,
          },
        );

        try {
          await di.sl<SyncTrigger>().syncIfOnline();
        } on DioException catch (e) {
          throw SyncDioException.from(e);
        }
        return unit;
      },
    );
  }


  Stream<LeagueStatusModel> watchLeagueStatus({
    required String leagueSyncId,
  }) {
    return local.watchLeagueStatus(
      leagueSyncId: leagueSyncId,
    );
  }

  Future<Either<DioException, void>> refreshLeagueStatus({
    required String leagueSyncId,
  }) async {
    return RepoGuard.run<void>(action: () async {
      if (!await connectivity.isOnline()) return;
      try {
        final remoteStatus = await remote.getStatusOfLeague(
          leagueSyncId,
        );
        await local.updateLeagueStatus(
          leagueSyncId: leagueSyncId,
          hasKnockout: remoteStatus.hasKnockout,
          hasGroups: remoteStatus.hasGroups,
          hasTeamsInGroups: remoteStatus.hasTeamsInGroups,
          hasMatches: remoteStatus.hasMatches,
          hasPlayersAssigned: remoteStatus.hasPlayersInTeams,
        );
        if (remoteStatus.hasGroups) {
          await local.markLeagueAsPublicLocally(leagueSyncId);
        }
        if (di.sl.isRegistered<SyncTrigger>()) {
          await di.sl<SyncTrigger>().syncIfOnline();
        }
      } on DioException catch (e) {
        if (LeagueRemoteDataSource.isLeagueSuspendedError(e)) {
          await local.deleteLeagueBySyncId(leagueSyncId);
        }
        rethrow;
      }
    });
  }

  Future<Either<DioException, PaginationModel<NewsItemModel>>>
      getAllLatestLeagueNews(String leagueSyncId, int page) async {
    try {
      final remotes = await remote.getAllLatestLeagueNews(leagueSyncId, page);
      return Right(remotes);
    } on DioException catch (e) {
      return Left(e);
    }
  }

  Future<Either<DioException, Unit>> refreshLeagueBundle({
    required String leagueSyncId,
    bool viaLink = false,
  }) async {
    return RepoGuard.run<Unit>(action: () async {
      final normalizedSyncId = leagueSyncId.trim();
      if (normalizedSyncId.isEmpty) return unit;

      if (viaLink && !_isLoggedInSafe()) {
        await _addPendingLinkVisitSafe(normalizedSyncId);
      }

      if (!await connectivity.isOnline()) return unit;

      try {
        final bundle = await remote.getLeagueBundle(
          normalizedSyncId,
          viaLink: viaLink,
        );

        await local.upsertLeagueBundle(
          leagueSyncId: normalizedSyncId,
          bundle: bundle,
          fallbackAccessType: viaLink ? LeagueAccessType.visitor : null,
        );

        if (viaLink && _isLoggedInSafe()) {
          await _removePendingLinkVisitSafe(normalizedSyncId);
        }

        if (di.sl.isRegistered<SyncTrigger>()) {
          await di.sl<SyncTrigger>().syncIfOnline();
        }
        return unit;
      } on DioException catch (e) {
        if (LeagueRemoteDataSource.isLeagueSuspendedError(e)) {
          await local.deleteLeagueBySyncId(normalizedSyncId);
          await _removePendingLinkVisitSafe(normalizedSyncId);
        }
        rethrow;
      }
    });
  }

  /// يرسل زيارات الروابط التي قام بها المستخدم وهو Guest فور تسجيل الدخول.
  Future<Either<DioException, Unit>> flushPendingLinkVisits() async {
    return RepoGuard.run<Unit>(action: () async {
      if (!_isLoggedInSafe()) return unit;
      if (!await connectivity.isOnline()) return unit;

      final pendingIds = await _getPendingLinkVisitsSafe();
      if (pendingIds.isEmpty) return unit;

      for (final leagueSyncId in pendingIds) {
        try {
          await remote.recordLeagueVisit(leagueSyncId);
          await _removePendingLinkVisitSafe(leagueSyncId);
        } on DioException catch (e) {
          if (LeagueRemoteDataSource.isLeagueSuspendedError(e)) {
            await local.deleteLeagueBySyncId(leagueSyncId);
            await _removePendingLinkVisitSafe(leagueSyncId);
            continue;
          }
          if (e.response?.statusCode == 404) {
            await _removePendingLinkVisitSafe(leagueSyncId);
            continue;
          }
        }
      }

      return unit;
    });
  }

  bool _isLoggedInSafe() {
    try {
      return Auth().loggedIn;
    } catch (_) {
      return false;
    }
  }

  Future<Set<String>> _getPendingLinkVisitsSafe() async {
    try {
      return await Auth().getPendingLeagueLinkVisits();
    } catch (_) {
      return const <String>{};
    }
  }

  Future<void> _addPendingLinkVisitSafe(String leagueSyncId) async {
    try {
      await Auth().addPendingLeagueLinkVisit(leagueSyncId);
    } catch (_) {
      // ignore in unit tests without secure storage
    }
  }

  Future<void> _removePendingLinkVisitSafe(String leagueSyncId) async {
    try {
      await Auth().removePendingLeagueLinkVisit(leagueSyncId);
    } catch (_) {
      // ignore in unit tests without secure storage
    }
  }

  Stream<LeagueModel?> watchLeague({required String leagueSyncId}) {
    return local.watchLeague(leagueSyncId);
  }

  Future<Either<DioException, Unit>> addReport(ReportModel reportModel) async {
    try {
      final data = await remote.addReport(reportModel);
      return Right(data);
    } on DioException catch (error) {
      print('Error adding report: $error');
      return Left(error);
    }
  }

  Future<Either<DioException, NewsItemModel>> reportDetails({
    required int id,
  }) async {
    try {
      final remotes = await remote.reportDetails(id: id);
      return Right(remotes);
    } on DioException catch (e) {
      return Left(e);
    }
  }

  Future<Either<DioException, Unit>> orderLeagueInvitationsPlayer(
      String leagueSyncId) {
    return RepoGuard.run<Unit>(
      action: () =>
          remote.orderLeagueInvitationsPlayer(leagueSyncId: leagueSyncId),
    );
  }

  Future<Either<DioException, List<BannerModel>>> getLeagueBanners(
      String leagueSyncId) {
    return RepoGuard.run<List<BannerModel>>(
      action: () => remote.getLeagueBanners(leagueSyncId: leagueSyncId),
    );
  }

  /// مراقبة (watch) قواعد الدوري من اللوكال.
  Stream<List<LeagueRuleModel>> watchLeagueRules({
    required String leagueSyncId,
  }) {
    return local.watchLeagueRules(leagueSyncId: leagueSyncId);
  }

  /// جلب (refresh) قواعد الدوري من الريموت ثم upsert في اللوكال.
  ///
  /// - Offline-first: لو الجهاز أوفلاين يرجع `unit` بدون رمي خطأ.
  /// - [deleteMissing] لو true: يحذف من اللوكال أي قواعد ليست ضمن نتيجة الريموت.
  Future<Either<DioException, Unit>> refreshLeagueRules({
    required String leagueSyncId,
    bool deleteMissing = true,
  }) async {
    return RepoGuard.run<Unit>(
      action: () async {
        if (!await connectivity.isOnline()) return unit;

        final remoteRules = await remote.getLeagueRule(leagueSyncId);

        await local.upsertLeagueRulesFromRemote(
          leagueSyncId: leagueSyncId,
          rules: remoteRules,
          deleteMissing: deleteMissing,
        );

        await di.sl<SyncTrigger>().syncIfOnline();
        return unit;
      },
    );
  }

  /// جلب قيود تعديل الدوري:
  /// - يقرأ القيم من السيرفر عند الاتصال (لتضمين الدعوات المعلقة والقيود الآنية).
  /// - يسقط بسلاسة على القراءة المحلية من Drift عند الأوفلاين أو فشل الشبكة.
  Future<Either<DioException, LeagueEditConstraintsModel>>
      getLeagueEditConstraints({
    required String leagueSyncId,
  }) async {
    return RepoGuard.run<LeagueEditConstraintsModel>(
      action: () async {
        final localConstraints =
            await local.computeLocalEditConstraints(leagueSyncId);

        if (!await connectivity.isOnline()) {
          return localConstraints;
        }

        try {
          if (di.sl.isRegistered<SyncTrigger>()) {
            await di.sl<SyncTrigger>().syncIfOnline();
          }
          return await remote.getLeagueEditConstraints(
            leagueSyncId: leagueSyncId,
          );
        } on DioException catch (e) {
          if (LeagueRemoteDataSource.isLeagueSuspendedError(e)) {
            rethrow;
          }
          return localConstraints;
        }
      },
    );
  }

  /// تعديل بيانات وإعدادات الدوري (Online-First + Atomic Local Reconciliation):
  /// 1) يتأكد من وجود اتصال بالإنترنت لمنع تضارب الأعداد والسعة مع السيرفر.
  /// 2) يدفع أي عمليات معلقة في sync_queue أولاً (مثلاً دوري أُنشئ للتو).
  /// 3) يرسل التعديل للسيرفر ويطبق النتيجة ذرّياً على Drift (leagues + teams + categories).
  Future<Either<DioException, LeagueUpdateResponseModel>> updateLeagueDetails({
    required LeagueUpdateRequestModel request,
  }) async {
    return RepoGuard.run<LeagueUpdateResponseModel>(
      action: () async {
        if (!await connectivity.isOnline()) {
          throw DioException(
            requestOptions: RequestOptions(
              path: '/league-application/leagues/${request.leagueSyncId}/update',
            ),
            type: DioExceptionType.connectionError,
            message:
                'يتطلب تعديل بيانات الدوري اتصالاً بالإنترنت لضمان التزامن مع السيرفر',
          );
        }

        if (di.sl.isRegistered<SyncTrigger>()) {
          await di.sl<SyncTrigger>().syncIfOnline();
        }

        final response = await remote.updateLeagueDetails(request: request);
        await local.applyLeagueUpdateFromRemote(
          response: response,
          logoLocalPath: request.logoLocalPath,
        );
        return response;
      },
    );
  }
}
