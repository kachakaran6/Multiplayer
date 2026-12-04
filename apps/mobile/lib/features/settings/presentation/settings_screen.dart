import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme_models.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/paper_material.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/theme/theme_palettes.dart';
import '../../../core/widgets/widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppThemeTokens.of(context);
    final settings = ref.watch(themeSettingsProvider);
    final notifier = ref.read(themeSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: PaperGrainOverlay(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: ListView(
              padding: EdgeInsets.all(t.space4),
              children: [
                Text(
                  'EDITIONS & MATERIALS',
                  style: t.captionStyle.copyWith(
                    color: t.accent,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: t.space1),
                Text('Visual theme', style: t.headlineStyle),
                SizedBox(height: t.space1),
                Text(
                  'Select a paper stock & tactile palette across every game and screen.',
                  style: t.bodyStyle.copyWith(color: t.textSecondary),
                ),
                SizedBox(height: t.space3),
                ...AppVisualTheme.values.map((theme) {
                  final selected = settings.visualTheme == theme;
                  final preview = ThemePalettes.resolve(theme, t.brightness);
                  return Padding(
                    padding: EdgeInsets.only(bottom: t.space3),
                    child: AppSurface(
                      variant: selected
                          ? AppSurfaceVariant.hero
                          : AppSurfaceVariant.paper,
                      borderColor: selected ? t.accent : t.border,
                      onTap: () => notifier.setVisualTheme(theme),
                      child: Row(
                        children: [
                          _ThemeSwatchSample(preview: preview),
                          SizedBox(width: t.space3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(theme.label, style: t.titleStyle),
                                const SizedBox(height: 2),
                                Text(theme.description, style: t.captionStyle),
                              ],
                            ),
                          ),
                          Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: selected ? t.accent : t.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const EditorialRule(label: 'Light & Dark Mode'),
                Text('Appearance', style: t.titleStyle),
                SizedBox(height: t.space3),
                Row(
                  children: AppAppearance.values.map((mode) {
                    final selected = settings.appearance == mode;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: mode == AppAppearance.values.last
                              ? 0
                              : t.space2,
                        ),
                        child: AppButton(
                          label: mode.label,
                          variant: selected
                              ? AppButtonVariant.primary
                              : AppButtonVariant.outline,
                          size: AppButtonSize.sm,
                          onPressed: () => notifier.setAppearance(mode),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const EditorialRule(label: 'Tactile Feedback'),
                Text('Feedback', style: t.titleStyle),
                SizedBox(height: t.space3),
                AppSurface(
                  variant: AppSurfaceVariant.paper,
                  padding: EdgeInsets.symmetric(
                    horizontal: t.space4,
                    vertical: t.space3,
                  ),
                  child: Column(
                    children: [
                      _PreferenceSwitchRow(
                        title: 'Haptics',
                        subtitle: 'Subtle tap feedback during play',
                        value: settings.hapticsEnabled,
                        onChanged: notifier.setHapticsEnabled,
                      ),
                      const EditorialRule(spacing: 8),
                      _PreferenceSwitchRow(
                        title: 'Sound effects',
                        subtitle: 'Optional board and result tones',
                        value: settings.soundEnabled,
                        onChanged: notifier.setSoundEnabled,
                      ),
                    ],
                  ),
                ),
                const EditorialRule(label: 'Resources'),
                AppSurface(
                  variant: AppSurfaceVariant.paper,
                  onTap: () => context.push(AppRoutes.onboarding),
                  child: Row(
                    children: [
                      Icon(Icons.menu_book_outlined, color: t.accent),
                      SizedBox(width: t.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Playroom guide', style: t.labelStyle),
                            Text(
                              'View onboarding overview & table invite rules',
                              style: t.captionStyle,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: t.textSecondary),
                    ],
                  ),
                ),
                SizedBox(height: t.space3),
                AppSurface(
                  variant: AppSurfaceVariant.paper,
                  onTap: () => context.push(AppRoutes.gallery),
                  child: Row(
                    children: [
                      Icon(Icons.palette_outlined, color: t.accent),
                      SizedBox(width: t.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Component Gallery', style: t.labelStyle),
                            Text(
                              'Inspect all shared components across 6 theme/mode combos',
                              style: t.captionStyle,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: t.textSecondary),
                    ],
                  ),
                ),
                SizedBox(height: t.space5),
                Center(
                  child: Text(
                    '${AppConfig.appName} • Paper & Tactile 3D Design',
                    style: t.captionStyle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Multi-layer material swatch showing paper background, raised plaque, accent,
/// and secondary ink color for each visual theme.
class _ThemeSwatchSample extends StatelessWidget {
  const _ThemeSwatchSample({required this.preview});

  final AppThemeTokens preview;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: preview.background,
        borderRadius: BorderRadius.circular(preview.radiusSm),
        border: Border.all(color: preview.borderStrong, width: 1.5),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: preview.raisedSurface,
          borderRadius: BorderRadius.circular(preview.radiusXs),
          border: Border.all(color: preview.border, width: 1),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: preview.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: preview.secondaryAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreferenceSwitchRow extends StatelessWidget {
  const _PreferenceSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: t.labelStyle),
      subtitle: Text(subtitle, style: t.captionStyle),
      value: value,
      activeThumbColor: t.accentForeground,
      activeTrackColor: t.accent,
      onChanged: onChanged,
    );
  }
}
