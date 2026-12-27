import '../../../group/data/model/model.dart';
import '../model/match_model.dart';

class MatchService {
  const MatchService();

  /// يحسب عدد جولات دور المجموعات أو دوري النقاط بناءً على عدد الفرق.
  /// - إذا كان عدد الفرق أقل من 2 => 0
  /// - للدور الواحد: زوجي => teamCount - 1، فردي => teamCount
  /// - للذهاب والإياب: ضعف عدد جولات الدور الواحد
  int calculateRoundsCount(int teamCount, {bool homeAway = false}) {
    if (teamCount < 2) return 0;
    final singleLegRounds = teamCount.isEven ? teamCount - 1 : teamCount;
    return homeAway ? singleLegRounds * 2 : singleLegRounds;
  }

  /// يستخرج رقم الجولة من اسمها (مثلاً: 'Group A - Round 3' => 3).
  int? extractRoundNumber(String roundName) {
    final match = RegExp(r'(\d+)$').firstMatch(roundName.trim());
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  /// يبني مباريات كل جولة بشكل مجمّع (Circle Method / Berger Pairing) لمجموعة واحدة.
  ///
  /// يضمن رياضياً:
  /// - كل فريق يواجه كل فريق آخر مرة واحدة في الدور الواحد (أو مرتين في الذهاب والإياب)
  /// - لا يلعب أي فريق مباراتين في نفس الجولة أبداً
  /// - في العدد الفردي: يرتاح فريق مختلف (BYE) في كل جولة مرة واحدة بالضبط طوال الدور
  /// - توازن عادل لتوزيع المستضيف/الضيف (Home/Away) عبر الجولات
  List<List<MatchModel>> buildGroupMatchesByRound({
    required String leagueSyncId,
    required GroupModel group,
    required List<String> teamIds,
    bool homeAway = false,
  }) {
    if (teamIds.length < 2) return const [];

    final teams = List<String>.from(teamIds);

    const bye = '__BYE__';
    if (teams.length.isOdd) {
      teams.add(bye);
    }

    final n = teams.length; // زوجي دائماً بعد إضافة BYE عند الحاجة
    final singleLegRounds = n - 1;
    final matchesPerRound = n ~/ 2;

    final pivot = teams.first;
    var rot = teams.sublist(1);

    final firstLeg = <List<MatchModel>>[];

    for (var round = 0; round < singleLegRounds; round++) {
      final current = <String>[pivot, ...rot];
      final roundMatches = <MatchModel>[];

      for (var i = 0; i < matchesPerRound; i++) {
        final a = current[i];
        final b = current[n - 1 - i];

        if (a == bye || b == bye) continue;

        // توازن Home/Away بقاعدة Berger
        final swap = (i == 0) ? round.isOdd : (round + i).isOdd;
        final home = swap ? b : a;
        final away = swap ? a : b;

        roundMatches.add(
          MatchModel(
            leagueSyncId: leagueSyncId,
            homeTeamSyncId: home,
            awayTeamSyncId: away,
            matchDate: DateTime.now(),
            status: 'unscheduled',
          ),
        );
      }

      firstLeg.add(roundMatches);

      // تدوير القائمة عدا الـ pivot: آخر عنصر ينتقل للبداية
      rot = <String>[rot.last, ...rot.sublist(0, rot.length - 1)];
    }

    if (!homeAway) {
      return firstLeg;
    }

    // في حالة الذهاب والإياب مستقبلاً: جولات الإياب منفصلة بالكامل عن جولات الذهاب
    final secondLeg = firstLeg
        .map(
          (roundMatches) => roundMatches
              .map(
                (m) => MatchModel(
                  leagueSyncId: leagueSyncId,
                  homeTeamSyncId: m.awayTeamSyncId,
                  awayTeamSyncId: m.homeTeamSyncId,
                  matchDate: (m.matchDate ?? DateTime.now())
                      .add(const Duration(days: 7)),
                  status: 'unscheduled',
                ),
              )
              .toList(),
        )
        .toList();

    return [...firstLeg, ...secondLeg];
  }

  /// واجهة متوافقة مع الكود القديم: تعيد جميع المباريات كقائمة مسطحة مرتبة بالجولات.
  List<MatchModel> buildGroupMatches({
    required String leagueSyncId,
    required GroupModel group,
    required List<String> teamIds,
    bool homeAway = false,
  }) {
    return buildGroupMatchesByRound(
      leagueSyncId: leagueSyncId,
      group: group,
      teamIds: teamIds,
      homeAway: homeAway,
    ).expand((roundMatches) => roundMatches).toList();
  }
}