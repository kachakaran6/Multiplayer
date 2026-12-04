import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/profile_stats_repository.dart';
import '../domain/profile_stats_models.dart';

final profileStatsRepositoryProvider = Provider<ProfileStatsRepository>((ref) {
  return HttpProfileStatsRepository(apiClient: ref.watch(apiClientProvider));
});

@immutable
class ProfileStatsState {
  const ProfileStatsState({
    this.stats,
    this.history = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final PlayerStats? stats;
  final List<MatchHistoryItem> history;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  ProfileStatsState copyWith({
    PlayerStats? stats,
    List<MatchHistoryItem>? history,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileStatsState(
      stats: stats ?? this.stats,
      history: history ?? this.history,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ProfileStatsController extends Notifier<ProfileStatsState> {
  @override
  ProfileStatsState build() {
    final auth = ref.watch(authControllerProvider);
    if (auth.identity.isRegistered) {
      Future.microtask(loadInitial);
    }
    return const ProfileStatsState();
  }

  Future<void> loadInitial() async {
    final identity = ref.read(authControllerProvider).identity;
    if (!identity.isRegistered) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(profileStatsRepositoryProvider);
      final results = await Future.wait([
        repo.getTicTacToeStats(),
        repo.getMatchHistory(currentUserId: identity.id, page: 1),
      ]);
      final stats = results[0] as PlayerStats;
      final page = results[1] as MatchHistoryPage;
      state = state.copyWith(
        stats: stats,
        history: page.items,
        page: page.page,
        hasMore: page.hasMore,
        isLoading: false,
        clearError: true,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Could not load profile stats. Check your connection and try again.',
      );
    }
  }

  Future<void> loadMore() async {
    final identity = ref.read(authControllerProvider).identity;
    if (!identity.isRegistered || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.page + 1;
      final page = await ref
          .read(profileStatsRepositoryProvider)
          .getMatchHistory(currentUserId: identity.id, page: nextPage);
      state = state.copyWith(
        history: [...state.history, ...page.items],
        page: page.page,
        hasMore: page.hasMore,
        isLoadingMore: false,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }
}

final profileStatsControllerProvider =
    NotifierProvider<ProfileStatsController, ProfileStatsState>(
      ProfileStatsController.new,
    );
