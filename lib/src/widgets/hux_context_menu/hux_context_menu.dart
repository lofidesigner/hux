import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../theme/hux_tokens.dart';
import '../../utils/hux_menu_keyboard.dart';
import 'hux_context_menu_item.dart';
import 'hux_context_menu_divider.dart';
import '../../theme/hux_spacing.dart';

/// HuxContextMenu wraps a child widget and displays a context menu on right-click
///
/// Provides a consistent, themed context menu that follows the Hux UI design system.
/// The menu automatically positions itself to avoid screen overflow and supports
/// keyboard navigation.
///
/// Example:
/// ```dart
/// HuxContextMenu(
///   menuItems: [
///     HuxContextMenuItem(
///       text: 'Copy',
///       icon: Icons.copy,
///       onTap: () => print('Copy'),
///     ),
///     HuxContextMenuItem(
///       text: 'Paste',
///       icon: Icons.paste,
///       onTap: () => print('Paste'),
///       isDisabled: true,
///     ),
///     HuxContextMenuDivider(),
///     HuxContextMenuItem(
///       text: 'Delete',
///       icon: Icons.delete,
///       onTap: () => print('Delete'),
///       isDestructive: true,
///     ),
///   ],
///   child: Container(
///     padding: EdgeInsets.all(20),
///     child: Text('Right-click me!'),
///   ),
/// )
/// ```
class HuxContextMenu extends StatelessWidget {
  /// Creates a HuxContextMenu widget.
  ///
  /// The [child] and [menuItems] parameters are required.
  const HuxContextMenu({
    super.key,
    required this.child,
    required this.menuItems,
    @Deprecated('Use isDisabled instead. Will be removed in 2.0.')
    this.enabled = true,
    this.isDisabled = false,
  });

  /// The child widget that will trigger the context menu on right-click
  final Widget child;

  /// List of menu items to display in the context menu
  final List<Widget> menuItems;

  /// Whether the field accepts input.
  @Deprecated('Use isDisabled instead. Will be removed in 2.0.')
  final bool enabled;

  /// Whether the component is disabled. Matches the `isDisabled` flag used by
  /// `HuxButton`, `HuxCheckbox`, `HuxSwitch` and the other Hux controls.
  final bool isDisabled;

  // ignore: deprecated_member_use_from_same_package
  bool get _isEnabled => enabled && !isDisabled;

  @override
  Widget build(BuildContext context) {
    if (!_isEnabled || menuItems.isEmpty) {
      return child;
    }

    final Widget contextMenuWidget = Focus(
      // Shift+F10 or the Menu key opens the menu from a focused descendant
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        final key = event.logicalKey;
        final isShiftF10 = key == LogicalKeyboardKey.f10 &&
            HardwareKeyboard.instance.isShiftPressed;
        if (isShiftF10 || key == LogicalKeyboardKey.contextMenu) {
          final box = context.findRenderObject() as RenderBox?;
          if (box == null) return KeyEventResult.ignored;
          _showContextMenu(
              context, box.localToGlobal(box.size.center(Offset.zero)));
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onSecondaryTapDown: (details) {
          _showContextMenu(context, details.globalPosition);
        },
        onLongPressStart: (details) {
          _showContextMenu(context, details.globalPosition);
        },
        child: child,
      ),
    );

    // Prevent browser context menu on web
    _disableBrowserContextMenu();

    return contextMenuWidget;
  }

  void _disableBrowserContextMenu() {
    if (kIsWeb) {
      BrowserContextMenu.disableContextMenu();
    }
  }

  void _showContextMenu(BuildContext context, Offset position) {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final Size overlaySize = overlay.size;

    // Calculate menu size estimation
    const double estimatedItemHeight = 40.0;
    const double menuPadding = 16.0;
    const double maxMenuWidth = 200.0;

    final double menuHeight =
        (menuItems.length * estimatedItemHeight) + menuPadding;
    const double menuWidth = maxMenuWidth;

    // Smart positioning to avoid overflow
    double left = position.dx;
    double top = position.dy;

    // Adjust horizontal position if menu would overflow
    if (left + menuWidth > overlaySize.width) {
      left = overlaySize.width - menuWidth - 8;
    }
    if (left < 8) {
      left = 8;
    }

    // Adjust vertical position if menu would overflow
    if (top + menuHeight > overlaySize.height) {
      top = overlaySize.height - menuHeight - 8;
    }
    if (top < 8) {
      top = 8;
    }

    showMenu<void>(
      context: context,
      position:
          RelativeRect.fromLTRB(left, top, left + menuWidth, top + menuHeight),
      items: [
        PopupMenuItem<void>(
          enabled: false,
          padding: EdgeInsets.zero,
          child: _HuxContextMenuContent(menuItems: menuItems),
        ),
      ],
      elevation: 0,
      color: Colors.transparent,
      shape: const RoundedRectangleBorder(),
    );
  }
}

/// Internal widget that renders the actual context menu content
class _HuxContextMenuContent extends StatefulWidget {
  const _HuxContextMenuContent({
    required this.menuItems,
  });

  final List<Widget> menuItems;

  @override
  State<_HuxContextMenuContent> createState() => _HuxContextMenuContentState();
}

class _HuxContextMenuContentState extends State<_HuxContextMenuContent> {
  late final List<FocusNode> _nodes = List.generate(
    widget.menuItems.length,
    (i) => FocusNode(debugLabel: 'HuxContextMenu item $i'),
  );

  List<String?> get _labels => widget.menuItems
      .map((item) =>
          item is HuxContextMenuItem && !item.isDisabled ? item.text : null)
      .toList();

  int get _firstEnabled => widget.menuItems
      .indexWhere((item) => item is HuxContextMenuItem && !item.isDisabled);

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  bool _typeAhead(String character) {
    final current = _nodes.indexWhere((node) => node.hasFocus);
    final match = HuxMenuKeyboard.findMatch(_labels, character, current);
    if (match < 0) return false;
    _nodes[match].requestFocus();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = widget.menuItems;
    final firstEnabled = _firstEnabled;
    return Container(
      constraints: const BoxConstraints(
        minWidth: 160,
        maxWidth: 240,
      ),
      decoration: BoxDecoration(
        color: HuxTokens.surfacePrimary(context),
        borderRadius: BorderRadius.circular(HuxRadius.xl),
        border: Border.all(
          color: HuxTokens.borderPrimary(context),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: HuxTokens.shadowColor(context),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: HuxMenuKeyboard(
          onTypeAhead: _typeAhead,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: menuItems.indexed.map((entry) {
              final (index, item) = entry;
              if (item is HuxContextMenuItem) {
                return _HuxContextMenuItemWrapper(
                  item: item,
                  focusNode: _nodes[index],
                  autofocus: index == firstEnabled,
                  onItemTap: () {
                    Navigator.of(context).pop();
                    item.onTap?.call();
                  },
                );
              } else if (item is HuxContextMenuDivider) {
                return item;
              } else {
                // Custom widget support
                return InkWell(
                  focusNode: _nodes[index],
                  onTap: () => Navigator.of(context).pop(),
                  child: item,
                );
              }
            }).toList(),
          ),
        ),
      ),
    );
  }
}

/// Internal wrapper for context menu items to handle tap events properly
class _HuxContextMenuItemWrapper extends StatelessWidget {
  const _HuxContextMenuItemWrapper({
    required this.item,
    required this.onItemTap,
    this.focusNode,
    this.autofocus = false,
  });

  final HuxContextMenuItem item;
  final VoidCallback onItemTap;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.isDisabled ? null : onItemTap,
        focusNode: focusNode,
        autofocus: autofocus,
        focusColor: HuxTokens.surfaceHover(context),
        borderRadius: BorderRadius.circular(HuxRadius.md),
        hoverColor: HuxTokens.surfaceHover(context),
        splashFactory: NoSplash.splashFactory, // Remove ripple effect
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.icon != null) ...[
                Icon(
                  item.icon,
                  size: 16,
                  color: _getIconColor(context),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  item.text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _getTextColor(context),
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTextColor(BuildContext context) {
    if (item.isDisabled) {
      return HuxTokens.textDisabled(context);
    } else if (item.isDestructive) {
      return HuxTokens.textDestructive(context);
    } else {
      return HuxTokens.textPrimary(context);
    }
  }

  Color _getIconColor(BuildContext context) {
    if (item.isDisabled) {
      return HuxTokens.textDisabled(context);
    } else if (item.isDestructive) {
      return HuxTokens.textDestructive(context);
    } else {
      return HuxTokens.iconSecondary(context);
    }
  }
}
