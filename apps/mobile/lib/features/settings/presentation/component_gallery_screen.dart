import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme_models.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/widgets.dart';

class ComponentGalleryScreen extends ConsumerStatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  ConsumerState<ComponentGalleryScreen> createState() =>
      _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState
    extends ConsumerState<ComponentGalleryScreen> {
  final _emailController = TextEditingController(text: 'alex@example.com');
  final _codeController = TextEditingController(text: 'K7M2P9');
  final _otpController = TextEditingController(text: '4829');

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final settings = ref.watch(themeSettingsProvider);
    final notifier = ref.read(themeSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Component Gallery')),
      body: ListView(
        padding: EdgeInsets.all(t.space4),
        children: [
          AppSurface(
            variant: AppSurfaceVariant.subtle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Live Theme Matrix', style: t.titleStyle),
                SizedBox(height: t.space2),
                Wrap(
                  spacing: t.space2,
                  runSpacing: t.space2,
                  children: AppVisualTheme.values.map((theme) {
                    return AppButton(
                      label: theme.label,
                      size: AppButtonSize.sm,
                      variant: settings.visualTheme == theme
                          ? AppButtonVariant.primary
                          : AppButtonVariant.secondary,
                      onPressed: () => notifier.setVisualTheme(theme),
                    );
                  }).toList(),
                ),
                SizedBox(height: t.space2),
                Wrap(
                  spacing: t.space2,
                  runSpacing: t.space2,
                  children: AppAppearance.values.map((mode) {
                    return AppButton(
                      label: mode.label,
                      size: AppButtonSize.sm,
                      variant: settings.appearance == mode
                          ? AppButtonVariant.primary
                          : AppButtonVariant.secondary,
                      onPressed: () => notifier.setAppearance(mode),
                    );
                  }).toList(),
                ),
                SizedBox(height: t.space2),
                Wrap(
                  spacing: t.space2,
                  runSpacing: t.space2,
                  children: AppAccentColor.values.map((accent) {
                    return AppButton(
                      label: accent.label,
                      size: AppButtonSize.sm,
                      variant: settings.accentColor == accent
                          ? AppButtonVariant.primary
                          : AppButtonVariant.outline,
                      onPressed: () => notifier.setAccentColor(accent),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          SizedBox(height: t.space5),
          Text('Tactile 3D Buttons', style: t.headlineStyle),
          SizedBox(height: t.space3),
          Wrap(
            spacing: t.space2,
            runSpacing: t.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppButton(label: 'Primary', onPressed: () {}),
              AppButton(
                label: 'Secondary',
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
              AppButton(
                label: 'Outline',
                variant: AppButtonVariant.outline,
                onPressed: () {},
              ),
              AppButton(
                label: 'Destructive',
                variant: AppButtonVariant.destructive,
                onPressed: () {},
              ),
              AppButton(
                label: 'Game Action',
                variant: AppButtonVariant.gameAction,
                leadingIcon: Icons.sports_esports_outlined,
                onPressed: () {},
              ),
              AppButton(
                label: 'Tertiary',
                variant: AppButtonVariant.tertiary,
                onPressed: () {},
              ),
              const AppButton(label: 'Disabled', onPressed: null),
              AppButton(label: 'Loading', isLoading: true, onPressed: () {}),
              AppIconButton(
                icon: Icons.share_outlined,
                tooltip: 'Icon key',
                onPressed: () {},
              ),
              AppIconButton(
                icon: Icons.qr_code_2_rounded,
                tooltip: 'Primary icon key',
                variant: AppButtonVariant.primary,
                onPressed: () {},
              ),
            ],
          ),
          SizedBox(height: t.space5),
          Text('Paper & Depth Surfaces', style: t.headlineStyle),
          SizedBox(height: t.space3),
          Row(
            children: [
              Expanded(
                child: AppSurface(
                  variant: AppSurfaceVariant.paper,
                  padding: EdgeInsets.all(t.space3),
                  child: Text('Paper', style: t.labelStyle),
                ),
              ),
              SizedBox(width: t.space2),
              Expanded(
                child: AppSurface(
                  variant: AppSurfaceVariant.raised,
                  padding: EdgeInsets.all(t.space3),
                  child: Text('Raised', style: t.labelStyle),
                ),
              ),
              SizedBox(width: t.space2),
              Expanded(
                child: AppSurface(
                  variant: AppSurfaceVariant.recessed,
                  padding: EdgeInsets.all(t.space3),
                  child: Text('Recessed', style: t.labelStyle),
                ),
              ),
            ],
          ),
          SizedBox(height: t.space5),
          Text('Inputs', style: t.headlineStyle),
          SizedBox(height: t.space3),
          AppTextField(
            label: 'Email address',
            controller: _emailController,
            prefixIcon: Icons.email_outlined,
            helperText: 'Used only for verification codes.',
          ),
          SizedBox(height: t.space3),
          AppCodeInput(controller: _codeController),
          SizedBox(height: t.space3),
          AppOtpInput(controller: _otpController),
          SizedBox(height: t.space5),
          Text('Player & Room', style: t.headlineStyle),
          SizedBox(height: t.space3),
          AppSurface(
            child: PlayerIdentityRow(
              displayName: 'Guest 4821',
              subtitle: 'Player X',
              badgeText: 'Guest',
              markLabel: 'X',
              markColor: t.playerX,
              isGuest: true,
              trailing: const ConnectionStatusBadge(
                status: ConnectionStatus.connected,
              ),
            ),
          ),
          SizedBox(height: t.space3),
          const PlayerWaitingSlot(seatLabel: 'Player O'),
          SizedBox(height: t.space3),
          RoomCodePanel(code: 'K7M2P9', onCopy: () {}, onShare: () {}),
          SizedBox(height: t.space3),
          const QrPanel(inviteUri: 'https://playroom.example.com/join/K7M2P9'),
          SizedBox(height: t.space5),
          Text('Board & Results', style: t.headlineStyle),
          SizedBox(height: t.space3),
          const TurnIndicator(
            activeMark: BoardMark.x,
            isMyTurn: true,
            activePlayerName: 'You',
          ),
          SizedBox(height: t.space3),
          TicTacToeBoard(
            cells: const [
              BoardMark.x,
              BoardMark.o,
              BoardMark.x,
              BoardMark.none,
              BoardMark.x,
              BoardMark.o,
              BoardMark.none,
              BoardMark.none,
              BoardMark.x,
            ],
            winningLine: const [0, 4, 8],
            onCellTap: (_) {},
          ),
          SizedBox(height: t.space3),
          const ResultBanner(
            title: 'You won',
            subtitle: 'Completed in 7 moves • Rating +16',
            isWin: true,
            isDraw: false,
          ),
          SizedBox(height: t.space5),
          Text('Stats, Rankings & States', style: t.headlineStyle),
          SizedBox(height: t.space3),
          Row(
            children: [
              const Expanded(
                child: StatMetric(label: 'Games', value: '24'),
              ),
              SizedBox(width: t.space2),
              const Expanded(
                child: StatMetric(label: 'Win rate', value: '62%'),
              ),
              SizedBox(width: t.space2),
              const Expanded(
                child: StatMetric(label: 'Rating', value: '1084'),
              ),
            ],
          ),
          SizedBox(height: t.space3),
          const LeaderboardRow(
            rank: 1,
            displayName: 'Samira',
            rating: 1248,
            recordText: '18W • 4L • 3D',
            isCurrentUser: true,
          ),
          SizedBox(height: t.space2),
          const MatchHistoryRow(
            opponentName: 'Jordan',
            outcomeLabel: 'Won',
            playedAtLabel: '2m ago',
            isWin: true,
            isDraw: false,
          ),
          SizedBox(height: t.space3),
          const AppStatePanel(
            kind: AppFeedbackKind.offline,
            title: 'Connection interrupted',
            message: 'Reconnect to continue your match.',
            actionLabel: 'Retry',
          ),
          SizedBox(height: t.space3),
          const AppSkeleton(height: 20),
          SizedBox(height: t.space3),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Show dialog',
                  variant: AppButtonVariant.secondary,
                  onPressed: () {
                    showAppDialog<bool>(
                      context: context,
                      title: 'Leave match?',
                      message: 'Your opponent will be notified if you leave.',
                      confirmLabel: 'Leave',
                      cancelLabel: 'Stay',
                      isDestructive: true,
                    );
                  },
                ),
              ),
              SizedBox(width: t.space3),
              Expanded(
                child: AppButton(
                  label: 'Show sheet',
                  variant: AppButtonVariant.secondary,
                  onPressed: () {
                    showAppBottomSheet<void>(
                      context: context,
                      title: 'Invite details',
                      child: const Text('Share your room code with a friend.'),
                    );
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: t.space6),
        ],
      ),
    );
  }
}
