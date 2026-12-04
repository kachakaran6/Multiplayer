import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/router/app_router.dart';
import '../../../core/theme/app_theme_tokens.dart';
import '../../../core/theme/paper_material.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_controller.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  const OtpVerifyScreen({super.key});

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _otpController = TextEditingController();
  Timer? _timer;
  int _resendCooldown = 60;
  int _expiryRemaining = 300;
  String? _localError;

  @override
  void initState() {
    super.initState();
    final pending = ref.read(authControllerProvider).pendingOtp;
    _resendCooldown = pending?.resendAfterSeconds ?? 60;
    _expiryRemaining = pending?.expiresInSeconds ?? 300;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_resendCooldown > 0) _resendCooldown--;
        if (_expiryRemaining > 0) _expiryRemaining--;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _otpController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _localError = 'Enter all 6 digits from your email.');
      return;
    }
    setState(() => _localError = null);

    final ok = await ref.read(authControllerProvider.notifier).verifyOtp(code);
    if (ok && mounted) {
      AppToast.show(context, message: 'Signed in successfully.');
      context.go(AppRoutes.profile);
    }
  }

  Future<void> _resend() async {
    final email = ref.read(authControllerProvider).pendingOtp?.email;
    if (email == null) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .requestOtp(email);
    if (ok && mounted) {
      final pending = ref.read(authControllerProvider).pendingOtp;
      setState(() {
        _resendCooldown = pending?.resendAfterSeconds ?? 60;
        _expiryRemaining = pending?.expiresInSeconds ?? 300;
        _otpController.clear();
      });
      AppToast.show(context, message: 'A new code has been sent.');
    }
  }

  String _formatSeconds(int total) {
    final mins = (total ~/ 60).toString().padLeft(2, '0');
    final secs = (total % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final auth = ref.watch(authControllerProvider);
    final email = auth.pendingOtp?.email ?? 'your email';

    return Scaffold(
      appBar: AppBar(title: const Text('Verify code')),
      body: PaperGrainOverlay(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: EdgeInsets.all(t.space4),
                children: [
                  Text(
                    'VERIFICATION PASS',
                    style: t.captionStyle.copyWith(
                      color: t.accent,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: t.space2),
                  Text('Check your inbox', style: t.displayStyle),
                  SizedBox(height: t.space2),
                  Text(
                    'Enter the 6-digit code sent to $email.',
                    style: t.bodyStyle.copyWith(color: t.textSecondary),
                  ),
                  const EditorialRule(),
                  AppSurface(
                    variant: AppSurfaceVariant.raised,
                    padding: EdgeInsets.all(t.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppOtpInput(
                          controller: _otpController,
                          errorText: _localError ?? auth.errorMessage,
                          enabled: !auth.isLoading,
                          onCompleted: (_) => _verify(),
                        ),
                        SizedBox(height: t.space4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: _expiryRemaining == 0
                                  ? t.danger
                                  : t.textSecondary,
                            ),
                            SizedBox(width: t.space1 + 2),
                            Text(
                              _expiryRemaining > 0
                                  ? 'Code expires in ${_formatSeconds(_expiryRemaining)}'
                                  : 'Code expired. Request a new code.',
                              style: t.tabularNumericBody.copyWith(
                                fontSize: 13,
                                color: _expiryRemaining == 0
                                    ? t.danger
                                    : t.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: t.space4),
                        AppButton(
                          label: 'Verify and continue',
                          isLoading: auth.isLoading,
                          expanded: true,
                          size: AppButtonSize.lg,
                          trailingIcon: Icons.verified_user_outlined,
                          onPressed: _verify,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: t.space4),
                  AppButton(
                    label: _resendCooldown > 0
                        ? 'Resend code in ${_resendCooldown}s'
                        : 'Resend code',
                    variant: AppButtonVariant.outline,
                    expanded: true,
                    onPressed: _resendCooldown == 0 && !auth.isLoading
                        ? _resend
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
