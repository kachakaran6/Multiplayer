import 'package:flutter/foundation.dart';
import '../../../core/widgets/game_widgets.dart';
import '../../rooms/domain/room_models.dart';

enum MatchOutcome { none, xWin, oWin, draw }

@immutable
class TicTacToeMatch {
  const TicTacToeMatch({
    required this.matchId,
    required this.roomId,
    required this.gameKey,
    required this.rulesVersion,
    required this.isRanked,
    required this.players,
    required this.board,
    required this.nextTurn,
    required this.version,
    required this.isCompleted,
    required this.outcome,
    required this.winningLine,
    this.winner,
  });

  final String matchId;
  final String roomId;
  final String gameKey;
  final int rulesVersion;
  final bool isRanked;
  final List<RoomPlayer> players;
  final List<BoardMark> board;
  final BoardMark nextTurn;
  final int version;
  final bool isCompleted;
  final MatchOutcome outcome;
  final List<int> winningLine;
  final RoomPlayer? winner;

  RoomPlayer? playerForSeat(String seat) {
    for (final p in players) {
      if (p.seat == seat) return p;
    }
    return null;
  }

  BoardMark seatForActor(String actorId) {
    for (final p in players) {
      if (p.actorId == actorId) {
        return p.seat == 'O' ? BoardMark.o : BoardMark.x;
      }
    }
    return BoardMark.none;
  }

  factory TicTacToeMatch.fromJson(Map<String, dynamic> json) {
    final stateMap = Map<String, dynamic>.from(
      (json['state'] as Map?) ?? const {},
    );
    final rawBoard =
        (stateMap['board'] as List<dynamic>? ?? List.filled(9, ''));
    final board = List<BoardMark>.generate(9, (i) {
      final val = i < rawBoard.length ? rawBoard[i].toString() : '';
      return switch (val) {
        'X' => BoardMark.x,
        'O' => BoardMark.o,
        _ => BoardMark.none,
      };
    });

    final rawOutcome = stateMap['outcome']?.toString();
    final outcome = switch (rawOutcome) {
      'X_WIN' => MatchOutcome.xWin,
      'O_WIN' => MatchOutcome.oWin,
      'DRAW' => MatchOutcome.draw,
      _ => MatchOutcome.none,
    };

    final players = (json['players'] as List<dynamic>? ?? const [])
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => RoomPlayer.fromJson(Map<String, dynamic>.from(m)))
        .toList();

    final winnerMap = json['winner'] is Map
        ? RoomPlayer.fromJson(Map<String, dynamic>.from(json['winner'] as Map))
        : null;

    return TicTacToeMatch(
      matchId: json['matchId'] as String,
      roomId: json['roomId'] as String,
      gameKey: (json['gameKey'] as String?) ?? 'tic-tac-toe',
      rulesVersion: (json['rulesVersion'] as num?)?.toInt() ?? 1,
      isRanked: json['isRanked'] == true,
      players: players,
      board: board,
      nextTurn: stateMap['nextTurn'] == 'O' ? BoardMark.o : BoardMark.x,
      version: (stateMap['version'] as num?)?.toInt() ?? 0,
      isCompleted: stateMap['status'] == 'COMPLETED',
      outcome: outcome,
      winningLine: (stateMap['winningLine'] as List<dynamic>? ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      winner: winnerMap,
    );
  }
}

@immutable
class MoveRejection {
  const MoveRejection({required this.code, required this.message, this.match});

  final String code;
  final String message;
  final TicTacToeMatch? match;

  factory MoveRejection.fromJson(Map<String, dynamic> json) {
    return MoveRejection(
      code: (json['code'] as String?) ?? 'INVALID_MOVE',
      message: (json['message'] as String?) ?? 'Move was rejected.',
      match: json['match'] is Map
          ? TicTacToeMatch.fromJson(
              Map<String, dynamic>.from(json['match'] as Map),
            )
          : null,
    );
  }
}
