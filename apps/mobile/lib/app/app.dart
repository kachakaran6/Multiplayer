import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/config/app_config.dart';
import '../core/routing/deep_link_parser.dart';
import '../core/theme/app_theme_builder.dart';
import '../core/theme/theme_controller.dart';
import '../features/rooms/presentation/room_controller.dart';
import 'router/app_router.dart';

class PlayroomApp extends ConsumerStatefulWidget {
  const PlayroomApp({super.key, this.router});

  final GoRouter? router;

  @override
  ConsumerState<PlayroomApp> createState() => _PlayroomAppState();
}

class _PlayroomAppState extends ConsumerState<PlayroomApp> {
  late final GoRouter _router = widget.router ?? createAppRouter();
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    if (kIsWeb) return;
    try {
      final appLinks = AppLinks();
      final initial = await appLinks.getInitialLink();
      if (initial != null) {
        await _handleIncomingUri(initial);
      }
      _linkSub = appLinks.uriLinkStream.listen((uri) {
        _handleIncomingUri(uri);
      });
    } catch (_) {
      // Ignore in headless test environments without platform channels.
    }
  }

  Future<void> _handleIncomingUri(Uri uri) async {
    final code = DeepLinkParser.extractRoomCode(uri.toString());
    if (code == null || !mounted) return;
    final room = await ref.read(roomControllerProvider.notifier).joinRoom(code);
    if (room != null && mounted) {
      _router.go('${AppRoutes.gameBase}/${room.code}');
    }
  }

  @override
  void dispose() {
    _linkSub?.cancel();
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
      theme: AppThemeBuilder.build(
        settings.visualTheme,
        Brightness.light,
        settings.accentColor,
      ),
      darkTheme: AppThemeBuilder.build(
        settings.visualTheme,
        Brightness.dark,
        settings.accentColor,
      ),
      routerConfig: _router,
    );
  }
}
