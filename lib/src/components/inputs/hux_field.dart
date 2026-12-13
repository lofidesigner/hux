import 'package:flutter/material.dart';
import '../../theme/hux_spacing.dart';
import '../../theme/hux_tokens.dart';

/// Shared building blocks for Hux form fields.
///
/// `HuxInput`, `HuxTextarea`, `HuxDateInput`, `HuxOtpInput` and `HuxDropdown`
/// all use these so that labels, borders, helper text and error text look the
/// same everywhere. Use them to build your own fields that match Hux.

/// Label displayed above a Hux form field.
class HuxFieldLabel extends StatelessWidget {
  /// Creates a field label.
  const HuxFieldLabel(this.text, {super.key});

  /// The label text.
  final String text;

  /// Gap between the label and the field below it.
  static const double gap = 6;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: gap),
      child: Text(
        text,
        style: TextStyle(
          fontSize: Theme.of(context).textTheme.labelMedium?.fontSize ?? 12,
          fontWeight: FontWeight.w300,
          color: HuxTokens.textSecondary(context),
        ),
      ),
    );
  }
}

/// Helper or error message displayed below a Hux form field that doesn't use
/// an [InputDecoration] (for example `HuxDropdown` or `HuxOtpInput`).
///
/// Shows [errorText] in the destructive color when set, otherwise
/// [helperText]. Renders nothing when both are null.
class HuxFieldMessage extends StatelessWidget {
  /// Creates a field message.
  const HuxFieldMessage({
    super.key,
    this.helperText,
    this.errorText,
    this.textAlign,
  });

  /// Helper text shown when there is no error.
  final String? helperText;

  /// Error text, which takes priority over [helperText].
  final String? errorText;

  /// Alignment of the message text.
  final TextAlign? textAlign;

  /// Gap between the field and the message.
  static const double gap = 6;

  @override
  Widget build(BuildContext context) {
    final message = errorText ?? helperText;
    if (message == null) return const SizedBox.shrink();

    final isError = errorText != null;
    final text = Text(
      message,
      textAlign: textAlign,
      style: TextStyle(
        fontSize: Theme.of(context).textTheme.labelSmall?.fontSize ?? 11,
        color: isError
            ? HuxTokens.textDestructive(context)
            : HuxTokens.textSecondary(context),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: gap),
      // Errors are announced to screen readers as they appear
      child: isError ? Semantics(liveRegion: true, child: text) : text,
    );
  }
}

/// Wraps a field with an optional [HuxFieldLabel] above and
/// [HuxFieldMessage] below.
class HuxField extends StatelessWidget {
  /// Creates a labelled field.
  const HuxField({
    super.key,
    required this.child,
    this.label,
    this.helperText,
    this.errorText,
    this.width,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  /// The field itself.
  final Widget child;

  /// Label shown above the field.
  final String? label;

  /// Helper text shown below the field.
  final String? helperText;

  /// Error text shown below the field, overrides [helperText].
  final String? errorText;

  /// Width of the field. Defaults to the available width.
  final double? width;

  /// How the label, field and message are aligned.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final textAlign = crossAxisAlignment == CrossAxisAlignment.center
        ? TextAlign.center
        : null;

    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: [
          if (label != null) HuxFieldLabel(label!),
          child,
          HuxFieldMessage(
            helperText: helperText,
            errorText: errorText,
            textAlign: textAlign,
          ),
        ],
      ),
    );
  }
}

/// Border and fill styling shared by Hux text fields.
abstract final class HuxFieldStyle {
  /// Corner radius of Hux fields.
  static const double radius = HuxRadius.md;

  /// Font size of text typed into Hux fields.
  static const double fontSize = 14;

  /// Line height of text typed into Hux fields.
  static const double lineHeight = 1.4;

  /// Text style for typed text.
  static const TextStyle textStyle =
      TextStyle(fontSize: fontSize, height: lineHeight);

  static OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  /// Returns an [InputDecoration] with Hux borders, fill and the given
  /// content. Every border state (enabled, focused, error, disabled) is set.
  static InputDecoration decoration(
    BuildContext context, {
    required bool enabled,
    String? hintText,
    String? helperText,
    String? errorText,
    String? counterText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    BoxConstraints? prefixIconConstraints,
    BoxConstraints? suffixIconConstraints,
    EdgeInsetsGeometry? contentPadding,
    bool isDense = false,
  }) {
    return InputDecoration(
      isDense: isDense,
      // Pinned so the platform's default density doesn't change height
      visualDensity: VisualDensity.standard,
      hintText: hintText,
      helperText: errorText == null ? helperText : null,
      errorText: errorText,
      counterText: counterText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      prefixIconConstraints: prefixIconConstraints,
      suffixIconConstraints: suffixIconConstraints,
      contentPadding: contentPadding,
      border: _border(HuxTokens.borderPrimary(context)),
      enabledBorder: _border(HuxTokens.borderPrimary(context)),
      focusedBorder: _border(HuxTokens.primary(context).withValues(alpha: 0.5)),
      errorBorder: _border(HuxTokens.borderSecondary(context)),
      focusedErrorBorder: _border(HuxTokens.textDestructive(context), 2),
      disabledBorder: _border(HuxTokens.borderSecondary(context)),
      filled: true,
      fillColor: enabled
          ? HuxTokens.surfacePrimary(context)
          : HuxTokens.surfaceSecondary(context),
    );
  }
}
