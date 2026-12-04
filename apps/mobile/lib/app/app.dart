import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme_builder.dart';
import '../core/theme/theme_controller.dart';
import 'router/app_router.dart';

class PlayroomApp extends ConsumerStatefulWidget {
  const PlayroomApp({super.key, this.router});

  final GoRouter? router;

  @override
  ConsumerState<PlayroomApp> createState() => _PlayroomAppState();
}

class _PlayroomAppState extends ConsumerState<PlayroomApp> {
  late final GoRouter _router = widget.router ?? createAppRouter();

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(themeSettingsProvider);

    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      themeMode: settings.appearance.themeMode,
      theme: AppThemeBuilder.build(settings.visualTheme, Brightness.light),
      darkTheme: AppThemeBuilder.build(settings.visualTheme, Brightness.dark),
      routerConfig: _router,
    );
  }
}
