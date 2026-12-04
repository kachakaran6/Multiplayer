import '../../../core/network/api_client.dart';
import '../domain/profile_stats_models.dart';

abstract class ProfileStatsRepository {
  Future<PlayerStats> getTicTacToeStats();
  Future<MatchHistoryPage> getMatchHistory({
    required String currentUserId,
    int page = 1,
    int limit = 15,
  });
}

class HttpProfileStatsRepository implements ProfileStatsRepository {
  HttpProfileStatsRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  @override
  Future<PlayerStats> getTicTacToeStats() async {
    final data = await _api.get('/games/tic-tac-toe/stats');
    return PlayerStats.fromJson(data);
  }

  @override
  Future<MatchHistoryPage> getMatchHistory({
    required String currentUserId,
    int page = 1,
    int limit = 15,
  }) async {
    final data = await _api.get(
      '/matches',
      queryParameters: {'page': page, 'limit': limit},
    );

    final rawItems = (data['items'] as List<dynamic>? ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (m) => MatchHistoryItem.fromMatchJson(
            Map<String, dynamic>.from(m),
            currentUserId,
          ),
        )
        .toList();

    return MatchHistoryPage(
      items: rawItems,
      page: (data['page'] as num?)?.toInt() ?? page,
      limit: (data['limit'] as num?)?.toInt() ?? limit,
      total: (data['total'] as num?)?.toInt() ?? rawItems.length,
    );
  }
}
