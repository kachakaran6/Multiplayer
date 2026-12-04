import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_controller.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _emailController = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _localError = 'Enter a valid email address.');
      return;
    }
    setState(() => _localError = null);
    final ok = await ref
        .read(authControllerProvider.notifier)
        .requestOtp(email);
    if (ok && mounted) {
      context.push(AppRoutes.otpVerify);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final auth = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: ListView(
        padding: EdgeInsets.all(t.space4),
        children: [
          Text('Keep your stats and match history', style: t.headlineStyle),
          SizedBox(height: t.space2),
          Text(
            'Enter your email and we will send a 6-digit verification code. No password needed.',
            style: t.bodyStyle.copyWith(color: t.textSecondary),
          ),
          SizedBox(height: t.space5),
          AppSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Email address',
                  controller: _emailController,
                  hintText: 'you@example.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.send,
                  errorText: _localError ?? auth.errorMessage,
                  autofocus: true,
                  onSubmitted: (_) => _submit(),
                ),
                SizedBox(height: t.space4),
                AppButton(
                  label: 'Send verification code',
                  isLoading: auth.isLoading,
                  expanded: true,
                  size: AppButtonSize.lg,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
          SizedBox(height: t.space4),
          AppButton(
            label: 'Continue as guest instead',
            variant: AppButtonVariant.tertiary,
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}
