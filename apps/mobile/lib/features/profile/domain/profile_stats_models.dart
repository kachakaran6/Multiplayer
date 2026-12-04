import 'package:flutter/foundation.dart';

@immutable
class PlayerStats {
  const PlayerStats({
    required this.gameKey,
    required this.gamesPlayed,
    required this.wins,
    required this.losses,
    required this.draws,
    required this.winRate,
    required this.rating,
    required this.currentStreak,
    required this.bestStreak,
    required this.provisional,
  });

  final String gameKey;
  final int gamesPlayed;
  final int wins;
  final int losses;
  final int draws;
  final int winRate;
  final int rating;
  final int currentStreak;
  final int bestStreak;
  final bool provisional;

  factory PlayerStats.fromJson(Map<String, dynamic> json) {
    return PlayerStats(
      gameKey: (json['gameKey'] as String?) ?? 'tic-tac-toe',
      gamesPlayed: (json['gamesPlayed'] as num?)?.toInt() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      losses: (json['losses'] as num?)?.toInt() ?? 0,
      draws: (json['draws'] as num?)?.toInt() ?? 0,
      winRate: (json['winRate'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toInt() ?? 1000,
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      bestStreak: (json['bestStreak'] as num?)?.toInt() ?? 0,
      provisional: json['provisional'] == true,
    );
  }
}

@immutable
class MatchHistoryItem {
  const MatchHistoryItem({
    required this.matchId,
    required this.opponentName,
    required this.outcomeLabel,
    required this.isWin,
    required this.isDraw,
    required this.isRanked,
    required this.playedAt,
  });

  final String matchId;
  final String opponentName;
  final String outcomeLabel;
  final bool isWin;
  final bool isDraw;
  final bool isRanked;
  final DateTime playedAt;

  factory MatchHistoryItem.fromMatchJson(
    Map<String, dynamic> json,
    String currentUserId,
  ) {
    final players = (json['players'] as List<dynamic>? ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();

    String mySeat = 'X';
    String opponentName = 'Opponent';
    for (final p in players) {
      if (p['actorId'] == currentUserId) {
        mySeat = (p['seat'] as String?) ?? 'X';
      } else {
        opponentName = (p['displayName'] as String?) ?? 'Opponent';
      }
    }

    final stateMap = Map<String, dynamic>.from(
      (json['state'] as Map?) ?? const {},
    );
    final outcome = stateMap['outcome']?.toString();
    final isDraw = outcome == 'DRAW';
    final isWin =
        (outcome == 'X_WIN' && mySeat == 'X') ||
        (outcome == 'O_WIN' && mySeat == 'O');

    final outcomeLabel = isDraw ? 'Draw' : (isWin ? 'Won' : 'Lost');
    final completedAt =
        DateTime.tryParse((json['completedAt'] as String?) ?? '') ??
        DateTime.tryParse((json['startedAt'] as String?) ?? '') ??
        DateTime.now();

    return MatchHistoryItem(
      matchId: json['matchId'] as String,
      opponentName: opponentName,
      outcomeLabel: outcomeLabel,
      isWin: isWin,
      isDraw: isDraw,
      isRanked: json['isRanked'] == true,
      playedAt: completedAt,
    );
  }
}

@immutable
class MatchHistoryPage {
  const MatchHistoryPage({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
  });

  final List<MatchHistoryItem> items;
  final int page;
  final int limit;
  final int total;

  bool get hasMore => page * limit < total;
}
