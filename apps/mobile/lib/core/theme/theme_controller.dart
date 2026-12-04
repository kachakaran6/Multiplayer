import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme_models.dart';

@immutable
class ThemeSettingsState {
  const ThemeSettingsState({
    this.visualTheme = AppVisualTheme.ivoryEditorial,
    this.appearance = AppAppearance.system,
    this.accentColor = AppAccentColor.royalBlue,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
  });

  final AppVisualTheme visualTheme;
  final AppAppearance appearance;
  final AppAccentColor accentColor;
  final bool hapticsEnabled;
  final bool soundEnabled;

  ThemeSettingsState copyWith({
    AppVisualTheme? visualTheme,
    AppAppearance? appearance,
    AppAccentColor? accentColor,
    bool? hapticsEnabled,
    bool? soundEnabled,
  }) {
    return ThemeSettingsState(
      visualTheme: visualTheme ?? this.visualTheme,
      appearance: appearance ?? this.appearance,
      accentColor: accentColor ?? this.accentColor,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

class ThemeSettingsNotifier extends Notifier<ThemeSettingsState> {
  static const _themeKey = 'playroom.visual_theme';
  static const _appearanceKey = 'playroom.appearance';
  static const _accentKey = 'playroom.accent_color';
  static const _hapticsKey = 'playroom.haptics_enabled';
  static const _soundKey = 'playroom.sound_enabled';

  @override
  ThemeSettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (prefs == null) {
      return const ThemeSettingsState();
    }
    return ThemeSettingsState(
      visualTheme: AppVisualTheme.fromId(prefs.getString(_themeKey)),
      appearance: AppAppearance.fromId(prefs.getString(_appearanceKey)),
      accentColor: AppAccentColor.fromId(prefs.getString(_accentKey)),
      hapticsEnabled: prefs.getBool(_hapticsKey) ?? true,
      soundEnabled: prefs.getBool(_soundKey) ?? false,
    );
  }

  Future<void> setVisualTheme(AppVisualTheme theme) async {
    state = state.copyWith(visualTheme: theme);
    await ref.read(sharedPreferencesProvider)?.setString(_themeKey, theme.id);
  }

  Future<void> setAppearance(AppAppearance appearance) async {
    state = state.copyWith(appearance: appearance);
    await ref
        .read(sharedPreferencesProvider)
        ?.setString(_appearanceKey, appearance.id);
  }

  Future<void> setAccentColor(AppAccentColor accent) async {
    state = state.copyWith(accentColor: accent);
    await ref.read(sharedPreferencesProvider)?.setString(_accentKey, accent.id);
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    state = state.copyWith(hapticsEnabled: enabled);
    await ref.read(sharedPreferencesProvider)?.setBool(_hapticsKey, enabled);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    state = state.copyWith(soundEnabled: enabled);
    await ref.read(sharedPreferencesProvider)?.setBool(_soundKey, enabled);
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettingsState>(
      ThemeSettingsNotifier.new,
    );
