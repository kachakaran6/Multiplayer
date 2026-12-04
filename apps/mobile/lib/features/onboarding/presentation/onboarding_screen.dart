import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/paper_material.dart';
import '../../../core/widgets/widgets.dart';

/// Optional, non-blocking field guide introducing guest tabletop play,
/// room codes/QR invitations, and optional verified rankings.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _folios = <_OnboardingFolio>[
    _OnboardingFolio(
      indexLabel: '01 / 03',
      eyebrow: 'IMMEDIATE PLAY',
      title: 'Pull up a chair, no account required.',
      body:
          'Open a live two-player board in seconds as a guest. Invite a friend at the next table or across the world.',
      icon: Icons.grid_3x3_rounded,
      footnote: 'Guest sessions work everywhere without forced sign-up.',
    ),
    _OnboardingFolio(
      indexLabel: '02 / 03',
      eyebrow: 'TABLE INVITATION',
      title: 'Share a crisp 6-character code or QR.',
      body:
          'Every match receives a scannable tabletop pass. Hand your phone over, copy the code, or send the link directly.',
      icon: Icons.qr_code_2_rounded,
      footnote: 'Real-time synchronization handles turns cleanly.',
    ),
    _OnboardingFolio(
      indexLabel: '03 / 03',
      eyebrow: 'PLAYER LEDGER',
      title: 'Verify with email anytime to track your record.',
      body:
          'Sign in with a passwordless 6-digit email code whenever you want to keep match history, statistics, and standings.',
      icon: Icons.menu_book_outlined,
      footnote:
          'Switch between Ivory Editorial, Graphite Press, and Soft Clay.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextOrStart() {
    if (_pageIndex < _folios.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final isLast = _pageIndex == _folios.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text('${AppConfig.appName} Guide'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: t.space3),
            child: AppButton(
              label: 'Skip',
              variant: AppButtonVariant.tertiary,
              size: AppButtonSize.sm,
              onPressed: () => context.go(AppRoutes.home),
            ),
          ),
        ],
      ),
      body: PaperGrainOverlay(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: EdgeInsets.all(t.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _folios.length,
                        onPageChanged: (index) =>
                            setState(() => _pageIndex = index),
                        itemBuilder: (context, index) {
                          final folio = _folios[index];
                          return Center(
                            child: SingleChildScrollView(
                              child: AppSurface(
                                variant: AppSurfaceVariant.raised,
                                padding: EdgeInsets.all(t.space5),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            folio.eyebrow,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: t.captionStyle.copyWith(
                                              color: t.accent,
                                              letterSpacing: 1.4,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: t.space2),
                                        Text(
                                          folio.indexLabel,
                                          style: t.tabularNumericBody.copyWith(
                                            color: t.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: t.space4),
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: t.recessedSurface,
                                        borderRadius: BorderRadius.circular(
                                          t.radiusSm,
                                        ),
                                        border: Border.all(
                                          color: t.borderStrong,
                                          width: t.borderWidth,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        folio.icon,
                                        size: 28,
                                        color: t.accent,
                                      ),
                                    ),
                                    SizedBox(height: t.space4),
                                    Text(folio.title, style: t.headlineStyle),
                                    SizedBox(height: t.space3),
                                    Text(
                                      folio.body,
                                      style: t.bodyStyle.copyWith(
                                        color: t.textSecondary,
                                        height: 1.5,
                                      ),
                                    ),
                                    const EditorialRule(),
                                    Text(
                                      folio.footnote,
                                      style: t.captionStyle.copyWith(
                                        color: t.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: t.space4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_folios.length, (i) {
                        final selected = i == _pageIndex;
                        return AnimatedContainer(
                          duration: t.fastDuration,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: selected ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: selected ? t.accent : t.borderStrong,
                            borderRadius: BorderRadius.circular(t.radiusPill),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: t.space4),
                    Row(
                      children: [
                        if (_pageIndex > 0) ...[
                          AppButton(
                            label: 'Back',
                            variant: AppButtonVariant.outline,
                            onPressed: () {
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                              );
                            },
                          ),
                          SizedBox(width: t.space3),
                        ],
                        Expanded(
                          child: AppButton(
                            label: isLast ? 'Start playing' : 'Next folio',
                            variant: isLast
                                ? AppButtonVariant.gameAction
                                : AppButtonVariant.primary,
                            size: AppButtonSize.lg,
                            expanded: true,
                            trailingIcon: isLast
                                ? Icons.play_arrow_rounded
                                : Icons.arrow_forward_rounded,
                            onPressed: _nextOrStart,
                          ),
                        ),
                      ],
                    ),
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

class _OnboardingFolio {
  const _OnboardingFolio({
    required this.indexLabel,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.icon,
    required this.footnote,
  });

  final String indexLabel;
  final String eyebrow;
  final String title;
  final String body;
  final IconData icon;
  final String footnote;
}
