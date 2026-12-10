import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../theme/hux_tokens.dart';
import 'hux_field.dart';

/// HuxInput is a customizable text input component with consistent styling
/// and extensive customization options.
///
/// Provides a clean, modern text input with support for labels, hints,
/// validation, icons, and different sizes. Automatically adapts to light
/// and dark themes.
///
/// Example:
/// ```dart
/// HuxInput(
///   label: 'Email Address',
///   hint: 'Enter your email',
///   prefixIcon: Icon(Icons.email),
///   keyboardType: TextInputType.emailAddress,
///   validator: (value) {
///     if (value?.isEmpty ?? true) return 'Email is required';
///     if (!value!.contains('@')) return 'Invalid email';
///     return null;
///   },
///   onChanged: (value) => print('Email: $value'),
/// )
/// ```
class HuxInput extends StatefulWidget {
  /// Creates a HuxInput widget.
  const HuxInput({
    super.key,
    this.focusNode,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    @Deprecated('Use isDisabled instead. Will be removed in 2.0.')
    this.enabled = true,
    this.isDisabled = false,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines = 1,
    this.maxLength,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.inputFormatters,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.validator,
    this.iconSize,
    this.width,
    this.height = HuxInput.defaultHeight,
  });

  /// Focus node for managing focus state of the text field
  final FocusNode? focusNode;

  /// Controller for the text field
  final TextEditingController? controller;

  /// Initial text when no [controller] is given. Ignored when [controller]
  /// is set.
  final String? initialValue;

  /// Label text displayed above the text field
  final String? label;

  /// Hint text displayed inside the text field when empty
  final String? hint;

  /// Helper text displayed below the text field
  final String? helperText;

  /// Error text displayed below the text field, overrides helperText
  final String? errorText;

  /// Widget displayed at the beginning of the text field
  final Widget? prefixIcon;

  /// Widget displayed at the end of the text field
  final Widget? suffixIcon;

  /// Whether to obscure the text (for passwords)
  final bool obscureText;

  /// Whether the field accepts input.
  @Deprecated('Use isDisabled instead. Will be removed in 2.0.')
  final bool enabled;

  /// Whether the component is disabled. Matches the `isDisabled` flag used by
  /// `HuxButton`, `HuxCheckbox`, `HuxSwitch` and the other Hux controls.
  final bool isDisabled;

  // ignore: deprecated_member_use_from_same_package
  bool get _isEnabled => enabled && !isDisabled;

  /// Maximum number of lines for the text field
  final int maxLines;

  /// Whether the text can be edited. Unlike [isDisabled], a read-only field keeps
  /// its normal styling and its icons stay interactive.
  final bool readOnly;

  /// Whether the field should take focus when first built.
  final bool autofocus;

  /// Maximum number of characters. Input beyond it is blocked; no counter is
  /// shown.
  final int? maxLength;

  /// Called when the field is tapped. Useful with [readOnly] to open a picker.
  final GestureTapCallback? onTap;

  /// Minimum number of lines for the text field (optional, defaults to 1)
  final int minLines;

  /// Autovalidate mode for the text field (optional, defaults to disabled)
  final AutovalidateMode autovalidateMode;

  /// Input formatters for the text field (optional)
  final List<TextInputFormatter>? inputFormatters;

  /// The type of keyboard to use for editing the text
  final TextInputType? keyboardType;

  /// The type of action button to use for the keyboard
  final TextInputAction? textInputAction;

  /// Called when the text field value changes
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the text field
  final ValueChanged<String>? onSubmitted;

  /// Validator function for form validation
  final String? Function(String?)? validator;

  /// Custom size for the prefix and suffix icons
  final double? iconSize;

  /// Width of the text field (optional, defaults to full width)
  final double? width;

  /// Default height of a single-line field, matching HuxButton's medium size.
  static const double defaultHeight = 40;

  /// Height of the input box for single-line fields. Defaults to
  /// [defaultHeight].
  ///
  /// Only the input box is sized. Label, helper and error text sit outside it,
  /// so validation messages never squeeze the field. The box still grows with
  /// the system text scale and with multi-line content.
  ///
  /// Pass `null` to let the field hug its content with the default padding.
  final double? height;

  @override
  State<HuxInput> createState() => _HuxInputState();
}

class _HuxInputState extends State<HuxInput> {
  bool _obscureText = false;
  bool _isPasswordField = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
    _isPasswordField = widget.obscureText;
  }

  @override
  void didUpdateWidget(HuxInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscureText = widget.obscureText;
      _isPasswordField = widget.obscureText;
    }
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  Widget? _buildPasswordToggleIcon(BuildContext context) {
    if (!_isPasswordField) return null;

    final effectiveIconSize = widget.iconSize ?? _getDefaultIconSize();
    final outerPadding = _getIconHorizontalPadding();
    const innerPadding = 4.0;

    return Semantics(
      button: true,
      label: _obscureText ? 'Show password' : 'Hide password',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: _togglePasswordVisibility,
          child: Padding(
            padding: EdgeInsets.only(
              left: innerPadding,
              right: outerPadding,
            ),
            child: SizedBox(
              width: effectiveIconSize,
              height: effectiveIconSize,
              child: Center(
                child: IconTheme(
                  data: IconThemeData(
                    size: effectiveIconSize,
                    color: HuxTokens.iconSecondary(context),
                  ),
                  child: Icon(
                    _obscureText ? LucideIcons.eye : LucideIcons.eyeOff,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSuffix = _isPasswordField || widget.suffixIcon != null;
    final iconConstraints = BoxConstraints(
      minWidth: _getIconConstraintWidth(),
      maxWidth: _getIconConstraintWidth(),
    );

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (widget.label != null) HuxFieldLabel(widget.label!),
      SizedBox(
        width: widget.width,
        child: TextFormField(
          focusNode: widget.focusNode,
          controller: widget.controller,
          initialValue: widget.controller == null ? widget.initialValue : null,
          obscureText: _obscureText,
          enabled: widget._isEnabled,
          readOnly: widget.readOnly,
          autofocus: widget.autofocus,
          maxLines: widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          inputFormatters: widget.inputFormatters,
          autovalidateMode: widget.autovalidateMode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          onTap: widget.onTap,
          validator: widget.validator,
          style: HuxFieldStyle.textStyle,
          decoration: HuxFieldStyle.decoration(
            context,
            enabled: widget._isEnabled,
            isDense: true,
            hintText: widget.hint,
            helperText: widget.helperText,
            errorText: widget.errorText,
            // Hide the built-in counter; maxLength still limits input
            counterText: widget.maxLength != null ? '' : null,
            prefixIcon: widget.prefixIcon != null
                ? _buildIcon(widget.prefixIcon!,
                    isPrefix: true, context: context)
                : null,
            suffixIcon: _isPasswordField
                ? _buildPasswordToggleIcon(context)
                : (widget.suffixIcon != null
                    ? _buildIcon(widget.suffixIcon!,
                        isPrefix: false, context: context)
                    : null),
            prefixIconConstraints:
                widget.prefixIcon != null ? iconConstraints : null,
            suffixIconConstraints: hasSuffix ? iconConstraints : null,
            contentPadding: EdgeInsets.symmetric(
              horizontal: _getHorizontalPadding(),
              vertical: _getVerticalPadding(context),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _buildIcon(Widget icon,
      {required bool isPrefix, required BuildContext context}) {
    final effectiveIconSize = widget.iconSize ?? _getDefaultIconSize();
    final outerPadding = _getIconHorizontalPadding();
    const innerPadding = 4.0; // Small gap between icon and text

    return Padding(
      padding: EdgeInsets.only(
        left: isPrefix ? outerPadding : innerPadding,
        right: isPrefix ? innerPadding : outerPadding,
      ),
      child: SizedBox(
        width: effectiveIconSize,
        height: effectiveIconSize,
        child: Center(
          child: IconTheme(
            data: IconThemeData(
              size: effectiveIconSize,
              color: HuxTokens.iconSecondary(context),
            ),
            child: icon,
          ),
        ),
      ),
    );
  }

  double _getIconConstraintWidth() {
    final effectiveIconSize = widget.iconSize ?? _getDefaultIconSize();
    final outerPadding = _getIconHorizontalPadding();
    const innerPadding = 5.0;
    return effectiveIconSize + outerPadding + innerPadding;
  }

  double _getIconHorizontalPadding() {
    return 14; // Single consistent icon padding for all text fields
  }

  double _getDefaultIconSize() {
    return 18; // Single consistent icon size for all text fields
  }

  double _getHorizontalPadding() {
    return 18; // Single consistent horizontal padding for all text fields
  }

  static const double _fontSize = HuxFieldStyle.fontSize;
  static const double _lineHeight = HuxFieldStyle.lineHeight;
  static const double _hugVerticalPadding = 12;

  /// With a fixed [HuxInput.height], the vertical padding centres one line of
  /// text in a box of that height. Otherwise the field hugs its content.
  double _getVerticalPadding(BuildContext context) {
    final height = widget.height;
    final isSingleLine = widget.maxLines == 1 && widget.minLines == 1;
    if (height == null || !isSingleLine) return _hugVerticalPadding;

    final lineHeight =
        MediaQuery.textScalerOf(context).scale(_fontSize) * _lineHeight;
    return ((height - lineHeight) / 2).clamp(0.0, double.infinity);
  }
}
