import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/widgets/widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return ListView(
      padding: EdgeInsets.all(t.space4),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Profile',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.displayStyle,
              ),
            ),
            AppIconButton(
              icon: Icons.tune_rounded,
              tooltip: 'Settings',
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
        SizedBox(height: t.space4),
        AppSurface(
          variant: AppSurfaceVariant.hero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PlayerIdentityRow(
                displayName: 'Guest Player',
                subtitle: 'Playing locally without an account',
                badgeText: 'Guest',
                isGuest: true,
              ),
              SizedBox(height: t.space4),
              Text(
                'Keep your stats and match history across devices with passwordless email sign-in.',
                style: t.bodyStyle.copyWith(color: t.textSecondary),
              ),
              SizedBox(height: t.space4),
              AppButton(
                label: 'Create free account',
                expanded: true,
                onPressed: () {
                  AppToast.show(
                    context,
                    message: 'Email OTP sign-in arrives in Phase 2.',
                  );
                },
              ),
            ],
          ),
        ),
        SizedBox(height: t.space5),
        Text('Match history', style: t.titleStyle),
        SizedBox(height: t.space2),
        const AppStatePanel(
          kind: AppFeedbackKind.empty,
          title: 'No matches yet',
          message: 'Your matches will appear here after you play.',
        ),
      ],
    );
  }
}
