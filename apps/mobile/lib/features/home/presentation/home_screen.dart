import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/widgets/widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppThemeTokens.of(context);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(t.space4, t.space4, t.space4, t.space6),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppConfig.appName, style: t.displayStyle),
                        const SizedBox(height: 2),
                        Text(
                          'Quick multiplayer matches with friends',
                          style: t.bodyStyle.copyWith(color: t.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  AppIconButton(
                    icon: Icons.tune_rounded,
                    tooltip: 'Appearance & settings',
                    onPressed: () => context.push(AppRoutes.settings),
                  ),
                ],
              ),
              SizedBox(height: t.space4),
              AppSurface(
                variant: AppSurfaceVariant.standard,
                padding: EdgeInsets.all(t.space3),
                child: PlayerIdentityRow(
                  displayName: 'Guest Player',
                  subtitle: 'Ready to play immediately',
                  badgeText: 'Guest',
                  isGuest: true,
                  trailing: AppButton(
                    label: 'Sign in',
                    variant: AppButtonVariant.tertiary,
                    size: AppButtonSize.sm,
                    onPressed: () => context.go(AppRoutes.profile),
                  ),
                ),
              ),
              SizedBox(height: t.space4),
              GameTile(
                title: 'Tic Tac Toe',
                subtitle:
                    'Create a private room and share your code or QR to start in seconds.',
                playerCountLabel: '2 players • Real-time',
                badgeText: 'Online',
                onPlay: () {
                  AppToast.show(
                    context,
                    message: 'Room creation will be wired in Phase 3.',
                  );
                },
              ),
              SizedBox(height: t.space3),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Join with code',
                      variant: AppButtonVariant.secondary,
                      leadingIcon: Icons.tag_rounded,
                      onPressed: () => _showJoinCodePreview(context),
                    ),
                  ),
                  SizedBox(width: t.space3),
                  Expanded(
                    child: AppButton(
                      label: 'Scan QR code',
                      variant: AppButtonVariant.secondary,
                      leadingIcon: Icons.qr_code_scanner_rounded,
                      onPressed: () {
                        AppToast.show(
                          context,
                          message: 'QR scanning will be enabled in Phase 3.',
                        );
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: t.space5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Rankings & stats',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleStyle,
                    ),
                  ),
                  SizedBox(width: t.space2),
                  AppButton(
                    label: 'View all',
                    variant: AppButtonVariant.tertiary,
                    size: AppButtonSize.sm,
                    onPressed: () => context.go(AppRoutes.rankings),
                  ),
                ],
              ),
              SizedBox(height: t.space2),
              AppSurface(
                variant: AppSurfaceVariant.subtle,
                onTap: () => context.go(AppRoutes.rankings),
                child: Row(
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      color: t.accent,
                      size: 22,
                    ),
                    SizedBox(width: t.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Global & Tic Tac Toe rankings',
                            style: t.labelStyle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Sign in with email OTP to track your wins and climb the board.',
                            style: t.captionStyle,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: t.textSecondary),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  void _showJoinCodePreview(BuildContext context) {
    final controller = TextEditingController();
    showAppBottomSheet<void>(
      context: context,
      title: 'Join with code',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCodeInput(controller: controller),
          const SizedBox(height: 16),
          AppButton(
            label: 'Join room',
            expanded: true,
            onPressed: () {
              Navigator.of(context).pop();
              AppToast.show(
                context,
                message: 'Room join service activates in Phase 3.',
              );
            },
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}
