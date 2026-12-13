import 'package:flutter/material.dart';
import '../../theme/hux_spacing.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../theme/hux_tokens.dart';
import '../../utils/hux_menu_keyboard.dart';
import '../../utils/hux_wcag.dart';
import '../buttons/hux_button.dart';
import '../inputs/hux_field.dart';

/// A dropdown/select component with overlay-based options list.
class HuxDropdown<T> extends StatefulWidget {
  /// Creates a dropdown component.
  ///
  /// The [items] parameter must not be null and should contain at least one item.
  /// Use [value] to control the selected item, [onChanged] to handle selection changes,
  /// and [placeholder] to show text when no item is selected.
  const HuxDropdown({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.placeholder = 'Select option',
    this.variant = HuxButtonVariant.outline,
    this.size = HuxButtonSize.medium,
    this.primaryColor,
    @Deprecated('Use isDisabled instead. Will be removed in 2.0.')
    this.enabled = true,
    this.isDisabled = false,
    this.maxHeight = 200,
    this.useItemWidgetAsValue = false,
    this.label,
    this.helperText,
    this.errorText,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.width,
  });

  /// List of dropdown items
  final List<HuxDropdownItem<T>> items;

  /// Currently selected value
  final T? value;

  /// Called when selection changes
  final ValueChanged<T>? onChanged;

  /// Placeholder text when no value selected
  final String placeholder;

  /// Visual style of the trigger button
  final HuxButtonVariant variant;

  /// Size of the trigger button
  final HuxButtonSize size;

  /// Optional primary color override
  final Color? primaryColor;

  /// Whether the field accepts input.
  @Deprecated('Use isDisabled instead. Will be removed in 2.0.')
  final bool enabled;

  /// Whether the component is disabled. Matches the `isDisabled` flag used by
  /// `HuxButton`, `HuxCheckbox`, `HuxSwitch` and the other Hux controls.
  final bool isDisabled;

  // ignore: deprecated_member_use_from_same_package
  bool get _isEnabled => enabled && !isDisabled;

  /// Maximum height of the dropdown panel
  final double maxHeight;

  /// Whether to use the item widget as the value representation
  final bool useItemWidgetAsValue;

  /// Label text displayed above the dropdown, matching `HuxInput`
  final String? label;

  /// Helper text displayed below the dropdown
  final String? helperText;

  /// Error text displayed below the dropdown, overrides [helperText]
  final String? errorText;

  /// Validator for use inside a [Form]. Receives the current [value].
  final String? Function(T? value)? validator;

  /// When to run [validator]. Defaults to [AutovalidateMode.disabled], so
  /// errors show when the enclosing [Form] is validated.
  final AutovalidateMode autovalidateMode;

  /// Fixed width of the dropdown. Without it the dropdown fills the available
  /// width, so give it a width or wrap it in `Expanded` inside a `Row`.
  final double? width;

  @override
  State<HuxDropdown<T>> createState() => _HuxDropdownState<T>();
}

class _HuxDropdownState<T> extends State<HuxDropdown<T>> {
  final GlobalKey _buttonKey = GlobalKey();
  final _fieldKey = GlobalKey<FormFieldState<T>>();
  bool _isOpen = false;

  /// Returns the currently selected item, or null if no value is selected
  HuxDropdownItem<T>? _getSelectedItem() {
    if (widget.value == null) return null;

    return widget.items.firstWhere(
      (item) => item.value == widget.value,
      orElse: () => HuxDropdownItem(
          value: widget.value as T, child: Text('${widget.value}')),
    );
  }

  /// Toggles the dropdown panel open/closed state
  void _toggleDropdown() {
    _openDropdown();
  }

  Future<void> _openDropdown() async {
    if (!widget._isEnabled || widget.items.isEmpty) return;

    final RenderBox? button =
        _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (button == null) return;

    final buttonPosition = button.localToGlobal(Offset.zero);
    final buttonSize = button.size;
    final screenSize = MediaQuery.of(context).size;

    setState(() => _isOpen = true);

    // One focus node per item so arrow keys and type-ahead can move focus.
    final itemNodes = List.generate(
      widget.items.length,
      (i) => FocusNode(debugLabel: 'HuxDropdown item $i'),
    );
    final labels = widget.items
        .map((item) => item.child is Text ? (item.child as Text).data : null)
        .toList();
    final selectedIndex =
        widget.items.indexWhere((item) => item.value == widget.value);

    bool typeAhead(String character) {
      final current = itemNodes.indexWhere((node) => node.hasFocus);
      final match = HuxMenuKeyboard.findMatch(labels, character, current);
      if (match < 0) return false;
      itemNodes[match].requestFocus();
      return true;
    }

    final T? selectedValue = await showDialog<T>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (BuildContext context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(color: Colors.transparent),
              ),
            ),
            Positioned(
              left: buttonPosition.dx,
              top: buttonPosition.dy + buttonSize.height + 4,
              width: buttonSize.width,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: widget.maxHeight,
                    maxWidth: screenSize.width - buttonPosition.dx - 8,
                  ),
                  decoration: BoxDecoration(
                    color: HuxTokens.surfaceElevated(context),
                    borderRadius: BorderRadius.circular(HuxRadius.md),
                    border: Border.all(
                      color: HuxTokens.borderPrimary(context),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(26),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: HuxMenuKeyboard(
                    onTypeAhead: typeAhead,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(4),
                      shrinkWrap: true,
                      itemCount: widget.items.length,
                      itemBuilder: (context, index) {
                        final item = widget.items[index];
                        final isSelected = item.value == widget.value;

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            splashFactory: NoSplash.splashFactory,
                            overlayColor:
                                WidgetStateProperty.resolveWith<Color?>(
                              (Set<WidgetState> states) {
                                if (states.contains(WidgetState.hovered) ||
                                    states.contains(WidgetState.focused)) {
                                  return HuxTokens.surfaceHover(context);
                                }
                                return null;
                              },
                            ),
                            borderRadius: BorderRadius.circular(HuxRadius.sm),
                            focusNode: itemNodes[index],
                            autofocus: index ==
                                (selectedIndex < 0 ? 0 : selectedIndex),
                            onTap: () => Navigator.pop(context, item.value),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(HuxRadius.sm),
                                color: isSelected
                                    ? HuxTokens.primary(context).withAlpha(26)
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Expanded(child: item.child),
                                  if (isSelected)
                                    Icon(
                                      LucideIcons.check,
                                      size: 16,
                                      color: HuxTokens.primary(context),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    for (final node in itemNodes) {
      node.dispose();
    }

    if (mounted) {
      setState(() => _isOpen = false);
      if (selectedValue != null) {
        widget.onChanged?.call(selectedValue);
        // Marks the field as interacted with, so onUserInteraction validates
        _fieldKey.currentState?.didChange(selectedValue);
      }
    }
  }

  String get _displayText {
    final item = _getSelectedItem();
    if (item == null) return widget.placeholder;

    if (item.child is Text) {
      return (item.child as Text).data ?? '';
    }
    return widget.value.toString();
  }

  Widget _buildSelectedItem() {
    if (widget.value == null) {
      return Text(
        widget.placeholder,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: widget.variant == HuxButtonVariant.primary
              ? HuxWCAG.getContrastingTextColor(
                  backgroundColor:
                      widget.primaryColor ?? HuxTokens.primary(context),
                  context: context,
                )
              : HuxTokens.textSecondary(context),
        ),
      );
    }

    if (widget.useItemWidgetAsValue) {
      final selectedItem = _getSelectedItem();
      if (selectedItem == null) return const SizedBox.shrink();

      return ClipRect(
        child: selectedItem.child,
      );
    }

    return Text(
      _displayText,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: widget.variant == HuxButtonVariant.primary
            ? HuxWCAG.getContrastingTextColor(
                backgroundColor:
                    widget.primaryColor ?? HuxTokens.primary(context),
                context: context,
              )
            : HuxTokens.textPrimary(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.validator == null) {
      return _wrapField(_buildTrigger(context), widget.errorText);
    }

    return FormField<T>(
      key: _fieldKey,
      initialValue: widget.value,
      // Read the live value so external changes are validated too
      validator: (_) => widget.validator!(widget.value),
      autovalidateMode: widget.autovalidateMode,
      enabled: widget._isEnabled,
      builder: (state) => _wrapField(
        _buildTrigger(context),
        widget.errorText ?? state.errorText,
      ),
    );
  }

  /// Adds label, helper and error text when any is set.
  Widget _wrapField(Widget trigger, String? errorText) {
    final hasField =
        widget.label != null || widget.helperText != null || errorText != null;
    if (!hasField) {
      return widget.width == null
          ? trigger
          : SizedBox(width: widget.width, child: trigger);
    }

    return HuxField(
      label: widget.label,
      helperText: widget.helperText,
      errorText: errorText,
      width: widget.width,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      child: trigger,
    );
  }

  Widget _buildTrigger(BuildContext context) {
    return HuxMenuTriggerKeys(
      onOpen: _openDropdown,
      child: HuxButton(
        key: _buttonKey,
        onPressed: widget._isEnabled ? _toggleDropdown : null,
        variant: widget.variant,
        size: widget.size,
        width: widget.width != null || widget.label != null
            ? HuxButtonWidth.expand
            : null,
        primaryColor: widget.primaryColor,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(child: _buildSelectedItem()),
            const SizedBox(width: 8),
            Icon(
              _isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
              size: 16,
              color: widget.variant == HuxButtonVariant.primary
                  ? HuxWCAG.getContrastingTextColor(
                      backgroundColor:
                          widget.primaryColor ?? HuxTokens.primary(context),
                      context: context,
                    )
                  : HuxTokens.iconSecondary(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual dropdown item
class HuxDropdownItem<T> {
  /// Creates a dropdown item with a [value] and [child] widget to display.
  const HuxDropdownItem({
    required this.value,
    required this.child,
  });

  /// The value associated with this item.
  final T value;

  /// The widget to display for this item.
  final Widget child;
}
