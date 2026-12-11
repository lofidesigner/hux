import 'package:flutter/material.dart';
import '../theme/hux_tokens.dart';
import '../theme/hux_spacing.dart';
import '../theme/hux_typography.dart';

/// Shows a Hux UI-themed time picker dialog.
///
/// This function displays a custom time picker with modern design patterns,
/// featuring hour/minute selection with Hux theming.
///
/// Example:
/// ```dart
/// final TimeOfDay? picked = await showHuxTimePickerDialog(
///   context: context,
///   initialTime: TimeOfDay.now(),
/// );
/// ```
///
/// Returns the selected time or null if cancelled.
Future<TimeOfDay?> showHuxTimePickerDialog({
  required BuildContext context,
  required TimeOfDay initialTime,
  GlobalKey? targetKey,
}) {
  // Get button position if targetKey is provided
  Offset? buttonPosition;
  Size? buttonSize;

  if (targetKey != null && targetKey.currentContext != null) {
    final RenderBox renderBox =
        targetKey.currentContext!.findRenderObject() as RenderBox;
    buttonPosition = renderBox.localToGlobal(Offset.zero);
    buttonSize = renderBox.size;
  }

  return showDialog<TimeOfDay>(
    context: context,
    barrierColor: Colors.transparent,
    builder: (context) {
      if (buttonPosition != null && buttonSize != null) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(color: Colors.transparent),
              ),
            ),
            CustomSingleChildLayout(
              delegate: _TimePickerLayoutDelegate(
                targetPosition: buttonPosition,
                targetSize: buttonSize,
              ),
              child: Material(
                color: Colors.transparent,
                child: HuxTimePickerDialog(
                  initialTime: initialTime,
                ),
              ),
            ),
          ],
        );
      } else {
        return Center(
          child: HuxTimePickerDialog(
            initialTime: initialTime,
          ),
        );
      }
    },
  );
}

class _TimePickerLayoutDelegate extends SingleChildLayoutDelegate {
  _TimePickerLayoutDelegate({
    required this.targetPosition,
    required this.targetSize,
  });

  final Offset targetPosition;
  final Size targetSize;

  @override
  Size getSize(BoxConstraints constraints) => constraints.biggest;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints.loose(constraints.biggest);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    // ignore: prefer_final_locals
    double x = targetPosition.dx;
    // Use a reasonable estimate for picker height instead of childSize.height
    const estimatedPickerHeight = 160.0;
    // ignore: prefer_final_locals
    double y = targetPosition.dy -
        estimatedPickerHeight -
        4; // Bottom of picker 4px above button top

    if (x + childSize.width > size.width - 10) {
      x = size.width - childSize.width - 10;
    }
    if (x < 10) {
      x = 10;
    }

    final buttonCenter = targetPosition.dx + (targetSize.width / 2);
    final pickerCenter = childSize.width / 2;
    if (buttonCenter - pickerCenter > 10 &&
        buttonCenter + pickerCenter < size.width - 10) {
      x = buttonCenter - pickerCenter;
    }

    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_TimePickerLayoutDelegate oldDelegate) {
    return targetPosition != oldDelegate.targetPosition ||
        targetSize != oldDelegate.targetSize;
  }
}

/// A custom Hux UI-themed time picker dialog widget.
///
/// This widget provides a modern time picker with hour/minute selection,
/// dropdown interfaces, and Hux theming support.
///
/// Example:
/// ```dart
/// HuxTimePickerDialog(
///   initialTime: TimeOfDay.now(),
/// )
/// ```
class HuxTimePickerDialog extends StatefulWidget {
  /// Creates a Hux time picker dialog.
  ///
  /// [initialTime] is the time initially selected.
  const HuxTimePickerDialog({
    super.key,
    required this.initialTime,
  });

  /// The initial time to display in the picker.
  final TimeOfDay initialTime;

  @override
  State<HuxTimePickerDialog> createState() => _HuxTimePickerDialogState();
}

class _HuxTimePickerDialogState extends State<HuxTimePickerDialog> {
  late TimeOfDay _selectedTime;
  bool _isSelectingHour = false;
  bool _isSelectingMinute = false;
  ScrollController? _listScroll;

  /// Height of one row in the hour and minute lists.
  static const double _itemExtent = 40;

  /// Height of the hour and minute lists, including their border.
  static const double _listHeight = 200;

  /// Border width around the lists.
  static const double _listBorder = 1;

  @override
  void initState() {
    super.initState();
    _selectedTime = widget.initialTime;
  }

  @override
  void dispose() {
    _listScroll?.dispose();
    super.dispose();
  }

  /// Opens the hour or minute list, scrolled so the selected value is centred.
  void _openList({required bool hours}) {
    final count = hours ? 24 : 60;
    final selected = hours ? _selectedTime.hour : _selectedTime.minute;
    const viewport = _listHeight - _listBorder * 2;
    final maxOffset = count * _itemExtent - viewport;
    final offset = (selected * _itemExtent - (viewport - _itemExtent) / 2)
        .clamp(0.0, maxOffset);
    _listScroll?.dispose();
    _listScroll = ScrollController(initialScrollOffset: offset);
    setState(() {
      _isSelectingHour = hours;
      _isSelectingMinute = !hours;
    });
  }

  void _closeList() {
    setState(() {
      _isSelectingHour = false;
      _isSelectingMinute = false;
    });
  }

  void _selectHour(int hour) {
    _selectedTime = TimeOfDay(hour: hour, minute: _selectedTime.minute);
    // Move straight on to the minutes, so both can be set in one go
    _openList(hours: false);
  }

  void _selectMinute(int minute) {
    _selectedTime = TimeOfDay(hour: _selectedTime.hour, minute: minute);
    Navigator.of(context).pop(_selectedTime);
  }

  void _toggleHourSelection() =>
      _isSelectingHour ? _closeList() : _openList(hours: true);

  void _toggleMinuteSelection() =>
      _isSelectingMinute ? _closeList() : _openList(hours: false);

  Widget _buildList({
    required Key key,
    required int count,
    required int selected,
    required ValueChanged<int> onSelected,
  }) {
    return Container(
      // Separate keys so each list gets its own scroll position
      key: key,
      height: _listHeight,
      decoration: BoxDecoration(
        color: HuxTokens.surfaceSecondary(context),
        borderRadius: BorderRadius.circular(HuxRadius.md),
        border: Border.all(
          color: HuxTokens.buttonSecondaryBorder(context),
          width: _listBorder,
        ),
      ),
      child: ListView.builder(
        controller: _listScroll,
        itemExtent: _itemExtent,
        itemCount: count,
        itemBuilder: (context, value) => _TimeUnitItem(
          value: value,
          isSelected: value == selected,
          onTap: () => onSelected(value),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final digits = HuxTypography.heading(context);

    return Container(
      width: 280,
      padding: const EdgeInsets.all(HuxSpacing.md),
      decoration: BoxDecoration(
        color: HuxTokens.surfaceElevated(context),
        borderRadius: BorderRadius.circular(HuxRadius.xl),
        border: Border.all(color: HuxTokens.buttonSecondaryBorder(context)),
        boxShadow: [
          BoxShadow(
            color: HuxTokens.shadowColor(context),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TimeUnitToggle(
                value: _selectedTime.hour,
                isActive: _isSelectingHour,
                semanticLabel: 'Hour',
                onTap: _toggleHourSelection,
              ),
              Text(':',
                  style:
                      digits.copyWith(color: HuxTokens.textPrimary(context))),
              _TimeUnitToggle(
                value: _selectedTime.minute,
                isActive: _isSelectingMinute,
                semanticLabel: 'Minute',
                onTap: _toggleMinuteSelection,
              ),
            ],
          ),
          if (_isSelectingHour) ...[
            const SizedBox(height: HuxSpacing.lg),
            _buildList(
              key: const ValueKey('hours'),
              count: 24,
              selected: _selectedTime.hour,
              onSelected: _selectHour,
            ),
          ],
          if (_isSelectingMinute) ...[
            const SizedBox(height: HuxSpacing.lg),
            _buildList(
              key: const ValueKey('minutes'),
              count: 60,
              selected: _selectedTime.minute,
              onSelected: _selectMinute,
            ),
          ],
        ],
      ),
    );
  }
}

/// The large hour or minute digits that open their list.
class _TimeUnitToggle extends StatefulWidget {
  const _TimeUnitToggle({
    required this.value,
    required this.isActive,
    required this.semanticLabel,
    required this.onTap,
  });

  final int value;
  final bool isActive;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  State<_TimeUnitToggle> createState() => _TimeUnitToggleState();
}

class _TimeUnitToggleState extends State<_TimeUnitToggle> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      expanded: widget.isActive,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: HuxSpacing.sm,
              vertical: HuxSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: widget.isActive
                  ? HuxTokens.primary(context)
                  : _isHovered
                      ? HuxTokens.surfaceHover(context)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(HuxRadius.sm),
            ),
            child: Text(
              widget.value.toString().padLeft(2, '0'),
              style: HuxTypography.heading(context).copyWith(
                color: widget.isActive
                    ? HuxTokens.surfacePrimary(context)
                    : HuxTokens.textPrimary(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One row in the hour or minute list.
class _TimeUnitItem extends StatefulWidget {
  const _TimeUnitItem({
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  final int value;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_TimeUnitItem> createState() => _TimeUnitItemState();
}

class _TimeUnitItemState extends State<_TimeUnitItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.isSelected,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: HuxSpacing.lg),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? HuxTokens.primary(context)
                  : _isHovered
                      ? HuxTokens.surfaceHover(context)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(HuxRadius.sm),
            ),
            child: Text(
              widget.value.toString().padLeft(2, '0'),
              style: HuxTypography.subtitle(context).copyWith(
                fontWeight: widget.isSelected ? null : FontWeight.w500,
                color: widget.isSelected
                    ? HuxTokens.surfacePrimary(context)
                    : HuxTokens.textPrimary(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
