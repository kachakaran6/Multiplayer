import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppThemeTokens.of(context);
    final auth = ref.watch(authControllerProvider);
    final identity = auth.identity;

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
              PlayerIdentityRow(
                displayName: identity.displayName,
                subtitle: identity.isRegistered
                    ? (identity.email ?? 'Verified account')
                    : 'Playing locally without an account',
                badgeText: identity.isRegistered ? 'Verified' : 'Guest',
                isGuest: identity.isGuest,
                trailing: AppIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit display name',
                  onPressed: () =>
                      _showEditNameSheet(context, ref, identity.displayName),
                ),
              ),
              SizedBox(height: t.space4),
              if (identity.isGuest) ...[
                Text(
                  'Keep your stats and match history across devices with passwordless email sign-in.',
                  style: t.bodyStyle.copyWith(color: t.textSecondary),
                ),
                SizedBox(height: t.space4),
                AppButton(
                  label: 'Create free account',
                  expanded: true,
                  onPressed: () => context.push(AppRoutes.signIn),
                ),
              ] else ...[
                AppButton(
                  label: 'Sign out',
                  variant: AppButtonVariant.secondary,
                  expanded: true,
                  isLoading: auth.isLoading,
                  onPressed: () async {
                    final confirm = await showAppDialog<bool>(
                      context: context,
                      title: 'Sign out?',
                      message:
                          'You can keep playing as a guest and sign back in anytime with your email.',
                      confirmLabel: 'Sign out',
                      cancelLabel: 'Cancel',
                    );
                    if (confirm == true) {
                      await ref.read(authControllerProvider.notifier).logout();
                    }
                  },
                ),
              ],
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

  void _showEditNameSheet(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) {
    final controller = TextEditingController(text: currentName);
    showAppBottomSheet<void>(
      context: context,
      title: 'Display name',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Nickname',
            controller: controller,
            maxLength: 24,
            autofocus: true,
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Save name',
            expanded: true,
            onPressed: () async {
              final ok = await ref
                  .read(authControllerProvider.notifier)
                  .updateDisplayName(controller.text);
              if (ok && context.mounted) {
                Navigator.of(context).pop();
                AppToast.show(context, message: 'Display name updated.');
              }
            },
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}
