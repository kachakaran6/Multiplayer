import 'package:flutter/material.dart';
import '../theme/app_theme_tokens.dart';
import 'app_button.dart';
import 'app_surface.dart';

enum AppFeedbackKind { loading, empty, error, offline }

class AppStatePanel extends StatelessWidget {
  const AppStatePanel({
    super.key,
    required this.kind,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final AppFeedbackKind kind;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final (IconData icon, Color tone) = switch (kind) {
      AppFeedbackKind.loading => (Icons.hourglass_top_rounded, t.accent),
      AppFeedbackKind.empty => (Icons.inbox_rounded, t.textSecondary),
      AppFeedbackKind.error => (Icons.error_outline_rounded, t.danger),
      AppFeedbackKind.offline => (Icons.wifi_off_rounded, t.warning),
    };

    return AppSurface(
      variant: AppSurfaceVariant.standard,
      padding: EdgeInsets.all(t.space5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (kind == AppFeedbackKind.loading)
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(t.accent),
              ),
            )
          else
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(t.radiusSm),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: tone, size: 24),
            ),
          SizedBox(height: t.space3),
          Text(title, textAlign: TextAlign.center, style: t.titleStyle),
          SizedBox(height: t.space1),
          Text(
            message,
            textAlign: TextAlign.center,
            style: t.bodyStyle.copyWith(color: t.textSecondary),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: t.space4),
            AppButton(
              label: actionLabel!,
              variant: AppButtonVariant.secondary,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    this.height = 18,
    this.width = double.infinity,
    this.borderRadius,
  });

  final double height;
  final double width;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: t.surfaceSubtle,
        borderRadius: BorderRadius.circular(borderRadius ?? t.radiusXs),
      ),
    );
  }
}

class AppToast {
  const AppToast._();

  static void show(
    BuildContext context, {
    required String message,
    bool isError = false,
  }) {
    final t = AppThemeTokens.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? t.danger : t.surfaceElevated,
          content: Text(
            message,
            style: t.bodyStyle.copyWith(
              color: isError ? Colors.white : t.textPrimary,
            ),
          ),
        ),
      );
  }
}

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool isDestructive = false,
}) {
  final t = AppThemeTokens.of(context);
  return showDialog<T>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: t.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radiusMd),
          side: BorderSide(color: t.border, width: t.borderWidth),
        ),
        title: Text(title, style: t.headlineStyle),
        content: Text(
          message,
          style: t.bodyStyle.copyWith(color: t.textSecondary),
        ),
        actions: [
          if (cancelLabel != null)
            AppButton(
              label: cancelLabel,
              variant: AppButtonVariant.tertiary,
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
          AppButton(
            label: confirmLabel,
            variant: isDestructive
                ? AppButtonVariant.destructive
                : AppButtonVariant.primary,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );
}

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
}) {
  final t = AppThemeTokens.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: t.surfaceElevated,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(t.radiusLg)),
      side: BorderSide(color: t.border, width: t.borderWidth),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            t.space4,
            t.space3,
            t.space4,
            t.space4 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: t.border,
                    borderRadius: BorderRadius.circular(t.radiusPill),
                  ),
                ),
              ),
              SizedBox(height: t.space3),
              Text(title, style: t.headlineStyle),
              SizedBox(height: t.space4),
              child,
            ],
          ),
        ),
      );
    },
  );
}
