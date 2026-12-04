import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_token_storage.dart';
import '../domain/auth_models.dart';

abstract class AuthRepository {
  Future<SessionIdentity?> restoreSavedSession();
  Future<SessionIdentity> createGuestSession({String? displayName});
  Future<OtpRequestResult> requestOtp(String email);
  Future<SessionIdentity> verifyOtp({
    required String email,
    required String code,
  });
  Future<SessionIdentity> updateProfile({
    String? displayName,
    String? avatarKey,
  });
  Future<void> logout();
}

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  }) : _api = apiClient,
       _storage = tokenStorage;

  final ApiClient _api;
  final TokenStorage _storage;

  @override
  Future<SessionIdentity?> restoreSavedSession() async {
    final stored = await _storage.read();
    if (!stored.hasAccessToken || stored.actorId == null) {
      return null;
    }

    try {
      final me = await _api.get('/me');
      final actorType = me['actorType'] == 'user'
          ? SessionActorType.user
          : SessionActorType.guest;
      final identity = SessionIdentity(
        actorType: actorType,
        id: me['id'] as String,
        displayName: me['displayName'] as String,
        avatarKey: (me['avatarKey'] as String?) ?? 'default',
        email: me['email'] as String?,
        accessToken: stored.accessToken,
        refreshToken: stored.refreshToken,
      );
      await _persist(identity);
      return identity;
    } catch (_) {
      if (stored.actorType == 'user') {
        await _storage.clear();
        return null;
      }
      return SessionIdentity(
        actorType: SessionActorType.guest,
        id: stored.actorId!,
        displayName: stored.displayName ?? 'Guest Player',
        accessToken: stored.accessToken,
      );
    }
  }

  @override
  Future<SessionIdentity> createGuestSession({String? displayName}) async {
    final data = await _api.post(
      '/guest/session',
      data: displayName == null
          ? <String, dynamic>{}
          : {'displayName': displayName},
      skipAuth: true,
    );

    final identity = SessionIdentity(
      actorType: SessionActorType.guest,
      id: data['id'] as String,
      displayName: data['displayName'] as String,
      avatarKey: (data['avatarKey'] as String?) ?? 'guest',
      accessToken: data['accessToken'] as String?,
    );
    await _persist(identity);
    return identity;
  }

  @override
  Future<OtpRequestResult> requestOtp(String email) async {
    final normalized = email.trim().toLowerCase();
    final data = await _api.post(
      '/auth/otp/request',
      data: {'email': normalized},
      skipAuth: true,
    );
    return OtpRequestResult(
      email: normalized,
      message: data['message'] as String? ?? 'Verification code sent.',
      expiresInSeconds: (data['expiresInSeconds'] as num?)?.toInt() ?? 300,
      resendAfterSeconds: (data['resendAfterSeconds'] as num?)?.toInt() ?? 60,
    );
  }

  @override
  Future<SessionIdentity> verifyOtp({
    required String email,
    required String code,
  }) async {
    final data = await _api.post(
      '/auth/otp/verify',
      data: {'email': email.trim().toLowerCase(), 'code': code.trim()},
      skipAuth: true,
    );
    final user = data['user'] as Map<String, dynamic>;
    final identity = SessionIdentity(
      actorType: SessionActorType.user,
      id: user['id'] as String,
      displayName: user['displayName'] as String,
      avatarKey: (user['avatarKey'] as String?) ?? 'default',
      email: user['email'] as String?,
      accessToken: data['accessToken'] as String?,
      refreshToken: data['refreshToken'] as String?,
    );
    await _persist(identity);
    return identity;
  }

  @override
  Future<SessionIdentity> updateProfile({
    String? displayName,
    String? avatarKey,
  }) async {
    final body = <String, dynamic>{};
    if (displayName != null) body['displayName'] = displayName.trim();
    if (avatarKey != null) body['avatarKey'] = avatarKey.trim();

    final data = await _api.patch('/me', data: body);
    final stored = await _storage.read();
    final actorType = data['actorType'] == 'user'
        ? SessionActorType.user
        : SessionActorType.guest;

    final identity = SessionIdentity(
      actorType: actorType,
      id: data['id'] as String,
      displayName: data['displayName'] as String,
      avatarKey: (data['avatarKey'] as String?) ?? 'default',
      email: data['email'] as String?,
      accessToken: stored.accessToken,
      refreshToken: stored.refreshToken,
    );
    await _persist(identity);
    return identity;
  }

  @override
  Future<void> logout() async {
    final stored = await _storage.read();
    if (stored.refreshToken != null && stored.refreshToken!.isNotEmpty) {
      try {
        await _api.post(
          '/auth/logout',
          data: {'refreshToken': stored.refreshToken},
          skipAuth: true,
        );
      } catch (_) {
        // Always clear local credentials even if network fails.
      }
    }
    await _storage.clear();
  }

  Future<void> _persist(SessionIdentity identity) {
    return _storage.write(
      StoredSessionTokens(
        accessToken: identity.accessToken,
        refreshToken: identity.refreshToken,
        actorType: identity.isRegistered ? 'user' : 'guest',
        actorId: identity.id,
        displayName: identity.displayName,
        email: identity.email,
      ),
    );
  }
}
