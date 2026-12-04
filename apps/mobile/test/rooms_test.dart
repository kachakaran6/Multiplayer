import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/core/network/api_client.dart';
import 'package:playroom/core/routing/deep_link_parser.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:playroom/features/rooms/data/rooms_repository.dart';
import 'package:playroom/features/rooms/domain/room_models.dart';
import 'package:playroom/features/rooms/presentation/room_controller.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test.dart';

class FakeRoomsRepository implements RoomsRepository {
  RoomState? lastRoom;
  bool rejectJoin = false;

  @override
  Future<RoomState> createRoom({String gameKey = 'tic-tac-toe'}) async {
    lastRoom = RoomState(
      roomId: 'room-1',
      code: 'K7M2P9',
      gameKey: gameKey,
      status: RoomStatus.waiting,
      inviteUri: 'https://playroom.example.com/join/K7M2P9',
      customSchemeUri: 'playroom://join/K7M2P9',
      expiresAt: DateTime.now().add(const Duration(minutes: 30)),
      players: const [
        RoomPlayer(
          seat: 'X',
          actorId: 'guest-1',
          actorType: 'guest',
          displayName: 'Guest 1001',
        ),
      ],
    );
    return lastRoom!;
  }

  @override
  Future<RoomState> joinRoom(String codeOrUri) async {
    if (rejectJoin) {
      throw const ApiException(
        message: 'This room already has two players.',
        errorCode: 'ROOM_FULL',
        statusCode: 409,
      );
    }
    lastRoom = RoomState(
      roomId: 'room-1',
      code: codeOrUri,
      gameKey: 'tic-tac-toe',
      status: RoomStatus.active,
      inviteUri: 'https://playroom.example.com/join/$codeOrUri',
      customSchemeUri: 'playroom://join/$codeOrUri',
      expiresAt: DateTime.now().add(const Duration(minutes: 30)),
      activeMatchId: 'match-1',
      players: const [
        RoomPlayer(
          seat: 'X',
          actorId: 'host-1',
          actorType: 'guest',
          displayName: 'Host Player',
        ),
        RoomPlayer(
          seat: 'O',
          actorId: 'guest-1',
          actorType: 'guest',
          displayName: 'Guest 1001',
        ),
      ],
    );
    return lastRoom!;
  }

  @override
  Future<RoomState> getRoomByCode(String code) async => lastRoom!;

  @override
  Future<RoomState> cancelRoom(String roomId) async {
    lastRoom = RoomState(
      roomId: roomId,
      code: 'K7M2P9',
      gameKey: 'tic-tac-toe',
      status: RoomStatus.cancelled,
      inviteUri: 'https://playroom.example.com/join/K7M2P9',
      customSchemeUri: 'playroom://join/K7M2P9',
      expiresAt: DateTime.now(),
      players: const [],
    );
    return lastRoom!;
  }
}

void main() {
  test(
    'DeepLinkParser extracts codes from raw codes, HTTPS links, and custom schemes',
    () {
      expect(DeepLinkParser.extractRoomCode('k7m2p9'), 'K7M2P9');
      expect(
        DeepLinkParser.extractRoomCode(
          'https://playroom.example.com/join/k7m2p9',
        ),
        'K7M2P9',
      );
      expect(
        DeepLinkParser.extractRoomCode('playroom://join/K7M2P9'),
        'K7M2P9',
      );
      expect(DeepLinkParser.extractRoomCode('abc'), isNull);
    },
  );

  testWidgets(
    'Create room navigates to Waiting Room with QR and code, and can cancel',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeRooms = FakeRoomsRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            roomsRepositoryProvider.overrideWithValue(fakeRooms),
          ],
          child: const PlayroomApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Play Tic Tac Toe'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Waiting room'), findsOneWidget);
      expect(find.text('K7M2P9'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Waiting for your opponent'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Waiting for your opponent'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Cancel room'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Cancel room'));
      await tester.pumpAndSettle();

      expect(find.text('Play Tic Tac Toe'), findsOneWidget);
    },
  );

  testWidgets(
    'Join with code sheet validates code and surfaces full room errors',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeRooms = FakeRoomsRepository()..rejectJoin = true;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
            authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
            roomsRepositoryProvider.overrideWithValue(fakeRooms),
          ],
          child: const PlayroomApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Join with code'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'AB');
      await tester.tap(find.text('Join room'));
      await tester.pumpAndSettle();
      expect(
        find.text("That room code doesn't look right. Check it and try again."),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'K7M2P9');
      await tester.tap(find.text('Join room'));
      await tester.pumpAndSettle();
      expect(find.text('This room already has two players.'), findsOneWidget);
    },
  );
}
