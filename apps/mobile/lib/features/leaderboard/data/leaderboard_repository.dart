import '../../../core/network/api_client.dart';
import '../domain/leaderboard_models.dart';

abstract class LeaderboardRepository {
  Future<LeaderboardPage> fetchBoard({
    required LeaderboardBoardType board,
    int page = 1,
    int limit = 20,
  });
}

class HttpLeaderboardRepository implements LeaderboardRepository {
  HttpLeaderboardRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  @override
  Future<LeaderboardPage> fetchBoard({
    required LeaderboardBoardType board,
    int page = 1,
    int limit = 20,
  }) async {
    final path = board == LeaderboardBoardType.global
        ? '/leaderboards/global'
        : '/leaderboards/tic-tac-toe';
    final data = await _api.get(
      path,
      queryParameters: {'page': page, 'limit': limit},
    );

    final rawItems = (data['items'] as List<dynamic>? ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => LeaderboardEntry.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    final myEntryMap = data['myEntry'];
    final myEntry = myEntryMap is Map
        ? LeaderboardEntry.fromJson(Map<String, dynamic>.from(myEntryMap))
        : null;

    return LeaderboardPage(
      scopeNote:
          (data['scopeNote'] as String?) ??
          'Global ranking reflects Tic Tac Toe performance in V1.',
      items: rawItems,
      myEntry: myEntry,
      page: (data['page'] as num?)?.toInt() ?? page,
      limit: (data['limit'] as num?)?.toInt() ?? limit,
      total: (data['total'] as num?)?.toInt() ?? rawItems.length,
    );
  }
}
