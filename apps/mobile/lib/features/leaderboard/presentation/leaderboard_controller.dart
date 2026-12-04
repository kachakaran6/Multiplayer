import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/leaderboard_repository.dart';
import '../domain/leaderboard_models.dart';

final leaderboardRepositoryProvider = Provider<LeaderboardRepository>((ref) {
  return HttpLeaderboardRepository(apiClient: ref.watch(apiClientProvider));
});

@immutable
class LeaderboardState {
  const LeaderboardState({
    this.board = LeaderboardBoardType.global,
    this.scopeNote = 'Global ranking reflects Tic Tac Toe performance in V1.',
    this.items = const [],
    this.myEntry,
    this.page = 1,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final LeaderboardBoardType board;
  final String scopeNote;
  final List<LeaderboardEntry> items;
  final LeaderboardEntry? myEntry;
  final int page;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  LeaderboardState copyWith({
    LeaderboardBoardType? board,
    String? scopeNote,
    List<LeaderboardEntry>? items,
    LeaderboardEntry? myEntry,
    bool clearMyEntry = false,
    int? page,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeaderboardState(
      board: board ?? this.board,
      scopeNote: scopeNote ?? this.scopeNote,
      items: items ?? this.items,
      myEntry: clearMyEntry ? null : (myEntry ?? this.myEntry),
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class LeaderboardController extends Notifier<LeaderboardState> {
  bool _loaded = false;

  @override
  LeaderboardState build() {
    ref.watch(authControllerProvider.select((s) => s.identity.id));
    if (!_loaded) {
      _loaded = true;
      Future.microtask(loadInitial);
    }
    return const LeaderboardState();
  }

  Future<void> switchBoard(LeaderboardBoardType board) async {
    if (state.board == board && state.items.isNotEmpty) return;
    state = state.copyWith(
      board: board,
      items: const [],
      clearMyEntry: true,
      page: 1,
    );
    await loadInitial();
  }

  Future<void> loadInitial() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await ref
          .read(leaderboardRepositoryProvider)
          .fetchBoard(board: state.board, page: 1);
      state = state.copyWith(
        scopeNote: result.scopeNote,
        items: result.items,
        myEntry: result.myEntry,
        clearMyEntry: result.myEntry == null,
        page: result.page,
        hasMore: result.hasMore,
        isLoading: false,
        clearError: true,
      );
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Could not load rankings right now. Check your connection and try again.',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = state.page + 1;
      final result = await ref
          .read(leaderboardRepositoryProvider)
          .fetchBoard(board: state.board, page: nextPage);
      state = state.copyWith(
        items: [...state.items, ...result.items],
        page: result.page,
        hasMore: result.hasMore,
        isLoadingMore: false,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }
}

final leaderboardControllerProvider =
    NotifierProvider<LeaderboardController, LeaderboardState>(
      LeaderboardController.new,
    );
