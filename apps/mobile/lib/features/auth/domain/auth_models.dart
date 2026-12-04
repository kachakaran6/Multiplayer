import 'package:flutter/foundation.dart';

enum SessionActorType { guest, user }

@immutable
class SessionIdentity {
  const SessionIdentity({
    required this.actorType,
    required this.id,
    required this.displayName,
    this.avatarKey = 'default',
    this.email,
    this.accessToken,
    this.refreshToken,
    this.isLocalOnly = false,
  });

  final SessionActorType actorType;
  final String id;
  final String displayName;
  final String avatarKey;
  final String? email;
  final String? accessToken;
  final String? refreshToken;
  final bool isLocalOnly;

  bool get isGuest => actorType == SessionActorType.guest;
  bool get isRegistered => actorType == SessionActorType.user;

  SessionIdentity copyWith({
    SessionActorType? actorType,
    String? id,
    String? displayName,
    String? avatarKey,
    String? email,
    String? accessToken,
    String? refreshToken,
    bool? isLocalOnly,
  }) {
    return SessionIdentity(
      actorType: actorType ?? this.actorType,
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarKey: avatarKey ?? this.avatarKey,
      email: email ?? this.email,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      isLocalOnly: isLocalOnly ?? this.isLocalOnly,
    );
  }
}

@immutable
class OtpRequestResult {
  const OtpRequestResult({
    required this.email,
    required this.message,
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
  });

  final String email;
  final String message;
  final int expiresInSeconds;
  final int resendAfterSeconds;
}
