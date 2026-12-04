import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/paper_material.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../rooms/presentation/join_code_sheet.dart';
import '../../rooms/presentation/room_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _createRoom(BuildContext context, WidgetRef ref) async {
    final room = await ref.read(roomControllerProvider.notifier).createRoom();
    if (!context.mounted) return;
    if (room != null) {
      context.push('${AppRoutes.roomBase}/${room.code}');
    } else {
      final err = ref.read(roomControllerProvider).errorMessage;
      AppToast.show(
        context,
        message: err ?? 'Could not create a room. Please try again.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppThemeTokens.of(context);
    final auth = ref.watch(authControllerProvider);
    final roomFlow = ref.watch(roomControllerProvider);
    final identity = auth.identity;

    return PaperGrainOverlay(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              t.space4,
              t.space4,
              t.space4,
              t.space6,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TABLETOP ROOMS',
                            style: t.captionStyle.copyWith(
                              color: t.accent,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(AppConfig.appName, style: t.displayStyle),
                          const SizedBox(height: 2),
                          Text(
                            'Paper & tabletop matches with friends',
                            style: t.bodyStyle.copyWith(color: t.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: t.space3),
                    AppIconButton(
                      icon: Icons.tune_rounded,
                      tooltip: 'Appearance & settings',
                      onPressed: () => context.push(AppRoutes.settings),
                    ),
                  ],
                ),
                if (auth.sessionExpiredNotice) ...[
                  SizedBox(height: t.space3),
                  AppSurface(
                    variant: AppSurfaceVariant.recessed,
                    borderColor: t.warning,
                    padding: EdgeInsets.all(t.space3),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: t.warning,
                          size: 20,
                        ),
                        SizedBox(width: t.space2),
                        Expanded(
                          child: Text(
                            'Your signed-in session expired. You can still play as a guest or sign in again.',
                            style: t.captionStyle.copyWith(
                              color: t.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const EditorialRule(),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: t.space1),
                  child: PlayerIdentityRow(
                    displayName: identity.displayName,
                    subtitle: identity.isRegistered
                        ? (identity.email ?? 'Verified player')
                        : 'Ready to play immediately',
                    badgeText: identity.isRegistered ? 'Verified' : 'Guest',
                    isGuest: identity.isGuest,
                    trailing: identity.isGuest
                        ? AppButton(
                            label: 'Sign in',
                            variant: AppButtonVariant.outline,
                            size: AppButtonSize.sm,
                            onPressed: () => context.push(AppRoutes.signIn),
                          )
                        : AppButton(
                            label: 'Profile',
                            variant: AppButtonVariant.outline,
                            size: AppButtonSize.sm,
                            onPressed: () => context.go(AppRoutes.profile),
                          ),
                  ),
                ),
                SizedBox(height: t.space4),
                GameTile(
                  title: 'Tic Tac Toe',
                  subtitle:
                      'Open a private room and share your table code or QR pass to begin right away.',
                  playerCountLabel: '2 players • Real-time board',
                  badgeText: roomFlow.isLoading ? 'Creating…' : 'Open Table',
                  onPlay: roomFlow.isLoading
                      ? () {}
                      : () => _createRoom(context, ref),
                ),
                SizedBox(height: t.space4),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Join with code',
                        variant: AppButtonVariant.secondary,
                        leadingIcon: Icons.tag_rounded,
                        onPressed: () => showJoinCodeSheet(context, ref),
                      ),
                    ),
                    SizedBox(width: t.space3),
                    Expanded(
                      child: AppButton(
                        label: 'Scan QR code',
                        variant: AppButtonVariant.outline,
                        leadingIcon: Icons.qr_code_scanner_rounded,
                        onPressed: () => context.push(AppRoutes.scanQr),
                      ),
                    ),
                  ],
                ),
                const EditorialRule(label: 'Standings & Records'),
                InkWell(
                  borderRadius: BorderRadius.circular(t.radiusSm),
                  onTap: () => context.go(AppRoutes.rankings),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: t.space2),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: t.recessedSurface,
                            borderRadius: BorderRadius.circular(t.radiusSm),
                            border: Border.all(
                              color: t.borderStrong,
                              width: t.borderWidth,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.emoji_events_outlined,
                            color: t.accent,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: t.space3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Rankings & stats', style: t.titleStyle),
                              const SizedBox(height: 2),
                              Text(
                                identity.isRegistered
                                    ? 'Inspect Elo leaderboard standings and your current rank.'
                                    : 'Sign in via email code anytime to track your wins on the board.',
                                style: t.captionStyle,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: t.space2),
                        AppButton(
                          label: 'View all',
                          variant: AppButtonVariant.tertiary,
                          size: AppButtonSize.sm,
                          trailingIcon: Icons.arrow_forward_rounded,
                          onPressed: () => context.go(AppRoutes.rankings),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
