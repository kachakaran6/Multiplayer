import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/leaderboard_models.dart';
import 'leaderboard_controller.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppThemeTokens.of(context);
    final state = ref.watch(leaderboardControllerProvider);
    final controller = ref.read(leaderboardControllerProvider.notifier);

    return RefreshIndicator(
      onRefresh: controller.loadInitial,
      child: ListView(
        padding: EdgeInsets.all(t.space4),
        children: [
          Text('Rankings', style: t.displayStyle),
          SizedBox(height: t.space1),
          Text(
            state.scopeNote,
            style: t.bodyStyle.copyWith(color: t.textSecondary),
          ),
          SizedBox(height: t.space4),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Global',
                  variant: state.board == LeaderboardBoardType.global
                      ? AppButtonVariant.primary
                      : AppButtonVariant.secondary,
                  size: AppButtonSize.sm,
                  onPressed: () =>
                      controller.switchBoard(LeaderboardBoardType.global),
                ),
              ),
              SizedBox(width: t.space2),
              Expanded(
                child: AppButton(
                  label: 'Tic Tac Toe',
                  variant: state.board == LeaderboardBoardType.ticTacToe
                      ? AppButtonVariant.primary
                      : AppButtonVariant.secondary,
                  size: AppButtonSize.sm,
                  onPressed: () =>
                      controller.switchBoard(LeaderboardBoardType.ticTacToe),
                ),
              ),
            ],
          ),
          if (state.myEntry != null) ...[
            SizedBox(height: t.space4),
            Text('Your standing', style: t.labelStyle),
            SizedBox(height: t.space2),
            LeaderboardRow(
              rank: state.myEntry!.rank,
              displayName: state.myEntry!.displayName,
              rating: state.myEntry!.rating,
              recordText: state.myEntry!.recordText,
              isCurrentUser: true,
              isProvisional: state.myEntry!.provisional,
            ),
          ],
          SizedBox(height: t.space4),
          if (state.isLoading && state.items.isEmpty)
            const Column(
              children: [
                AppSkeleton(height: 60),
                SizedBox(height: 8),
                AppSkeleton(height: 60),
                SizedBox(height: 8),
                AppSkeleton(height: 60),
              ],
            )
          else if (state.errorMessage != null && state.items.isEmpty)
            AppStatePanel(
              kind: AppFeedbackKind.error,
              title: 'Could not load rankings',
              message: state.errorMessage!,
              actionLabel: 'Retry',
              onAction: controller.loadInitial,
            )
          else if (state.items.isEmpty)
            const AppStatePanel(
              kind: AppFeedbackKind.empty,
              title: 'No ranked matches yet',
              message:
                  'Rankings will appear as players complete ranked matches.',
            )
          else ...[
            ...state.items.map(
              (entry) => Padding(
                padding: EdgeInsets.only(bottom: t.space2),
                child: LeaderboardRow(
                  rank: entry.rank,
                  displayName: entry.displayName,
                  rating: entry.rating,
                  recordText: entry.recordText,
                  isCurrentUser: entry.isCurrentUser,
                  isProvisional: entry.provisional,
                ),
              ),
            ),
            if (state.hasMore) ...[
              SizedBox(height: t.space2),
              AppButton(
                label: 'Load more rankings',
                variant: AppButtonVariant.secondary,
                isLoading: state.isLoadingMore,
                onPressed: controller.loadMore,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
