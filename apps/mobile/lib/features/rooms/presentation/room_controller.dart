import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/routing/deep_link_parser.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/rooms_repository.dart';
import '../domain/room_models.dart';

final roomsRepositoryProvider = Provider<RoomsRepository>((ref) {
  return HttpRoomsRepository(apiClient: ref.watch(apiClientProvider));
});

@immutable
class RoomFlowState {
  const RoomFlowState({this.room, this.isLoading = false, this.errorMessage});

  final RoomState? room;
  final bool isLoading;
  final String? errorMessage;

  RoomFlowState copyWith({
    RoomState? room,
    bool clearRoom = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RoomFlowState(
      room: clearRoom ? null : (room ?? this.room),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class RoomController extends Notifier<RoomFlowState> {
  @override
  RoomFlowState build() => const RoomFlowState();

  Future<RoomState?> createRoom() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref.read(authControllerProvider.notifier).ensureRemoteSession();
      final room = await ref.read(roomsRepositoryProvider).createRoom();
      state = state.copyWith(room: room, isLoading: false, clearError: true);
      return room;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return null;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Could not create a room right now. Check your connection and try again.',
      );
      return null;
    }
  }

  Future<RoomState?> joinRoom(String rawCodeOrUri) async {
    final code = DeepLinkParser.extractRoomCode(rawCodeOrUri);
    if (code == null) {
      state = state.copyWith(
        errorMessage:
            "That room code doesn't look right. Check it and try again.",
      );
      return null;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref.read(authControllerProvider.notifier).ensureRemoteSession();
      final room = await ref.read(roomsRepositoryProvider).joinRoom(code);
      state = state.copyWith(room: room, isLoading: false, clearError: true);
      return room;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return null;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Could not join that room. Check your internet and try again.',
      );
      return null;
    }
  }

  Future<RoomState?> refreshRoom(String code) async {
    try {
      final room = await ref.read(roomsRepositoryProvider).getRoomByCode(code);
      state = state.copyWith(room: room, clearError: true);
      return room;
    } catch (_) {
      return state.room;
    }
  }

  Future<bool> cancelRoom() async {
    final room = state.room;
    if (room == null) return false;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref.read(roomsRepositoryProvider).cancelRoom(room.roomId);
      state = const RoomFlowState();
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not cancel the room right now.',
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearRoom() {
    state = const RoomFlowState();
  }
}

final roomControllerProvider = NotifierProvider<RoomController, RoomFlowState>(
  RoomController.new,
);
