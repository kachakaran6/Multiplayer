import 'package:flutter/foundation.dart';

enum LeaderboardBoardType { global, ticTacToe }

@immutable
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.displayName,
    required this.avatarKey,
    required this.rating,
    required this.gamesPlayed,
    required this.wins,
    required this.losses,
    required this.draws,
    required this.provisional,
    required this.isCurrentUser,
  });

  final int rank;
  final String userId;
  final String displayName;
  final String avatarKey;
  final int rating;
  final int gamesPlayed;
  final int wins;
  final int losses;
  final int draws;
  final bool provisional;
  final bool isCurrentUser;

  String get recordText => '${wins}W • ${losses}L • ${draws}D';

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      userId: json['userId'] as String,
      displayName: (json['displayName'] as String?) ?? 'Player',
      avatarKey: (json['avatarKey'] as String?) ?? 'default',
      rating: (json['rating'] as num?)?.toInt() ?? 1000,
      gamesPlayed: (json['gamesPlayed'] as num?)?.toInt() ?? 0,
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      losses: (json['losses'] as num?)?.toInt() ?? 0,
      draws: (json['draws'] as num?)?.toInt() ?? 0,
      provisional: json['provisional'] == true,
      isCurrentUser: json['isCurrentUser'] == true,
    );
  }
}

@immutable
class LeaderboardPage {
  const LeaderboardPage({
    required this.scopeNote,
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    this.myEntry,
  });

  final String scopeNote;
  final List<LeaderboardEntry> items;
  final LeaderboardEntry? myEntry;
  final int page;
  final int limit;
  final int total;

  bool get hasMore => page * limit < total;
}
