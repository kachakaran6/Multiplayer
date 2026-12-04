import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../app/router/app_router.dart';
import '../../../core/routing/deep_link_parser.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/paper_material.dart';
import '../../../core/widgets/widgets.dart';
import 'join_code_sheet.dart';
import 'room_controller.dart';

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleRawBarcode(String? rawValue) async {
    if (_handled || rawValue == null) return;
    final code = DeepLinkParser.extractRoomCode(rawValue);
    if (code == null) return;

    _handled = true;
    await _controller.stop();
    final room = await ref.read(roomControllerProvider.notifier).joinRoom(code);
    if (!mounted) return;
    if (room != null) {
      context.go('${AppRoutes.gameBase}/${room.code}');
    } else {
      _handled = false;
      final err = ref.read(roomControllerProvider).errorMessage;
      AppToast.show(
        context,
        message: err ?? 'Could not join room.',
        isError: true,
      );
      await _controller.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR code')),
      body: PaperGrainOverlay(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(t.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ALIGN TABLE INVITATION PASS',
                  style: t.captionStyle.copyWith(
                    color: t.accent,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: t.space1),
                Text(
                  'Point your camera at the QR frame on your opponent’s screen.',
                  style: t.bodyStyle.copyWith(color: t.textSecondary),
                ),
                SizedBox(height: t.space3),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: t.recessedSurface,
                      borderRadius: BorderRadius.circular(t.radiusMd),
                      border: Border.all(
                        color: t.borderStrong,
                        width: t.borderWidth + 0.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        (t.radiusMd - t.borderWidth).clamp(0, 999),
                      ),
                      child: MobileScanner(
                        controller: _controller,
                        onDetect: (capture) {
                          for (final barcode in capture.barcodes) {
                            if (barcode.rawValue != null) {
                              _handleRawBarcode(barcode.rawValue);
                              break;
                            }
                          }
                        },
                        errorBuilder: (context, error) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.all(t.space4),
                              child: AppStatePanel(
                                kind: AppFeedbackKind.error,
                                title: 'Camera permission needed',
                                message:
                                    'Allow camera access to scan a room QR code, or enter the 6-character code manually.',
                                actionLabel: 'Enter code manually',
                                onAction: () async {
                                  Navigator.of(context).pop();
                                  await showJoinCodeSheet(context, ref);
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: t.space4),
                AppButton(
                  label: 'Enter code manually instead',
                  variant: AppButtonVariant.secondary,
                  expanded: true,
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await showJoinCodeSheet(context, ref);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
