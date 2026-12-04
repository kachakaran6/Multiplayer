import 'package:flutter/foundation.dart';

enum RoomStatus { waiting, active, completed, cancelled, expired }

@immutable
class RoomPlayer {
  const RoomPlayer({
    required this.seat,
    required this.actorId,
    required this.actorType,
    required this.displayName,
    this.avatarKey = 'default',
  });

  final String seat; // 'X' | 'O'
  final String actorId;
  final String actorType; // 'user' | 'guest'
  final String displayName;
  final String avatarKey;

  bool get isGuest => actorType == 'guest';

  factory RoomPlayer.fromJson(Map<String, dynamic> json) {
    return RoomPlayer(
      seat: (json['seat'] as String?) ?? 'X',
      actorId: json['actorId'] as String,
      actorType: (json['actorType'] as String?) ?? 'guest',
      displayName: (json['displayName'] as String?) ?? 'Player',
      avatarKey: (json['avatarKey'] as String?) ?? 'default',
    );
  }
}

@immutable
class RoomState {
  const RoomState({
    required this.roomId,
    required this.code,
    required this.gameKey,
    required this.status,
    required this.inviteUri,
    required this.customSchemeUri,
    required this.expiresAt,
    required this.players,
    this.activeMatchId,
  });

  final String roomId;
  final String code;
  final String gameKey;
  final RoomStatus status;
  final String inviteUri;
  final String customSchemeUri;
  final DateTime expiresAt;
  final List<RoomPlayer> players;
  final String? activeMatchId;

  RoomPlayer? playerForSeat(String seat) {
    for (final p in players) {
      if (p.seat == seat) return p;
    }
    return null;
  }

  factory RoomState.fromJson(Map<String, dynamic> json) {
    final rawStatus = ((json['status'] as String?) ?? 'WAITING').toUpperCase();
    final status = switch (rawStatus) {
      'ACTIVE' => RoomStatus.active,
      'COMPLETED' => RoomStatus.completed,
      'CANCELLED' => RoomStatus.cancelled,
      'EXPIRED' => RoomStatus.expired,
      _ => RoomStatus.waiting,
    };

    final rawPlayers = (json['players'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(RoomPlayer.fromJson)
        .toList();

    return RoomState(
      roomId: json['roomId'] as String,
      code: json['code'] as String,
      gameKey: (json['gameKey'] as String?) ?? 'tic-tac-toe',
      status: status,
      inviteUri: (json['inviteUri'] as String?) ?? '',
      customSchemeUri: (json['customSchemeUri'] as String?) ?? '',
      expiresAt:
          DateTime.tryParse((json['expiresAt'] as String?) ?? '') ??
          DateTime.now().add(const Duration(minutes: 30)),
      players: rawPlayers,
      activeMatchId: json['activeMatchId'] as String?,
    );
  }
}
