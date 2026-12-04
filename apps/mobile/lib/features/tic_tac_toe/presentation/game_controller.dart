import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/realtime/realtime_game_client.dart';
import '../../../core/widgets/game_widgets.dart';
import '../../../core/widgets/player_widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../rooms/domain/room_models.dart';
import '../domain/game_models.dart';

final realtimeGameClientProvider = Provider<RealtimeGameClient>((ref) {
  final client = SocketIoGameClient();
  ref.onDispose(client.disconnect);
  return client;
});

@immutable
class GameFlowState {
  const GameFlowState({
    this.room,
    this.match,
    this.connectionStatus = ConnectionStatus.reconnecting,
    this.pendingCellIndex,
    this.opponentDisconnected = false,
    this.rematchRequestedByMe = false,
    this.rematchRequestedByOpponent = false,
    this.errorMessage,
    this.isLoading = false,
  });

  final RoomState? room;
  final TicTacToeMatch? match;
  final ConnectionStatus connectionStatus;
  final int? pendingCellIndex;
  final bool opponentDisconnected;
  final bool rematchRequestedByMe;
  final bool rematchRequestedByOpponent;
  final String? errorMessage;
  final bool isLoading;

  GameFlowState copyWith({
    RoomState? room,
    TicTacToeMatch? match,
    ConnectionStatus? connectionStatus,
    int? pendingCellIndex,
    bool clearPendingCell = false,
    bool? opponentDisconnected,
    bool? rematchRequestedByMe,
    bool? rematchRequestedByOpponent,
    String? errorMessage,
    bool clearError = false,
    bool? isLoading,
  }) {
    return GameFlowState(
      room: room ?? this.room,
      match: match ?? this.match,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      pendingCellIndex: clearPendingCell
          ? null
          : (pendingCellIndex ?? this.pendingCellIndex),
      opponentDisconnected: opponentDisconnected ?? this.opponentDisconnected,
      rematchRequestedByMe: rematchRequestedByMe ?? this.rematchRequestedByMe,
      rematchRequestedByOpponent:
          rematchRequestedByOpponent ?? this.rematchRequestedByOpponent,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class GameController extends Notifier<GameFlowState> {
  static const _uuid = Uuid();
  final List<StreamSubscription<dynamic>> _subs = [];
  bool _listenersBound = false;

  @override
  GameFlowState build() {
    ref.onDispose(_cancelSubscriptions);
    return const GameFlowState();
  }

  void _cancelSubscriptions() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    _listenersBound = false;
  }

  Future<void> enterRoom(String roomCode) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final client = ref.read(realtimeGameClientProvider);
    _bindClientStreams(client);

    try {
      final identity = await ref
          .read(authControllerProvider.notifier)
          .ensureRemoteSession();
      final token = identity.accessToken;
      if (token != null) {
        await client.connect(token);
      }

      final joined = await client.joinRoom(roomCode);
      if (!joined.ok) {
        state = state.copyWith(
          isLoading: false,
          connectionStatus: ConnectionStatus.offline,
          errorMessage: joined.error ?? 'Could not connect to match.',
        );
        return;
      }

      state = state.copyWith(
        room: joined.room,
        match: joined.match,
        connectionStatus: ConnectionStatus.connected,
        isLoading: false,
        clearPendingCell: true,
        clearError: true,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        connectionStatus: ConnectionStatus.offline,
        errorMessage:
            'Connection interrupted. Check your internet and try again.',
      );
    }
  }

  void _bindClientStreams(RealtimeGameClient client) {
    if (_listenersBound) return;
    _listenersBound = true;

    _subs.add(
      client.connectionStatusStream.listen((status) {
        state = state.copyWith(connectionStatus: status);
      }),
    );

    _subs.add(
      client.roomStateStream.listen((room) {
        state = state.copyWith(room: room);
      }),
    );

    _subs.add(
      client.matchStateStream.listen((match) {
        final previousMatchId = state.match?.matchId;
        final isNewMatch =
            previousMatchId != null && previousMatchId != match.matchId;
        state = state.copyWith(
          match: match,
          clearPendingCell: true,
          clearError: true,
          opponentDisconnected: false,
          rematchRequestedByMe: isNewMatch ? false : state.rematchRequestedByMe,
          rematchRequestedByOpponent: isNewMatch
              ? false
              : state.rematchRequestedByOpponent,
        );
      }),
    );

    _subs.add(
      client.moveRejectedStream.listen((rejection) {
        state = state.copyWith(
          match: rejection.match ?? state.match,
          clearPendingCell: true,
          errorMessage: rejection.message,
        );
      }),
    );

    _subs.add(
      client.rematchRequestedStream.listen((requesterId) {
        final myId = ref.read(authControllerProvider).identity.id;
        if (requesterId == myId) {
          state = state.copyWith(rematchRequestedByMe: true);
        } else {
          state = state.copyWith(rematchRequestedByOpponent: true);
        }
      }),
    );

    _subs.add(
      client.playerLeftStream.listen((playerId) {
        final myId = ref.read(authControllerProvider).identity.id;
        if (playerId != myId) {
          state = state.copyWith(opponentDisconnected: true);
        }
      }),
    );
  }

  Future<void> tapCell(int index) async {
    final match = state.match;
    if (match == null || match.isCompleted || state.pendingCellIndex != null) {
      return;
    }

    final myId = ref.read(authControllerProvider).identity.id;
    final myMark = match.seatForActor(myId);
    if (myMark == BoardMark.none || myMark != match.nextTurn) {
      return;
    }
    if (index < 0 || index > 8 || match.board[index] != BoardMark.none) {
      return;
    }

    state = state.copyWith(pendingCellIndex: index, clearError: true);

    final res = await ref
        .read(realtimeGameClientProvider)
        .submitMove(
          matchId: match.matchId,
          cellIndex: index,
          expectedMoveNumber: match.version,
          idempotencyKey: _uuid.v4(),
        );

    if (!res.ok) {
      state = state.copyWith(
        match: res.match ?? state.match,
        clearPendingCell: true,
        errorMessage: res.error,
      );
    } else {
      state = state.copyWith(
        match: res.match ?? state.match,
        clearPendingCell: true,
      );
    }
  }

  Future<void> requestRematch() async {
    final match = state.match;
    if (match == null || !match.isCompleted || state.rematchRequestedByMe) {
      return;
    }

    state = state.copyWith(rematchRequestedByMe: true, clearError: true);
    final res = await ref
        .read(realtimeGameClientProvider)
        .requestRematch(match.matchId);
    if (!res.ok) {
      state = state.copyWith(
        rematchRequestedByMe: false,
        errorMessage: res.error ?? 'Could not request rematch.',
      );
      return;
    }

    if (res.rematchStarted && res.match != null) {
      state = state.copyWith(
        match: res.match,
        rematchRequestedByMe: false,
        rematchRequestedByOpponent: false,
        clearPendingCell: true,
      );
    }
  }

  Future<void> leaveRoom() async {
    final roomId = state.room?.roomId ?? state.match?.roomId;
    if (roomId != null) {
      await ref.read(realtimeGameClientProvider).leaveRoom(roomId);
    }
    state = const GameFlowState();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final gameControllerProvider = NotifierProvider<GameController, GameFlowState>(
  GameController.new,
);
