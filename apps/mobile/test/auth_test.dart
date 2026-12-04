import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playroom/app/app.dart';
import 'package:playroom/core/network/api_client.dart';
import 'package:playroom/core/storage/secure_token_storage.dart';
import 'package:playroom/core/theme/theme_controller.dart';
import 'package:playroom/features/auth/data/auth_repository.dart';
import 'package:playroom/features/auth/domain/auth_models.dart';
import 'package:playroom/features/auth/presentation/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuthRepository implements AuthRepository {
  SessionIdentity _current = const SessionIdentity(
    actorType: SessionActorType.guest,
    id: 'guest-1',
    displayName: 'Guest 1001',
    accessToken: 'guest-jwt',
  );
  bool rejectNextOtp = false;

  @override
  Future<SessionIdentity?> restoreSavedSession() async => _current;

  @override
  Future<SessionIdentity> createGuestSession({String? displayName}) async {
    _current = SessionIdentity(
      actorType: SessionActorType.guest,
      id: 'guest-1',
      displayName: displayName ?? 'Guest 1001',
      accessToken: 'guest-jwt',
    );
    return _current;
  }

  @override
  Future<OtpRequestResult> requestOtp(String email) async {
    return OtpRequestResult(
      email: email.trim().toLowerCase(),
      message: 'Code sent',
      expiresInSeconds: 300,
      resendAfterSeconds: 60,
    );
  }

  @override
  Future<SessionIdentity> verifyOtp({
    required String email,
    required String code,
  }) async {
    if (rejectNextOtp || code != '123456') {
      throw const ApiException(
        message: "That code isn't correct. Try again.",
        errorCode: 'OTP_MISMATCH',
        statusCode: 400,
      );
    }
    _current = SessionIdentity(
      actorType: SessionActorType.user,
      id: 'user-1',
      displayName: 'Samira',
      email: email,
      accessToken: 'user-jwt',
      refreshToken: 'refresh-jwt',
    );
    return _current;
  }

  @override
  Future<SessionIdentity> updateProfile({
    String? displayName,
    String? avatarKey,
  }) async {
    _current = _current.copyWith(
      displayName: displayName ?? _current.displayName,
    );
    return _current;
  }

  @override
  Future<void> logout() async {
    _current = const SessionIdentity(
      actorType: SessionActorType.guest,
      id: 'guest-2',
      displayName: 'Guest Player',
      accessToken: 'guest-jwt-2',
    );
  }
}

void main() {
  testWidgets('Guest can use home and complete email OTP sign-in and logout', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeRepo = FakeAuthRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
          authRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const PlayroomApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Guest 1001'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    // Invalid email validation
    await tester.enterText(find.byType(TextField), 'not-an-email');
    await tester.tap(find.text('Send verification code'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    // Valid email -> navigates to OTP verify screen
    await tester.enterText(find.byType(TextField), 'samira@example.com');
    await tester.tap(find.text('Send verification code'));
    await tester.pumpAndSettle();
    expect(find.text('Check your inbox'), findsOneWidget);

    // Incorrect OTP displays server-safe error
    await tester.enterText(find.byType(TextField), '000000');
    await tester.pumpAndSettle();
    expect(find.text("That code isn't correct. Try again."), findsOneWidget);

    // Correct OTP verifies and navigates to Profile
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    expect(find.text('Samira'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);

    // Sign out returns to Guest
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();
    expect(find.text('Guest'), findsOneWidget);
  });
}
