import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'hux_field.dart';

/// HuxTextarea is a customizable multi-line text input component with consistent
/// styling and extensive customization options.
///
/// Provides a clean, modern textarea with support for labels, hints, validation,
/// and different sizes. Automatically adapts to light and dark themes.
/// Optimized for multi-line text input with proper height handling.
///
/// Example:
/// ```dart
/// HuxTextarea(
///   label: 'Description',
///   hint: 'Enter your description',
///   minLines: 3,
///   maxLines: 6,
///   validator: (value) {
///     if (value?.isEmpty ?? true) return 'Description is required';
///     if (value!.length < 10) return 'Description must be at least 10 characters';
///     return null;
///   },
///   onChanged: (value) => print('Description: $value'),
/// )
/// ```
class HuxTextarea extends StatefulWidget {
  /// Creates a HuxTextarea widget.
  const HuxTextarea({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    @Deprecated('Use isDisabled instead. Will be removed in 2.0.')
    this.enabled = true,
    this.isDisabled = false,
    this.readOnly = false,
    this.autofocus = false,
    this.minLines = 3,
    this.maxLines = 6,
    this.maxLength,
    this.inputFormatters,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.width,
    this.showCharacterCount = false,
  });

  /// Controller for the text field
  final TextEditingController? controller;

  /// Focus node for managing focus state of the text field
  final FocusNode? focusNode;

  /// Label text displayed above the text field
  final String? label;

  /// Hint text displayed inside the text field when empty
  final String? hint;

  /// Helper text displayed below the text field
  final String? helperText;

  /// Error text displayed below the text field, overrides helperText
  final String? errorText;

  /// Whether the field accepts input.
  @Deprecated('Use isDisabled instead. Will be removed in 2.0.')
  final bool enabled;

  /// Whether the component is disabled. Matches the `isDisabled` flag used by
  /// `HuxButton`, `HuxCheckbox`, `HuxSwitch` and the other Hux controls.
  final bool isDisabled;

  // ignore: deprecated_member_use_from_same_package
  bool get _isEnabled => enabled && !isDisabled;

  /// Whether the text can be edited. Unlike [isDisabled], a read-only field keeps
  /// its normal styling.
  final bool readOnly;

  /// Whether the field should take focus when first built.
  final bool autofocus;

  /// Input formatters for the text field
  final List<TextInputFormatter>? inputFormatters;

  /// When to validate the field
  final AutovalidateMode autovalidateMode;

  /// Minimum number of lines for the textarea
  final int minLines;

  /// Maximum number of lines for the textarea
  final int? maxLines;

  /// Maximum character length
  final int? maxLength;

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

  /// Width of the text field (optional, defaults to full width)
  final double? width;

  /// Whether to show character count when maxLength is set
  final bool showCharacterCount;

  @override
  State<HuxTextarea> createState() => _HuxTextareaState();
}

class _HuxTextareaState extends State<HuxTextarea> {
  TextEditingController? _ownedController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(HuxTextarea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedController)
          ?.removeListener(_onTextChanged);
      _controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _ownedController?.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (widget.showCharacterCount && widget.maxLength != null) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) HuxFieldLabel(widget.label!),
        SizedBox(
          width: widget.width,
          child: TextFormField(
            controller: _controller,
            focusNode: widget.focusNode,
            enabled: widget._isEnabled,
            readOnly: widget.readOnly,
            autofocus: widget.autofocus,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            inputFormatters: widget.inputFormatters,
            autovalidateMode: widget.autovalidateMode,
            keyboardType: widget.keyboardType ?? TextInputType.multiline,
            textInputAction: widget.textInputAction,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            validator: widget.validator,
            style: HuxFieldStyle.textStyle,
            decoration: HuxFieldStyle.decoration(
              context,
              enabled: widget._isEnabled,
              hintText: widget.hint,
              helperText: widget.helperText,
              errorText: widget.errorText,
              counterText: _buildCounterText(),
              contentPadding: const EdgeInsets.all(_padding),
            ),
          ),
        ),
      ],
    );
  }

  /// Shows "count / max" when enabled, hides the built-in counter otherwise.
  String? _buildCounterText() {
    if (widget.maxLength == null) return null;
    if (!widget.showCharacterCount) return '';
    return '${_controller.text.length} / ${widget.maxLength}';
  }

  /// Compact padding for textarea (no icons, more text-focused)
  static const double _padding = 12;
}
