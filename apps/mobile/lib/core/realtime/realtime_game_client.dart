import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';
import '../widgets/player_widgets.dart';
import '../../features/rooms/domain/room_models.dart';
import '../../features/tic_tac_toe/domain/game_models.dart';

abstract class RealtimeGameClient {
  Stream<ConnectionStatus> get connectionStatusStream;
  Stream<RoomState> get roomStateStream;
  Stream<TicTacToeMatch> get matchStateStream;
  Stream<MoveRejection> get moveRejectedStream;
  Stream<String> get rematchRequestedStream;
  Stream<String> get playerLeftStream;

  Future<void> connect(String accessToken);
  Future<({bool ok, String? error, RoomState? room, TicTacToeMatch? match})>
  joinRoom(String roomCode);
  Future<({bool ok, String? error, TicTacToeMatch? match})> submitMove({
    required String matchId,
    required int cellIndex,
    required int expectedMoveNumber,
    required String idempotencyKey,
  });
  Future<({bool ok, bool rematchStarted, String? error, TicTacToeMatch? match})>
  requestRematch(String matchId);
  Future<void> leaveRoom(String roomId);
  void disconnect();
}

class SocketIoGameClient implements RealtimeGameClient {
  io.Socket? _socket;
  String? _activeToken;
  String? _activeRoomCode;

  final _connCtrl = StreamController<ConnectionStatus>.broadcast();
  final _roomCtrl = StreamController<RoomState>.broadcast();
  final _matchCtrl = StreamController<TicTacToeMatch>.broadcast();
  final _rejectCtrl = StreamController<MoveRejection>.broadcast();
  final _rematchCtrl = StreamController<String>.broadcast();
  final _leftCtrl = StreamController<String>.broadcast();

  @override
  Stream<ConnectionStatus> get connectionStatusStream => _connCtrl.stream;
  @override
  Stream<RoomState> get roomStateStream => _roomCtrl.stream;
  @override
  Stream<TicTacToeMatch> get matchStateStream => _matchCtrl.stream;
  @override
  Stream<MoveRejection> get moveRejectedStream => _rejectCtrl.stream;
  @override
  Stream<String> get rematchRequestedStream => _rematchCtrl.stream;
  @override
  Stream<String> get playerLeftStream => _leftCtrl.stream;

  @override
  Future<void> connect(String accessToken) async {
    if (_socket != null && _activeToken == accessToken && _socket!.connected) {
      return;
    }

    disconnect();
    _activeToken = accessToken;

    final socket = io.io(
      AppConfig.apiBaseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': accessToken})
          .enableReconnection()
          .setReconnectionDelay(800)
          .setReconnectionDelayMax(6000)
          .setRandomizationFactor(0.3)
          .disableAutoConnect()
          .build(),
    );

    _bindListeners(socket);
    _socket = socket;

    final completer = Completer<void>();
    socket.once('connect', (_) {
      _connCtrl.add(ConnectionStatus.connected);
      if (!completer.isCompleted) completer.complete();
    });
    socket.once('connect_error', (err) {
      _connCtrl.add(ConnectionStatus.offline);
      if (!completer.isCompleted) completer.complete();
    });

    socket.connect();
    await completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () {},
    );
  }

  void _bindListeners(io.Socket socket) {
    socket.on('connect', (_) {
      _connCtrl.add(ConnectionStatus.connected);
      final roomCode = _activeRoomCode;
      if (roomCode != null) {
        joinRoom(roomCode);
      }
    });

    socket.on('disconnect', (_) {
      _connCtrl.add(ConnectionStatus.reconnecting);
    });

    socket.on('reconnect_attempt', (_) {
      _connCtrl.add(ConnectionStatus.reconnecting);
    });

    socket.on('reconnect_failed', (_) {
      _connCtrl.add(ConnectionStatus.offline);
    });

    socket.on('room:state', (data) {
      if (data is Map) {
        _roomCtrl.add(RoomState.fromJson(Map<String, dynamic>.from(data)));
      }
    });

    socket.on('room:player_joined', (data) {
      if (_activeRoomCode != null) {
        joinRoom(_activeRoomCode!);
      }
    });

    socket.on('room:player_left', (data) {
      if (data is Map && data['playerId'] != null) {
        _leftCtrl.add(data['playerId'].toString());
      }
    });

    socket.on('game:started', (data) {
      if (data is Map) {
        _matchCtrl.add(
          TicTacToeMatch.fromJson(Map<String, dynamic>.from(data)),
        );
      }
    });

    socket.on('game:state', (data) {
      if (data is Map) {
        _matchCtrl.add(
          TicTacToeMatch.fromJson(Map<String, dynamic>.from(data)),
        );
      }
    });

    socket.on('game:completed', (data) {
      if (data is Map && data['finalState'] is Map) {
        _matchCtrl.add(
          TicTacToeMatch.fromJson(
            Map<String, dynamic>.from(data['finalState'] as Map),
          ),
        );
      }
    });

    socket.on('game:move_rejected', (data) {
      if (data is Map) {
        _rejectCtrl.add(
          MoveRejection.fromJson(Map<String, dynamic>.from(data)),
        );
      }
    });

    socket.on('game:rematch_requested', (data) {
      if (data is Map && data['requestedBy'] is Map) {
        final requester = data['requestedBy'] as Map;
        _rematchCtrl.add((requester['actorId'] ?? '').toString());
      }
    });

    socket.on('game:rematch_started', (data) {
      if (data is Map) {
        _matchCtrl.add(
          TicTacToeMatch.fromJson(Map<String, dynamic>.from(data)),
        );
      }
    });
  }

  @override
  Future<({bool ok, String? error, RoomState? room, TicTacToeMatch? match})>
  joinRoom(String roomCode) async {
    _activeRoomCode = roomCode;
    final socket = _socket;
    if (socket == null) {
      return (ok: false, error: 'Not connected.', room: null, match: null);
    }

    final ack = await _emitWithAck(socket, 'room:join', {'roomCode': roomCode});
    if (ack['ok'] == true) {
      final room = ack['room'] is Map
          ? RoomState.fromJson(Map<String, dynamic>.from(ack['room'] as Map))
          : null;
      final match = ack['match'] is Map
          ? TicTacToeMatch.fromJson(
              Map<String, dynamic>.from(ack['match'] as Map),
            )
          : null;
      if (room != null) _roomCtrl.add(room);
      if (match != null) _matchCtrl.add(match);
      return (ok: true, error: null, room: room, match: match);
    }
    return (
      ok: false,
      error: ack['message']?.toString() ?? 'Could not join room.',
      room: null,
      match: null,
    );
  }

  @override
  Future<({bool ok, String? error, TicTacToeMatch? match})> submitMove({
    required String matchId,
    required int cellIndex,
    required int expectedMoveNumber,
    required String idempotencyKey,
  }) async {
    final socket = _socket;
    if (socket == null || !socket.connected) {
      return (
        ok: false,
        error: 'Connection interrupted. Reconnecting…',
        match: null,
      );
    }

    final ack = await _emitWithAck(socket, 'game:move', {
      'matchId': matchId,
      'cellIndex': cellIndex,
      'expectedMoveNumber': expectedMoveNumber,
      'idempotencyKey': idempotencyKey,
    });

    final match = ack['match'] is Map
        ? TicTacToeMatch.fromJson(
            Map<String, dynamic>.from(ack['match'] as Map),
          )
        : null;
    if (match != null) _matchCtrl.add(match);

    return (
      ok: ack['ok'] == true,
      error: ack['message']?.toString(),
      match: match,
    );
  }

  @override
  Future<({bool ok, bool rematchStarted, String? error, TicTacToeMatch? match})>
  requestRematch(String matchId) async {
    final socket = _socket;
    if (socket == null || !socket.connected) {
      return (
        ok: false,
        rematchStarted: false,
        error: 'Connection interrupted. Reconnecting…',
        match: null,
      );
    }

    final ack = await _emitWithAck(socket, 'game:rematch:request', {
      'matchId': matchId,
    });
    final match = ack['match'] is Map
        ? TicTacToeMatch.fromJson(
            Map<String, dynamic>.from(ack['match'] as Map),
          )
        : null;
    if (match != null) _matchCtrl.add(match);

    return (
      ok: ack['ok'] == true,
      rematchStarted: ack['rematchStarted'] == true,
      error: ack['message']?.toString(),
      match: match,
    );
  }

  @override
  Future<void> leaveRoom(String roomId) async {
    _activeRoomCode = null;
    final socket = _socket;
    if (socket != null && socket.connected) {
      await _emitWithAck(socket, 'game:leave', {'roomId': roomId});
    }
  }

  @override
  void disconnect() {
    _activeRoomCode = null;
    final socket = _socket;
    if (socket != null) {
      socket.clearListeners();
      socket.disconnect();
      socket.dispose();
      _socket = null;
    }
  }

  Future<Map<String, dynamic>> _emitWithAck(
    io.Socket socket,
    String event,
    Map<String, dynamic> payload,
  ) async {
    final completer = Completer<Map<String, dynamic>>();
    socket.emitWithAck(
      event,
      payload,
      ack: (dynamic data) {
        if (!completer.isCompleted) {
          if (data is Map) {
            completer.complete(Map<String, dynamic>.from(data));
          } else {
            completer.complete({
              'ok': false,
              'message': 'Unexpected response.',
            });
          }
        }
      },
    );
    return completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () => {
        'ok': false,
        'code': 'TIMEOUT',
        'message': 'Request timed out. Check your connection and try again.',
      },
    );
  }
}
