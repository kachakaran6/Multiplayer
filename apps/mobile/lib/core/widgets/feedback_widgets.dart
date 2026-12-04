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
      AppFeedbackKind.empty => (Icons.menu_book_outlined, t.textSecondary),
      AppFeedbackKind.error => (Icons.error_outline_rounded, t.danger),
      AppFeedbackKind.offline => (Icons.wifi_off_rounded, t.warning),
    };

    return AppSurface(
      variant: AppSurfaceVariant.paper,
      padding: EdgeInsets.all(t.space5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (kind == AppFeedbackKind.loading)
            SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(t.accent),
              ),
            )
          else
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: t.recessedSurface,
                borderRadius: BorderRadius.circular(t.radiusSm),
                border: Border.all(color: t.border, width: t.borderWidth),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: tone, size: 22),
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
        color: t.recessedSurface,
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
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? t.danger : t.raisedSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(t.radiusSm),
            side: BorderSide(
              color: isError ? t.danger : t.borderStrong,
              width: t.borderWidth,
            ),
          ),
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
        backgroundColor: t.raisedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radiusMd),
          side: BorderSide(color: t.borderStrong, width: t.borderWidth),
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
              variant: AppButtonVariant.outline,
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
    backgroundColor: t.paperSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(t.radiusLg)),
      side: BorderSide(color: t.borderStrong, width: t.borderWidth),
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
                    color: t.borderStrong,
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
