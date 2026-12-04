import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme_tokens.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.errorText,
    this.helperText,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.maxLength,
    this.inputFormatters,
    this.autofocus = false,
    this.textStyle,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? errorText;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: t.labelStyle.copyWith(
            color: t.textPrimary,
            letterSpacing: 0.25,
          ),
        ),
        SizedBox(height: t.space2),
        DecoratedBox(
          decoration: BoxDecoration(
            color: enabled ? t.recessedSurface : t.secondarySurface,
            borderRadius: BorderRadius.circular(t.radiusSm),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: t.highlightEdge.withValues(alpha: 0.65),
                      offset: const Offset(0, 1),
                      blurRadius: 0,
                    ),
                  ]
                : const [],
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
            autofocus: autofocus,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: (textStyle ?? t.bodyStyle).copyWith(
              color: enabled ? t.textPrimary : t.textDisabled,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: hintText,
              hintStyle: t.bodyStyle.copyWith(color: t.textDisabled),
              filled: false,
              prefixIcon: prefixIcon != null
                  ? Icon(
                      prefixIcon,
                      size: 19,
                      color: hasError ? t.danger : t.textSecondary,
                    )
                  : null,
              suffixIcon: suffix,
              contentPadding: EdgeInsets.symmetric(
                horizontal: t.space4,
                vertical: t.space3 + 2,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radiusSm),
                borderSide: BorderSide(
                  color: hasError ? t.danger : t.borderStrong,
                  width: t.borderWidth,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radiusSm),
                borderSide: BorderSide(
                  color: hasError ? t.danger : t.focus,
                  width: t.borderWidth + 0.8,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(t.radiusSm),
                borderSide: BorderSide(color: t.divider, width: t.borderWidth),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          SizedBox(height: t.space1),
          Text(errorText!, style: t.captionStyle.copyWith(color: t.danger)),
        ] else if (helperText != null) ...[
          SizedBox(height: t.space1),
          Text(
            helperText!,
            style: t.captionStyle.copyWith(color: t.textSecondary),
          ),
        ],
      ],
    );
  }
}

class _UppercaseCodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cleaned = newValue.text.toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );
    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cleaned.length),
    );
  }
}

class AppCodeInput extends StatelessWidget {
  const AppCodeInput({
    super.key,
    required this.controller,
    this.label = 'Room code',
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    return AppTextField(
      label: label,
      controller: controller,
      hintText: 'ABC234',
      errorText: errorText,
      helperText: 'Enter the 6-character invitation code.',
      prefixIcon: Icons.tag_rounded,
      maxLength: 6,
      enabled: enabled,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.go,
      inputFormatters: [_UppercaseCodeFormatter()],
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textStyle: t.tabularNumericTitle.copyWith(letterSpacing: 3.5),
      suffix: controller.text.isNotEmpty
          ? IconButton(
              tooltip: 'Clear code',
              onPressed: () {
                controller.clear();
                onChanged?.call('');
              },
              icon: Icon(Icons.close_rounded, size: 18, color: t.textSecondary),
            )
          : null,
    );
  }
}

/// Recessed six-digit letterpress verification well.
class AppOtpInput extends StatelessWidget {
  const AppOtpInput({
    super.key,
    required this.controller,
    this.length = 6,
    this.errorText,
    this.onChanged,
    this.onCompleted,
    this.enabled = true,
  });

  final TextEditingController controller;
  final int length;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = AppThemeTokens.of(context);
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: '$length digit verification code',
          child: Stack(
            alignment: Alignment.center,
            children: [
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  final digits = value.text;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(length, (index) {
                      final char = index < digits.length ? digits[index] : '';
                      final isFilled = char.isNotEmpty;
                      final isActive =
                          index == digits.length.clamp(0, length - 1);
                      return Expanded(
                        child: Container(
                          height: 56,
                          margin: EdgeInsets.symmetric(
                            horizontal: index == 0 || index == length - 1
                                ? 0
                                : 3,
                          ),
                          decoration: BoxDecoration(
                            color: enabled
                                ? (isFilled
                                      ? t.raisedSurface
                                      : t.recessedSurface)
                                : t.secondarySurface,
                            borderRadius: BorderRadius.circular(t.radiusSm),
                            border: Border.all(
                              color: hasError
                                  ? t.danger
                                  : isActive
                                  ? t.focus
                                  : (isFilled ? t.borderStrong : t.border),
                              width: isActive
                                  ? t.borderWidth + 0.8
                                  : t.borderWidth,
                            ),
                            boxShadow: isFilled && enabled
                                ? [
                                    BoxShadow(
                                      color: t.shadowAmbient,
                                      offset: const Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ]
                                : const [],
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                char,
                                style: t.tabularNumericHeadline.copyWith(
                                  color: t.textPrimary,
                                ),
                              ),
                              if (!isFilled)
                                Container(
                                  width: 14,
                                  height: 1.5,
                                  color: isActive ? t.accent : t.divider,
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0.0,
                  child: TextField(
                    controller: controller,
                    enabled: enabled,
                    maxLength: length,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (value) {
                      onChanged?.call(value);
                      if (value.length == length) {
                        onCompleted?.call(value);
                      }
                    },
                    decoration: const InputDecoration(counterText: ''),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError) ...[
          SizedBox(height: t.space2),
          Text(errorText!, style: t.captionStyle.copyWith(color: t.danger)),
        ],
      ],
    );
  }
}
