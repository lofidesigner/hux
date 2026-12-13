import 'package:flutter/material.dart';
import '../../theme/hux_spacing.dart';
import '../../theme/hux_tokens.dart';
import '../../theme/hux_typography.dart';
import '../slider/hux_slider.dart';
import '../switch/hux_switch.dart';
import 'hux_checkbox.dart';
import 'hux_field.dart';

/// A [HuxCheckbox] that works inside a [Form], with validation and an error
/// message below it.
///
/// ```dart
/// HuxCheckboxFormField(
///   label: 'I accept the terms',
///   validator: (value) => value == true ? null : 'Please accept the terms',
/// )
/// ```
class HuxCheckboxFormField extends FormField<bool> {
  /// Creates a checkbox form field.
  HuxCheckboxFormField({
    super.key,
    bool initialValue = false,
    String? label,
    String? helperText,
    HuxCheckboxSize size = HuxCheckboxSize.medium,
    bool isDisabled = false,
    ValueChanged<bool>? onChanged,
    super.onSaved,
    super.validator,
    super.autovalidateMode = AutovalidateMode.disabled,
  }) : super(
          initialValue: initialValue,
          enabled: !isDisabled,
          builder: (state) => HuxField(
            helperText: helperText,
            errorText: state.errorText,
            child: HuxCheckbox(
              value: state.value ?? false,
              label: label,
              size: size,
              isDisabled: isDisabled,
              onChanged: (value) {
                final checked = value ?? false;
                state.didChange(checked);
                onChanged?.call(checked);
              },
            ),
          ),
        );
}

/// A [HuxSwitch] that works inside a [Form], with an optional label beside
/// it and an error message below it.
///
/// ```dart
/// HuxSwitchFormField(
///   label: 'Enable notifications',
///   onSaved: (value) => settings.notifications = value ?? false,
/// )
/// ```
class HuxSwitchFormField extends FormField<bool> {
  /// Creates a switch form field.
  HuxSwitchFormField({
    super.key,
    bool initialValue = false,
    String? label,
    String? helperText,
    HuxSwitchSize size = HuxSwitchSize.medium,
    bool isDisabled = false,
    ValueChanged<bool>? onChanged,
    super.onSaved,
    super.validator,
    super.autovalidateMode = AutovalidateMode.disabled,
  }) : super(
          initialValue: initialValue,
          enabled: !isDisabled,
          builder: (state) {
            final control = HuxSwitch(
              value: state.value ?? false,
              size: size,
              isDisabled: isDisabled,
              onChanged: (value) {
                state.didChange(value);
                onChanged?.call(value);
              },
            );

            return HuxField(
              helperText: helperText,
              errorText: state.errorText,
              child: label == null
                  ? control
                  : MergeSemantics(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          control,
                          // Same gap and type as the HuxCheckbox label
                          const SizedBox(width: HuxSpacing.md),
                          Flexible(
                            child: Builder(
                              builder: (context) => Text(
                                label,
                                style: HuxTypography.label(context).copyWith(
                                  color: isDisabled
                                      ? HuxTokens.textDisabled(context)
                                      : HuxTokens.textPrimary(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            );
          },
        );
}

/// A [HuxSlider] that works inside a [Form], with a field label above and an
/// error message below.
///
/// ```dart
/// HuxSliderFormField(
///   label: 'Volume',
///   initialValue: 40,
///   validator: (value) => (value ?? 0) < 10 ? 'Too quiet' : null,
/// )
/// ```
class HuxSliderFormField extends FormField<double> {
  /// Creates a slider form field.
  HuxSliderFormField({
    super.key,
    double initialValue = 0,
    String? label,
    String? helperText,
    double min = 0,
    double max = 100,
    int? divisions,
    bool showValue = false,
    HuxSliderSize size = HuxSliderSize.medium,
    Color? activeColor,
    bool isDisabled = false,
    ValueChanged<double>? onChanged,
    super.onSaved,
    super.validator,
    super.autovalidateMode = AutovalidateMode.disabled,
  }) : super(
          initialValue: initialValue,
          enabled: !isDisabled,
          builder: (state) => HuxField(
            label: label,
            helperText: helperText,
            errorText: state.errorText,
            child: HuxSlider(
              value: state.value ?? min,
              min: min,
              max: max,
              divisions: divisions,
              showValue: showValue,
              size: size,
              activeColor: activeColor,
              isDisabled: isDisabled,
              onChanged: (value) {
                state.didChange(value);
                onChanged?.call(value);
              },
            ),
          ),
        );
}
