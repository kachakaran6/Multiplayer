import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/paper_material.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/profile_stats_models.dart';
import 'profile_stats_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppThemeTokens.of(context);
    final auth = ref.watch(authControllerProvider);
    final identity = auth.identity;
    final statsState = ref.watch(profileStatsControllerProvider);

    return PaperGrainOverlay(
      child: RefreshIndicator(
        onRefresh: () async {
          if (identity.isRegistered) {
            await ref
                .read(profileStatsControllerProvider.notifier)
                .loadInitial();
          }
        },
        child: ListView(
          padding: EdgeInsets.all(t.space4),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PLAYER DOSSIER',
                        style: t.captionStyle.copyWith(
                          color: t.accent,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Profile',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.displayStyle,
                      ),
                    ],
                  ),
                ),
                AppIconButton(
                  icon: Icons.tune_rounded,
                  tooltip: 'Settings',
                  onPressed: () => context.push(AppRoutes.settings),
                ),
              ],
            ),
            SizedBox(height: t.space4),
            AppSurface(
              variant: AppSurfaceVariant.hero,
              padding: EdgeInsets.all(t.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlayerIdentityRow(
                    displayName: identity.displayName,
                    subtitle: identity.isRegistered
                        ? (identity.email ?? 'Verified account')
                        : 'Playing locally without an account',
                    badgeText: identity.isRegistered ? 'Verified' : 'Guest',
                    isGuest: identity.isGuest,
                    trailing: AppIconButton(
                      icon: Icons.edit_outlined,
                      tooltip: 'Edit display name',
                      onPressed: () => _showEditNameSheet(
                        context,
                        ref,
                        identity.displayName,
                      ),
                    ),
                  ),
                  SizedBox(height: t.space4),
                  if (identity.isGuest) ...[
                    Text(
                      'Keep your stats and match history across devices with passwordless email sign-in.',
                      style: t.bodyStyle.copyWith(color: t.textSecondary),
                    ),
                    SizedBox(height: t.space4),
                    AppButton(
                      label: 'Create free account',
                      expanded: true,
                      onPressed: () => context.push(AppRoutes.signIn),
                    ),
                  ] else ...[
                    AppButton(
                      label: 'Sign out',
                      variant: AppButtonVariant.outline,
                      expanded: true,
                      isLoading: auth.isLoading,
                      onPressed: () async {
                        final confirm = await showAppDialog<bool>(
                          context: context,
                          title: 'Sign out?',
                          message:
                              'You can keep playing as a guest and sign back in anytime with your email.',
                          confirmLabel: 'Sign out',
                          cancelLabel: 'Cancel',
                        );
                        if (confirm == true) {
                          await ref
                              .read(authControllerProvider.notifier)
                              .logout();
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            if (identity.isRegistered) ...[
              const EditorialRule(label: 'Statistics'),
              Text('Tic Tac Toe stats', style: t.titleStyle),
              SizedBox(height: t.space3),
              if (statsState.isLoading && statsState.stats == null)
                Row(
                  children: [
                    const Expanded(child: AppSkeleton(height: 76)),
                    SizedBox(width: t.space2),
                    const Expanded(child: AppSkeleton(height: 76)),
                    SizedBox(width: t.space2),
                    const Expanded(child: AppSkeleton(height: 76)),
                  ],
                )
              else if (statsState.errorMessage != null &&
                  statsState.stats == null)
                AppStatePanel(
                  kind: AppFeedbackKind.error,
                  title: 'Could not load stats',
                  message: statsState.errorMessage!,
                  actionLabel: 'Retry',
                  onAction: () => ref
                      .read(profileStatsControllerProvider.notifier)
                      .loadInitial(),
                )
              else if (statsState.stats != null)
                _StatsGrid(stats: statsState.stats!),
            ],
            const EditorialRule(label: 'Record'),
            Text('Match history', style: t.titleStyle),
            SizedBox(height: t.space3),
            if (identity.isGuest)
              const AppStatePanel(
                kind: AppFeedbackKind.empty,
                title: 'Guest match history is temporary',
                message:
                    'Sign in with email OTP to keep your match history across sessions.',
              )
            else if (statsState.isLoading && statsState.history.isEmpty)
              const Column(
                children: [
                  AppSkeleton(height: 58),
                  SizedBox(height: 8),
                  AppSkeleton(height: 58),
                ],
              )
            else if (statsState.history.isEmpty)
              const AppStatePanel(
                kind: AppFeedbackKind.empty,
                title: 'No matches yet',
                message: 'Your matches will appear here after you play.',
              )
            else ...[
              ...statsState.history.map(
                (item) => Padding(
                  padding: EdgeInsets.only(bottom: t.space2),
                  child: MatchHistoryRow(
                    opponentName: item.opponentName,
                    outcomeLabel: item.outcomeLabel,
                    playedAtLabel:
                        '${item.isRanked ? "Ranked" : "Casual"} • ${_formatRelative(item.playedAt)}',
                    isWin: item.isWin,
                    isDraw: item.isDraw,
                  ),
                ),
              ),
              if (statsState.hasMore) ...[
                SizedBox(height: t.space2),
                AppButton(
                  label: 'Load more matches',
                  variant: AppButtonVariant.outline,
                  isLoading: statsState.isLoadingMore,
                  onPressed: () => ref
                      .read(profileStatsControllerProvider.notifier)
                      .loadMore(),
                ),
              ],
            ],
            SizedBox(height: t.space5),
          ],
        ),
      ),
    );
  }

  String _formatRelative(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _showEditNameSheet(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) {
    final controller = TextEditingController(text: currentName);
    showAppBottomSheet<void>(
      context: context,
      title: 'Display name',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Nickname',
            controller: controller,
            maxLength: 24,
            autofocus: true,
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Save name',
            expanded: true,
            onPressed: () async {
              final ok = await ref
                  .read(authControllerProvider.notifier)
                  .updateDisplayName(controller.text);
              if (ok && context.mounted) {
                Navigator.of(context).pop();
                AppToast.show(context, message: 'Display name updated.');
              }
            },
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatMetric(label: 'Games', value: '${stats.gamesPlayed}'),
            ),
            SizedBox(width: t.space2),
            Expanded(
              child: StatMetric(label: 'Win rate', value: '${stats.winRate}%'),
            ),
            SizedBox(width: t.space2),
            Expanded(
              child: StatMetric(
                label: 'Rating',
                value: '${stats.rating}',
                caption: stats.provisional ? 'Provisional' : 'Ranked',
              ),
            ),
          ],
        ),
        SizedBox(height: t.space2),
        Row(
          children: [
            Expanded(
              child: StatMetric(label: 'Wins', value: '${stats.wins}'),
            ),
            SizedBox(width: t.space2),
            Expanded(
              child: StatMetric(label: 'Losses', value: '${stats.losses}'),
            ),
            SizedBox(width: t.space2),
            Expanded(
              child: StatMetric(
                label: 'Streak',
                value: '${stats.currentStreak}',
                caption: 'Best ${stats.bestStreak}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
