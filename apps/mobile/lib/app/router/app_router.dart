import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme_tokens.dart';
import '../../features/auth/presentation/otp_verify_screen.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/leaderboard/presentation/leaderboard_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/rooms/presentation/qr_scanner_screen.dart';
import '../../features/rooms/presentation/waiting_room_screen.dart';
import '../../features/settings/presentation/component_gallery_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/tic_tac_toe/presentation/game_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/';
  static const String rankings = '/rankings';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String gallery = '/gallery';
  static const String signIn = '/auth/sign-in';
  static const String otpVerify = '/auth/verify';
  static const String roomBase = '/room';
  static const String scanQr = '/scan';
  static const String gameBase = '/game';
}

GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.rankings,
                builder: (context, state) => const LeaderboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.gallery,
        builder: (context, state) => const ComponentGalleryScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerify,
        builder: (context, state) => const OtpVerifyScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.roomBase}/:code',
        builder: (context, state) =>
            WaitingRoomScreen(roomCode: state.pathParameters['code'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.scanQr,
        builder: (context, state) => const QrScannerScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.gameBase}/:code',
        builder: (context, state) =>
            GameScreen(roomCode: state.pathParameters['code'] ?? ''),
      ),
    ],
  );
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return Scaffold(
      body: SafeArea(child: navigationShell),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: t.paperSurface,
          border: Border(
            top: BorderSide(color: t.border, width: t.borderWidth),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          backgroundColor: t.paperSurface,
          indicatorColor: t.accent.withValues(alpha: 0.14),
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.sports_esports_outlined, color: t.textSecondary),
              selectedIcon: Icon(Icons.sports_esports_rounded, color: t.accent),
              label: 'Play',
            ),
            NavigationDestination(
              icon: Icon(Icons.leaderboard_outlined, color: t.textSecondary),
              selectedIcon: Icon(Icons.leaderboard_rounded, color: t.accent),
              label: 'Rankings',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded, color: t.textSecondary),
              selectedIcon: Icon(Icons.person_rounded, color: t.accent),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
