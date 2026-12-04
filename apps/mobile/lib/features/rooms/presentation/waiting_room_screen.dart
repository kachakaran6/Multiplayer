import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../../app/router/app_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/paper_material.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/room_models.dart';
import 'room_controller.dart';

class WaitingRoomScreen extends ConsumerStatefulWidget {
  const WaitingRoomScreen({super.key, required this.roomCode});

  final String roomCode;

  @override
  ConsumerState<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends ConsumerState<WaitingRoomScreen>
    with SingleTickerProviderStateMixin {
  Timer? _pollTimer;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      final room = await ref
          .read(roomControllerProvider.notifier)
          .refreshRoom(widget.roomCode);
      if (room != null && room.status == RoomStatus.active && mounted) {
        _pollTimer?.cancel();
        context.go('${AppRoutes.gameBase}/${room.code}');
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) {
      AppToast.show(context, message: 'Room code $code copied.');
    }
  }

  Future<void> _shareInvite(RoomState room) async {
    await SharePlus.instance.share(
      ShareParams(
        text:
            'Join my ${AppConfig.appName} Tic Tac Toe room with code ${room.code}: ${room.inviteUri}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final roomFlow = ref.watch(roomControllerProvider);
    final room = roomFlow.room;

    if (room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Waiting room')),
        body: PaperGrainOverlay(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(t.space4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AppStatePanel(
                  kind: roomFlow.isLoading
                      ? AppFeedbackKind.loading
                      : AppFeedbackKind.error,
                  title: roomFlow.isLoading
                      ? 'Preparing room pass…'
                      : 'Room unavailable',
                  message: roomFlow.errorMessage ?? 'Could not load this room.',
                  actionLabel: 'Back home',
                  onAction: () => context.go(AppRoutes.home),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final playerX = room.playerForSeat('X');
    final playerO = room.playerForSeat('O');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Waiting room'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: t.space3),
            child: const Center(
              child: ConnectionStatusBadge(status: ConnectionStatus.connected),
            ),
          ),
        ],
      ),
      body: PaperGrainOverlay(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: EdgeInsets.all(t.space4),
                children: [
                  if (room.status == RoomStatus.expired)
                    AppStatePanel(
                      kind: AppFeedbackKind.error,
                      title: 'Room expired',
                      message:
                          'This table pass has expired. Create a new room to play.',
                      actionLabel: 'Back home',
                      onAction: () {
                        ref.read(roomControllerProvider.notifier).clearRoom();
                        context.go(AppRoutes.home);
                      },
                    )
                  else if (room.status == RoomStatus.cancelled)
                    AppStatePanel(
                      kind: AppFeedbackKind.empty,
                      title: 'Room cancelled',
                      message: 'This table was closed.',
                      actionLabel: 'Back home',
                      onAction: () {
                        ref.read(roomControllerProvider.notifier).clearRoom();
                        context.go(AppRoutes.home);
                      },
                    )
                  else ...[
                    Row(
                      children: [
                        _WaitingBeacon(
                          animation: _pulseController,
                          reducedMotion: reducedMotion,
                          color: room.status == RoomStatus.active
                              ? t.success
                              : t.accent,
                        ),
                        SizedBox(width: t.space2 + 2),
                        Expanded(
                          child: Text(
                            room.status == RoomStatus.active
                                ? 'Both players seated — ready to start'
                                : 'Table open • Awaiting second player',
                            style: t.labelStyle.copyWith(
                              color: t.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: t.space3),
                    RoomCodePanel(
                      code: room.code,
                      onCopy: () => _copyCode(room.code),
                      onShare: () => _shareInvite(room),
                    ),
                    SizedBox(height: t.space4),
                    QrPanel(
                      inviteUri: room.inviteUri,
                      qrWidget: QrImageView(
                        data: room.inviteUri,
                        version: QrVersions.auto,
                        size: 148,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Color(0xFF141413),
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Color(0xFF141413),
                        ),
                      ),
                    ),
                    const EditorialRule(label: 'Seated Players'),
                    PlayerWaitingSlot(
                      seatLabel: 'Player X',
                      playerName: playerX?.displayName,
                      isReady: playerX != null,
                      markLabel: 'X',
                      markColor: t.playerX,
                    ),
                    SizedBox(height: t.space2),
                    PlayerWaitingSlot(
                      seatLabel: 'Player O',
                      playerName: playerO?.displayName,
                      isReady: playerO != null,
                      markLabel: 'O',
                      markColor: t.playerO,
                    ),
                    SizedBox(height: t.space5),
                    if (room.status == RoomStatus.active)
                      AppButton(
                        label: 'Enter match',
                        variant: AppButtonVariant.gameAction,
                        expanded: true,
                        size: AppButtonSize.lg,
                        onPressed: () =>
                            context.go('${AppRoutes.gameBase}/${room.code}'),
                      )
                    else
                      AppButton(
                        label: 'Cancel room',
                        variant: AppButtonVariant.outline,
                        isLoading: roomFlow.isLoading,
                        expanded: true,
                        onPressed: () async {
                          final ok = await ref
                              .read(roomControllerProvider.notifier)
                              .cancelRoom();
                          if (ok && context.mounted) {
                            context.go(AppRoutes.home);
                          }
                        },
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WaitingBeacon extends StatelessWidget {
  const _WaitingBeacon({
    required this.animation,
    required this.reducedMotion,
    required this.color,
  });

  final Animation<double> animation;
  final bool reducedMotion;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (reducedMotion) {
      return Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final scale = 0.85 + (animation.value * 0.25);
        final alpha = 0.45 + (animation.value * 0.55);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color.withValues(alpha: alpha),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
