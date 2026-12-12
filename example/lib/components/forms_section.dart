import 'package:flutter/material.dart';
import 'package:hux/hux.dart';
import 'section_with_documentation.dart';

/// A booking form showing the 1.3.0 form pieces working together: time input,
/// dropdown with label and validation, and the checkbox, switch and slider
/// form fields.
class FormsSection extends StatefulWidget {
  const FormsSection({
    super.key,
    required this.onShowSnackBar,
  });

  final void Function(String) onShowSnackBar;

  @override
  State<FormsSection> createState() => _FormsSectionState();
}

class _FormsSectionState extends State<FormsSection> {
  final _formKey = GlobalKey<FormState>();
  String? _room;
  TimeOfDay? _time;
  bool _reminder = true;
  double _duration = 30;

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      widget.onShowSnackBar('Please fix the highlighted fields');
      return;
    }
    _formKey.currentState!.save();
    widget.onShowSnackBar(
      'Booked $_room at ${HuxTimeInput.format(_time!)} for '
      '${_duration.round()} minutes${_reminder ? ', with a reminder' : ''}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return SectionWithDocumentation(
      componentName: 'form-fields',
      child: HuxCard(
        size: HuxCardSize.large,
        borderColor: HuxTokens.borderSecondary(context),
        title: 'Forms',
        subtitle: 'Time input, dropdown and form fields validating together',
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: HuxSpacing.lg),
                  HuxDropdown<String>(
                    label: 'Room',
                    placeholder: 'Choose a room',
                    value: _room,
                    items: const [
                      HuxDropdownItem(value: 'Atlas', child: Text('Atlas')),
                      HuxDropdownItem(
                          value: 'Borealis', child: Text('Borealis')),
                      HuxDropdownItem(value: 'Cosmos', child: Text('Cosmos')),
                    ],
                    validator: (value) =>
                        value == null ? 'Choose a room' : null,
                    onChanged: (value) => setState(() => _room = value),
                  ),
                  const SizedBox(height: HuxSpacing.lg),
                  HuxTimeInput(
                    label: 'Start time',
                    helperText: 'Type it, or use the clock',
                    onTimeChanged: (time) => _time = time,
                    validator: (time) =>
                        time == null ? 'Enter a start time' : null,
                  ),
                  const SizedBox(height: HuxSpacing.lg),
                  HuxSliderFormField(
                    label: 'Duration (minutes)',
                    initialValue: _duration,
                    min: 15,
                    max: 120,
                    divisions: 7,
                    showValue: true,
                    onSaved: (value) => _duration = value ?? _duration,
                  ),
                  const SizedBox(height: HuxSpacing.lg),
                  HuxSwitchFormField(
                    label: 'Send me a reminder',
                    initialValue: _reminder,
                    onSaved: (value) => _reminder = value ?? false,
                  ),
                  const SizedBox(height: HuxSpacing.md),
                  HuxCheckboxFormField(
                    label: 'I agree to the room rules',
                    validator: (value) =>
                        value == true ? null : 'You need to agree first',
                  ),
                  const SizedBox(height: HuxSpacing.xl),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: HuxButton(
                      onPressed: _submit,
                      child: const Text('Book room'),
                    ),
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
