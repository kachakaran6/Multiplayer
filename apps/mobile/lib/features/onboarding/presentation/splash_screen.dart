import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/paper_material.dart';
import '../../../core/widgets/widgets.dart';

/// Editorial stationery splash screen displaying the tabletop emblem,
/// edition colophon, and immediate continuation affordance.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.autoAdvance = true});

  final bool autoAdvance;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.autoAdvance) {
      _timer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) {
          context.go(AppRoutes.home);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);

    return Scaffold(
      backgroundColor: t.background,
      body: PaperGrainOverlay(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: EdgeInsets.all(t.space6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    AppSurface(
                      variant: AppSurfaceVariant.raised,
                      padding: EdgeInsets.all(t.space5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: t.recessedSurface,
                              borderRadius: BorderRadius.circular(t.radiusMd),
                              border: Border.all(
                                color: t.borderStrong,
                                width: t.borderWidth,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'X',
                                  style: t.headlineStyle.copyWith(
                                    color: t.playerX,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 28,
                                  margin: EdgeInsets.symmetric(
                                    horizontal: t.space2,
                                  ),
                                  color: t.borderStrong,
                                ),
                                Text(
                                  'O',
                                  style: t.headlineStyle.copyWith(
                                    color: t.playerO,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: t.space4),
                          Text(
                            AppConfig.appName,
                            style: t.displayStyle,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: t.space2),
                          Text(
                            'PAPER & TABLETOP EDITION',
                            style: t.captionStyle.copyWith(
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    AppButton(
                      label: 'Enter playroom',
                      variant: AppButtonVariant.secondary,
                      size: AppButtonSize.md,
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: () {
                        _timer?.cancel();
                        context.go(AppRoutes.home);
                      },
                    ),
                    SizedBox(height: t.space4),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
