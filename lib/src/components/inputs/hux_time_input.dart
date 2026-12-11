import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../widgets/hux_time_picker.dart';
import 'hux_input.dart';

/// HuxTimeInput is a text input for times, with HH:mm formatting and a
/// clock button that opens the Hux time picker. It is the time counterpart
/// of `HuxDateInput`.
///
/// Times are typed and shown in 24-hour format.
///
/// ```dart
/// HuxTimeInput(
///   label: 'Start time',
///   initialTime: const TimeOfDay(hour: 9, minute: 0),
///   onTimeChanged: (time) => print(time),
///   validator: (time) => time == null ? 'Pick a time' : null,
/// )
/// ```
class HuxTimeInput extends StatefulWidget {
  /// Creates a time input.
  const HuxTimeInput({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.initialTime,
    this.isDisabled = false,
    this.readOnly = false,
    this.showClockIcon = true,
    this.allowManualInput = true,
    this.onTimeChanged,
    this.onTimeSubmitted,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.width,
  });

  /// Controller for the text field
  final TextEditingController? controller;

  /// Focus node for the text field
  final FocusNode? focusNode;

  /// Label text displayed above the field
  final String? label;

  /// Hint text displayed when empty. Defaults to "HH:MM".
  final String? hint;

  /// Helper text displayed below the field
  final String? helperText;

  /// Error text displayed below the field, overrides [helperText]
  final String? errorText;

  /// The initially selected time
  final TimeOfDay? initialTime;

  /// Whether the field is disabled. Matches the `isDisabled` flag used by
  /// the other Hux controls.
  final bool isDisabled;

  /// Whether the time can be changed. A read-only field keeps its normal
  /// styling but blocks typing and hides the clock button.
  final bool readOnly;

  /// Whether to show the clock button that opens the picker
  final bool showClockIcon;

  /// Whether the time can be typed. When false, only the picker can set it.
  final bool allowManualInput;

  /// Called when the time changes. Receives null when the field is cleared
  /// or the typed text isn't a valid time.
  final ValueChanged<TimeOfDay?>? onTimeChanged;

  /// Called when the user submits the field
  final ValueChanged<TimeOfDay?>? onTimeSubmitted;

  /// Validator for use inside a [Form]. Receives the current time.
  final String? Function(TimeOfDay? time)? validator;

  /// When to run [validator]
  final AutovalidateMode autovalidateMode;

  /// Width of the field. Defaults to the available width.
  final double? width;

  /// Formats [time] as HH:mm.
  static String format(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  /// Parses "HH:mm" (24-hour). Returns null if [text] isn't a valid time.
  static TimeOfDay? parse(String text) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text.trim());
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  @override
  State<HuxTimeInput> createState() => _HuxTimeInputState();
}

class _HuxTimeInputState extends State<HuxTimeInput> {
  final GlobalKey _clockKey = GlobalKey();
  TextEditingController? _ownedController;
  TimeOfDay? _selectedTime;
  String? _formatError;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _selectedTime = widget.initialTime;
    _syncText();
  }

  @override
  void didUpdateWidget(HuxTimeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTime != oldWidget.initialTime) {
      _selectedTime = widget.initialTime;
      _syncText();
    }
  }

  @override
  void dispose() {
    _ownedController?.dispose();
    super.dispose();
  }

  void _syncText() {
    _controller.text =
        _selectedTime == null ? '' : HuxTimeInput.format(_selectedTime!);
  }

  /// Inserts the colon after two digits so "930" becomes "09:30" style input.
  String _autoFormat(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 2) return digits;
    final limited = digits.length > 4 ? digits.substring(0, 4) : digits;
    return '${limited.substring(0, 2)}:${limited.substring(2)}';
  }

  void _handleTextChanged(String value) {
    final formatted = _autoFormat(value);
    if (formatted != value) {
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    final parsed = HuxTimeInput.parse(formatted);
    setState(() {
      _selectedTime = parsed;
      _formatError =
          formatted.isNotEmpty && formatted.length >= 5 && parsed == null
              ? 'Enter a valid time (HH:MM)'
              : null;
    });
    widget.onTimeChanged?.call(parsed);
  }

  Future<void> _openPicker() async {
    final picked = await showHuxTimePickerDialog(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      targetKey: _clockKey,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTime = picked;
      _formatError = null;
    });
    _syncText();
    widget.onTimeChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final interactive = !widget.isDisabled && !widget.readOnly;

    return HuxInput(
      controller: _controller,
      focusNode: widget.focusNode,
      label: widget.label,
      hint: widget.hint ?? 'HH:MM',
      helperText: widget.helperText,
      errorText: _formatError ?? widget.errorText,
      width: widget.width,
      isDisabled: widget.isDisabled,
      readOnly: widget.readOnly || !widget.allowManualInput,
      keyboardType: TextInputType.datetime,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:]'))],
      onChanged: _handleTextChanged,
      onSubmitted: (_) => widget.onTimeSubmitted?.call(_selectedTime),
      // Picker-only fields open the picker when the text is tapped
      onTap: interactive && !widget.allowManualInput ? _openPicker : null,
      validator: widget.validator == null
          ? null
          : (_) => widget.validator!(_selectedTime),
      autovalidateMode: widget.autovalidateMode,
      suffixIcon: widget.showClockIcon && interactive
          ? Semantics(
              button: true,
              label: 'Choose time',
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  key: _clockKey,
                  onTap: _openPicker,
                  child: const Icon(LucideIcons.clock),
                ),
              ),
            )
          : null,
    );
  }
}
