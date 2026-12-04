import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme_models.dart';
import '../../../core/theme/app_theme_tokens.dart';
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
      body: ListView(
        padding: EdgeInsets.all(t.space4),
        children: [
          Text('Visual theme', style: t.titleStyle),
          SizedBox(height: t.space1),
          Text(
            'Choose the visual style across every game and screen.',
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
                    : AppSurfaceVariant.standard,
                borderColor: selected ? t.accent : t.border,
                onTap: () => notifier.setVisualTheme(theme),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: preview.background,
                        borderRadius: BorderRadius.circular(preview.radiusSm),
                        border: Border.all(color: preview.border, width: 1.5),
                      ),
                      child: Center(
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: preview.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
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
          SizedBox(height: t.space4),
          Text('Appearance', style: t.titleStyle),
          SizedBox(height: t.space3),
          Row(
            children: AppAppearance.values.map((mode) {
              final selected = settings.appearance == mode;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: mode == AppAppearance.values.last ? 0 : t.space2,
                  ),
                  child: AppButton(
                    label: mode.label,
                    variant: selected
                        ? AppButtonVariant.primary
                        : AppButtonVariant.secondary,
                    size: AppButtonSize.sm,
                    onPressed: () => notifier.setAppearance(mode),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: t.space5),
          Text('Feedback', style: t.titleStyle),
          SizedBox(height: t.space3),
          AppSurface(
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
                Padding(
                  padding: EdgeInsets.symmetric(vertical: t.space2),
                  child: const Divider(),
                ),
                _PreferenceSwitchRow(
                  title: 'Sound effects',
                  subtitle: 'Optional board and result tones',
                  value: settings.soundEnabled,
                  onChanged: notifier.setSoundEnabled,
                ),
              ],
            ),
          ),
          SizedBox(height: t.space5),
          Text('Resources', style: t.titleStyle),
          SizedBox(height: t.space2),
          AppSurface(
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
              '${AppConfig.appName} • Phase 1 Foundation',
              style: t.captionStyle,
            ),
          ),
        ],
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
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.labelStyle),
              const SizedBox(height: 2),
              Text(subtitle, style: t.captionStyle),
            ],
          ),
        ),
        SizedBox(width: t.space3),
        Switch.adaptive(
          value: value,
          activeTrackColor: t.accent,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
