import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StoredSessionTokens {
  const StoredSessionTokens({
    this.accessToken,
    this.refreshToken,
    this.actorType,
    this.actorId,
    this.displayName,
    this.email,
  });

  final String? accessToken;
  final String? refreshToken;
  final String? actorType;
  final String? actorId;
  final String? displayName;
  final String? email;

  bool get hasAccessToken => accessToken != null && accessToken!.isNotEmpty;
}

abstract class TokenStorage {
  Future<StoredSessionTokens> read();
  Future<void> write(StoredSessionTokens tokens);
  Future<void> clear();
}

class FlutterSecureTokenStorage implements TokenStorage {
  FlutterSecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _kAccess = 'playroom.access_token';
  static const _kRefresh = 'playroom.refresh_token';
  static const _kActorType = 'playroom.actor_type';
  static const _kActorId = 'playroom.actor_id';
  static const _kDisplayName = 'playroom.display_name';
  static const _kEmail = 'playroom.email';

  @override
  Future<StoredSessionTokens> read() async {
    final values = await Future.wait([
      _storage.read(key: _kAccess),
      _storage.read(key: _kRefresh),
      _storage.read(key: _kActorType),
      _storage.read(key: _kActorId),
      _storage.read(key: _kDisplayName),
      _storage.read(key: _kEmail),
    ]);
    return StoredSessionTokens(
      accessToken: values[0],
      refreshToken: values[1],
      actorType: values[2],
      actorId: values[3],
      displayName: values[4],
      email: values[5],
    );
  }

  @override
  Future<void> write(StoredSessionTokens tokens) async {
    await Future.wait([
      _writeOrDelete(_kAccess, tokens.accessToken),
      _writeOrDelete(_kRefresh, tokens.refreshToken),
      _writeOrDelete(_kActorType, tokens.actorType),
      _writeOrDelete(_kActorId, tokens.actorId),
      _writeOrDelete(_kDisplayName, tokens.displayName),
      _writeOrDelete(_kEmail, tokens.email),
    ]);
  }

  Future<void> _writeOrDelete(String key, String? value) async {
    if (value == null || value.isEmpty) {
      await _storage.delete(key: key);
    } else {
      await _storage.write(key: key, value: value);
    }
  }

  @override
  Future<void> clear() => _storage.deleteAll();
}

class MemoryTokenStorage implements TokenStorage {
  StoredSessionTokens _tokens = const StoredSessionTokens();

  @override
  Future<StoredSessionTokens> read() async => _tokens;

  @override
  Future<void> write(StoredSessionTokens tokens) async {
    _tokens = tokens;
  }

  @override
  Future<void> clear() async {
    _tokens = const StoredSessionTokens();
  }
}
