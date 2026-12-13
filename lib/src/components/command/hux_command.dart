import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/hux_tokens.dart';
import 'hux_command_item.dart';

import 'hux_kbd.dart';
import '../../theme/hux_spacing.dart';

/// HuxCommand is a command palette component that provides quick access
/// to commands via search and keyboard shortcuts.
///
/// The command palette can be opened with CMD+K (or Ctrl+K on non-Mac platforms)
/// and provides a searchable list of available commands with their shortcuts.
///
/// Example:
/// ```dart
/// HuxCommand(
///   commands: [
///     HuxCommandItem(
///       id: 'new-file',
///       label: 'New File',
///       description: 'Create a new file',
///       shortcut: '⌘N',
///       icon: Icons.add,
///       onExecute: () => print('New file created'),
///     ),
///     HuxCommandItem(
///       id: 'save',
///       label: 'Save',
///       description: 'Save current file',
///       shortcut: '⌘S',
///       icon: Icons.save,
///       onExecute: () => print('File saved'),
///     ),
///   ],
/// )
/// ```
class HuxCommand extends StatefulWidget {
  /// Creates a HuxCommand widget
  const HuxCommand({
    super.key,
    required this.commands,
    this.placeholder = 'Type a command or search...',
    this.emptyText = 'No commands found',
    this.onCommandSelected,
    this.onClose,
  });

  /// List of available commands
  final List<HuxCommandItem> commands;

  /// Placeholder text for the search input
  final String placeholder;

  /// Text displayed when no commands match the search
  final String emptyText;

  /// Callback when a command is selected
  final ValueChanged<HuxCommandItem>? onCommandSelected;

  /// Callback when the command palette is closed
  final VoidCallback? onClose;

  @override
  State<HuxCommand> createState() => _HuxCommandState();
}

class _HuxCommandState extends State<HuxCommand> {
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  List<HuxCommandItem> _filteredCommands = [];
  int _selectedIndex = 0;

  /// Marks the highlighted row so arrow keys can scroll it into view.
  final _selectedKey = GlobalKey();
  final _listController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _filteredCommands = widget.commands;

    // Focus the search field when the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _listController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _filterCommands();
  }

  void _filterCommands() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredCommands = widget.commands;
      } else {
        _filteredCommands = widget.commands.where((command) {
          return command.label.toLowerCase().contains(query) ||
              (command.description?.toLowerCase().contains(query) ?? false) ||
              (command.category?.toLowerCase().contains(query) ?? false);
        }).toList();
      }
      _selectedIndex = 0;
    });
    // The highlight is back on the first result, so show it
    if (_listController.hasClients) _listController.jumpTo(0);
  }

  void _executeCommand(HuxCommandItem command) {
    // Close the palette first, so a command that opens a dialog or sheet
    // isn't closed again straight away
    Navigator.of(context).pop();
    widget.onCommandSelected?.call(command);
    command.onExecute();
  }

  /// Moves the highlight by [delta], wrapping around, and keeps it visible.
  void _moveSelection(int delta) {
    final count = _filteredCommands.length;
    if (count == 0) return;
    final previous = _selectedIndex;
    setState(() => _selectedIndex = (_selectedIndex + delta) % count);
    // Compare indexes rather than using delta, so wrapping scrolls correctly
    final movedDown = _selectedIndex > previous;
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected(
          movedDown
              ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
              : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ));
  }

  /// Scrolls the highlighted row into view. A row far off screen isn't built
  /// yet, so jump near its estimated position first, then align it exactly.
  void _revealSelected(ScrollPositionAlignmentPolicy policy,
      {bool estimated = false}) {
    if (!mounted) return;
    final row = _selectedKey.currentContext;
    if (row != null && row.mounted) {
      Scrollable.ensureVisible(row, alignmentPolicy: policy);
      return;
    }
    if (estimated || !_listController.hasClients) return;
    final position = _listController.position;
    final count = _filteredCommands.length;
    final rowExtent =
        (position.maxScrollExtent + position.viewportDimension) / count;
    _listController.jumpTo(
      (rowExtent * _selectedIndex).clamp(0.0, position.maxScrollExtent),
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _revealSelected(policy, estimated: true),
    );
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        _moveSelection(1);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        _moveSelection(-1);
      } else if (event.logicalKey == LogicalKeyboardKey.enter) {
        if (_filteredCommands.isNotEmpty) {
          _executeCommand(_filteredCommands[_selectedIndex]);
        }
      } else if (event.logicalKey == LogicalKeyboardKey.escape) {
        Navigator.of(context).pop();
        widget.onClose?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: _handleKeyEvent,
      child: PopScope(
        canPop: true,
        onPopInvokedWithResult: (bool didPop, dynamic result) {
          if (didPop) {
            widget.onClose?.call();
          }
        },
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).pop();
            widget.onClose?.call();
          },
          behavior: HitTestBehavior.opaque,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: GestureDetector(
              onTap: () {}, // Prevent taps inside from closing
              child: Center(
                child: SizedBox(
                  height:
                      500, // viewport to keep the bar visually centered; grow/shrink from top
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: 600,
                      decoration: BoxDecoration(
                        color: HuxTokens.surfaceElevated(context),
                        borderRadius: BorderRadius.circular(HuxRadius.xxl),
                        border: Border.all(
                          color: HuxTokens.borderPrimary(context),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: HuxTokens.shadowColor(context)
                                .withValues(alpha: 0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildSearchInput(context),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Divider(
                              height: 1,
                              color: HuxTokens.borderSecondary(context),
                            ),
                          ),
                          // Flexible lets a long list scroll inside the panel
                          Flexible(child: _buildCommandList(context)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchInput(BuildContext context) {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      decoration: InputDecoration(
        hintText: widget.placeholder,
        hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: HuxTokens.textSecondary(context),
            ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      ),
      onChanged: (_) => _filterCommands(),
      textInputAction: TextInputAction.search,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: HuxTokens.textPrimary(context),
          ),
    );
  }

  Widget _buildCommandList(BuildContext context) {
    if (_filteredCommands.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.builder(
      controller: _listController,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      shrinkWrap: true,
      itemCount: _filteredCommands.length,
      itemBuilder: (context, index) {
        final command = _filteredCommands[index];
        final isSelected = index == _selectedIndex;

        return KeyedSubtree(
          key: isSelected ? _selectedKey : null,
          child: _buildCommandItem(context, command, isSelected),
        );
      },
    );
  }

  Widget _buildCommandItem(
      BuildContext context, HuxCommandItem command, bool isSelected) {
    return Material(
      color: isSelected ? HuxTokens.surfaceHover(context) : Colors.transparent,
      borderRadius: BorderRadius.circular(HuxRadius.xl),
      child: InkWell(
        onTap: () => _executeCommand(command),
        borderRadius: BorderRadius.circular(HuxRadius.xl),
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) {
            if (states.contains(WidgetState.hovered)) {
              return HuxTokens.surfaceHover(context);
            }
            return null;
          },
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              if (command.icon != null) ...[
                Icon(
                  command.icon,
                  size: 18,
                  color: HuxTokens.iconPrimary(context),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  command.label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: HuxTokens.textPrimary(context),
                      ),
                ),
              ),
              if (command.shortcut != null) ...[
                const SizedBox(width: 8),
                HuxKBD(shortcut: command.shortcut!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            size: 32,
            color: HuxTokens.iconSecondary(context),
          ),
          const SizedBox(height: 12),
          Text(
            widget.emptyText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: HuxTokens.textSecondary(context),
                ),
          ),
        ],
      ),
    );
  }
}

/// Shows the HuxCommand dialog with keyboard shortcut support
///
/// This function handles the CMD+K (or Ctrl+K) shortcut to open the command palette
/// and provides a convenient way to show the command dialog.
///
/// Example:
/// ```dart
/// showHuxCommand(
///   context: context,
///   commands: [
///     HuxCommandItem(
///       id: 'new-file',
///       label: 'New File',
///       onExecute: () => print('New file'),
///     ),
///   ],
/// );
/// ```
Future<void> showHuxCommand({
  required BuildContext context,
  required List<HuxCommandItem> commands,
  String placeholder = 'Type a command or search...',
  String emptyText = 'No commands found',
  ValueChanged<HuxCommandItem>? onCommandSelected,
  VoidCallback? onClose,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: HuxTokens.overlay(context),
    builder: (context) => HuxCommand(
      commands: commands,
      placeholder: placeholder,
      emptyText: emptyText,
      onCommandSelected: onCommandSelected,
      onClose: onClose,
    ),
  );
}
