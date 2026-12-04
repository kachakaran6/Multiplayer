import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_token_storage.dart';
import '../../../core/theme/theme_controller.dart';
import '../data/auth_repository.dart';
import '../domain/auth_models.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return FlutterSecureTokenStorage();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return ApiClient(
    tokenStorage: storage,
    onSessionExpired: () {
      ref.read(authControllerProvider.notifier).handleSessionExpired();
    },
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return HttpAuthRepository(
    apiClient: ref.watch(apiClientProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

@immutable
class AuthState {
  const AuthState({
    required this.identity,
    this.isLoading = false,
    this.pendingOtp,
    this.errorMessage,
    this.sessionExpiredNotice = false,
  });

  final SessionIdentity identity;
  final bool isLoading;
  final OtpRequestResult? pendingOtp;
  final String? errorMessage;
  final bool sessionExpiredNotice;

  AuthState copyWith({
    SessionIdentity? identity,
    bool? isLoading,
    OtpRequestResult? pendingOtp,
    bool clearPendingOtp = false,
    String? errorMessage,
    bool clearError = false,
    bool? sessionExpiredNotice,
  }) {
    return AuthState(
      identity: identity ?? this.identity,
      isLoading: isLoading ?? this.isLoading,
      pendingOtp: clearPendingOtp ? null : (pendingOtp ?? this.pendingOtp),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      sessionExpiredNotice: sessionExpiredNotice ?? this.sessionExpiredNotice,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  static const _localGuestNameKey = 'playroom.guest_display_name';
  bool _initialized = false;

  @override
  AuthState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedGuestName =
        prefs?.getString(_localGuestNameKey) ?? 'Guest Player';

    if (!_initialized) {
      _initialized = true;
      Future.microtask(_bootstrapSession);
    }

    return AuthState(
      identity: SessionIdentity(
        actorType: SessionActorType.guest,
        id: 'local-guest',
        displayName: savedGuestName,
        isLocalOnly: true,
      ),
    );
  }

  Future<void> _bootstrapSession() async {
    final repo = ref.read(authRepositoryProvider);
    try {
      final restored = await repo.restoreSavedSession();
      if (restored != null) {
        state = state.copyWith(identity: restored, clearError: true);
        return;
      }
      final guest = await repo.createGuestSession(
        displayName: state.identity.displayName == 'Guest Player'
            ? null
            : state.identity.displayName,
      );
      state = state.copyWith(identity: guest, clearError: true);
    } catch (_) {
      // Offline-friendly: keep fast local guest identity on home screen.
    }
  }

  Future<SessionIdentity> ensureRemoteSession() async {
    if (!state.identity.isLocalOnly && state.identity.accessToken != null) {
      return state.identity;
    }
    final repo = ref.read(authRepositoryProvider);
    final guest = await repo.createGuestSession(
      displayName: state.identity.displayName == 'Guest Player'
          ? null
          : state.identity.displayName,
    );
    state = state.copyWith(identity: guest, clearError: true);
    return guest;
  }

  Future<bool> requestOtp(String email) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await ref.read(authRepositoryProvider).requestOtp(email);
      state = state.copyWith(
        isLoading: false,
        pendingOtp: result,
        clearError: true,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not send verification code. Please try again.',
      );
      return false;
    }
  }

  Future<bool> verifyOtp(String code) async {
    final pending = state.pendingOtp;
    if (pending == null) return false;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final identity = await ref
          .read(authRepositoryProvider)
          .verifyOtp(email: pending.email, code: code);
      state = state.copyWith(
        identity: identity,
        isLoading: false,
        clearPendingOtp: true,
        clearError: true,
        sessionExpiredNotice: false,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Could not verify that code. Check your connection and try again.',
      );
      return false;
    }
  }

  Future<bool> updateDisplayName(String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.length < 2) {
      state = state.copyWith(
        errorMessage: 'Display name must be at least 2 characters.',
      );
      return false;
    }

    await ref
        .read(sharedPreferencesProvider)
        ?.setString(_localGuestNameKey, trimmed);
    if (state.identity.isLocalOnly) {
      state = state.copyWith(
        identity: state.identity.copyWith(displayName: trimmed),
        clearError: true,
      );
      return true;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await ref
          .read(authRepositoryProvider)
          .updateProfile(displayName: trimmed);
      state = state.copyWith(identity: updated, isLoading: false);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        identity: state.identity.copyWith(displayName: trimmed),
        isLoading: false,
      );
      return true;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await ref.read(authRepositoryProvider).logout();
    final prefs = ref.read(sharedPreferencesProvider);
    final savedGuestName =
        prefs?.getString(_localGuestNameKey) ?? 'Guest Player';
    state = AuthState(
      identity: SessionIdentity(
        actorType: SessionActorType.guest,
        id: 'local-guest',
        displayName: savedGuestName,
        isLocalOnly: true,
      ),
    );
    unawaited(_bootstrapSession());
  }

  Future<void> handleSessionExpired() async {
    await ref.read(tokenStorageProvider).clear();
    state = state.copyWith(
      identity: const SessionIdentity(
        actorType: SessionActorType.guest,
        id: 'local-guest',
        displayName: 'Guest Player',
        isLocalOnly: true,
      ),
      sessionExpiredNotice: true,
    );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
