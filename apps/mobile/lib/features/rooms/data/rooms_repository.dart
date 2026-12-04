import '../../../core/network/api_client.dart';
import '../domain/room_models.dart';

abstract class RoomsRepository {
  Future<RoomState> createRoom({String gameKey = 'tic-tac-toe'});
  Future<RoomState> joinRoom(String codeOrUri);
  Future<RoomState> getRoomByCode(String code);
  Future<RoomState> cancelRoom(String roomId);
}

class HttpRoomsRepository implements RoomsRepository {
  HttpRoomsRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  @override
  Future<RoomState> createRoom({String gameKey = 'tic-tac-toe'}) async {
    final data = await _api.post('/rooms', data: {'gameKey': gameKey});
    return RoomState.fromJson(data);
  }

  @override
  Future<RoomState> joinRoom(String codeOrUri) async {
    final data = await _api.post('/rooms/join', data: {'code': codeOrUri});
    return RoomState.fromJson(data);
  }

  @override
  Future<RoomState> getRoomByCode(String code) async {
    final data = await _api.get('/rooms/${code.trim().toUpperCase()}');
    return RoomState.fromJson(data);
  }

  @override
  Future<RoomState> cancelRoom(String roomId) async {
    final data = await _api.post('/rooms/$roomId/cancel');
    return RoomState.fromJson(data);
  }
}
