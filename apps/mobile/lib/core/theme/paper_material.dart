import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'app_theme_tokens.dart';

/// Layered physical elevation shadow presets derived from [AppThemeTokens].
class PaperDepth {
  const PaperDepth._();

  static List<BoxShadow> raised(AppThemeTokens t) => [
    BoxShadow(
      color: t.shadowAmbient,
      offset: const Offset(0, 6),
      blurRadius: 14,
      spreadRadius: -2,
    ),
    BoxShadow(
      color: t.shadowKey,
      offset: Offset(0, t.elevationRaised),
      blurRadius: 3,
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> floating(AppThemeTokens t) => [
    BoxShadow(
      color: t.shadowAmbient,
      offset: const Offset(0, 12),
      blurRadius: 24,
      spreadRadius: -4,
    ),
    BoxShadow(
      color: t.shadowKey,
      offset: Offset(0, t.elevationFloating * 0.5),
      blurRadius: 6,
      spreadRadius: 0,
    ),
  ];
}

/// Imperceptible procedural paper grain overlay for authentic stationery feel
/// without inflating bundle size or hurting text contrast.
class PaperGrainOverlay extends StatelessWidget {
  const PaperGrainOverlay({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    if (!enabled || t.paperGrainOpacity <= 0) {
      return child;
    }

    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _PaperGrainPainter(
                  grainColor:
                      (t.brightness == Brightness.light
                              ? const Color(0xFF2B231A)
                              : const Color(0xFFF5EFE6))
                          .withValues(alpha: t.paperGrainOpacity),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PaperGrainPainter extends CustomPainter {
  const _PaperGrainPainter({required this.grainColor});

  final Color grainColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()..color = grainColor;
    final rng = math.Random(42);
    final area = size.width * size.height;
    final count = (area / 220).clamp(180, 1400).toInt();

    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final radius = rng.nextBool() ? 0.65 : 0.9;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PaperGrainPainter oldDelegate) {
    return oldDelegate.grainColor != grainColor;
  }
}
