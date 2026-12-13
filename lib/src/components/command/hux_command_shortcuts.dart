import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'hux_command_item.dart';
import 'hux_command.dart';

/// A utility class for handling keyboard shortcuts for the command palette
class HuxCommandShortcuts {
  HuxCommandShortcuts._();

  /// Returns a key handler that opens the command palette on CMD+K (or Ctrl+K)
  ///
  /// For custom integrations. [context] must be inside a `MaterialApp`, and the
  /// handler only runs while its listener has focus. For app-wide access, use
  /// [wrapper] instead.
  ///
  /// Example:
  /// ```dart
  /// // Inside a page, below MaterialApp
  /// Focus(
  ///   autofocus: true,
  ///   onKeyEvent: (node, event) {
  ///     HuxCommandShortcuts.handleKeyEvent(
  ///       context: context,
  ///       commands: myCommands,
  ///     )(event);
  ///     return KeyEventResult.ignored;
  ///   },
  ///   child: pageContent,
  /// )
  /// ```
  static void Function(KeyEvent) handleKeyEvent({
    required BuildContext context,
    required List<HuxCommandItem> commands,
    String placeholder = 'Type a command or search...',
    String emptyText = 'No commands found',
    ValueChanged<HuxCommandItem>? onCommandSelected,
    VoidCallback? onClose,
  }) {
    return (KeyEvent event) {
      if (_isCommandK(event, Theme.of(context).platform)) {
        showHuxCommand(
          context: context,
          commands: commands,
          placeholder: placeholder,
          emptyText: emptyText,
          onCommandSelected: onCommandSelected,
          onClose: onClose,
        );
      }
    };
  }

  /// Wraps your app so CMD+K (Ctrl+K on other platforms) opens the command
  /// palette from anywhere, whether or not a widget has focus.
  ///
  /// Place it around your `MaterialApp`, or anywhere inside it.
  ///
  /// Example:
  /// ```dart
  /// HuxCommandShortcuts.wrapper(
  ///   commands: myCommands,
  ///   child: MaterialApp(
  ///     home: MyHomePage(),
  ///   ),
  /// )
  /// ```
  static Widget wrapper({
    required List<HuxCommandItem> commands,
    required Widget child,
    String placeholder = 'Type a command or search...',
    String emptyText = 'No commands found',
    ValueChanged<HuxCommandItem>? onCommandSelected,
    VoidCallback? onClose,
  }) {
    return _HuxCommandShortcutScope(
      commands: commands,
      placeholder: placeholder,
      emptyText: emptyText,
      onCommandSelected: onCommandSelected,
      onClose: onClose,
      child: child,
    );
  }

  /// Whether [event] is CMD+K on Apple platforms or Ctrl+K elsewhere.
  static bool _isCommandK(KeyEvent event, TargetPlatform platform) {
    if (event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.keyK) {
      return false;
    }
    final isApple =
        platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;
    return isApple
        ? HardwareKeyboard.instance.isMetaPressed
        : HardwareKeyboard.instance.isControlPressed;
  }
}

/// Listens for CMD+K app-wide and opens the command palette.
class _HuxCommandShortcutScope extends StatefulWidget {
  const _HuxCommandShortcutScope({
    required this.commands,
    required this.placeholder,
    required this.emptyText,
    required this.onCommandSelected,
    required this.onClose,
    required this.child,
  });

  final List<HuxCommandItem> commands;
  final String placeholder;
  final String emptyText;
  final ValueChanged<HuxCommandItem>? onCommandSelected;
  final VoidCallback? onClose;
  final Widget child;

  @override
  State<_HuxCommandShortcutScope> createState() =>
      _HuxCommandShortcutScopeState();
}

class _HuxCommandShortcutScopeState extends State<_HuxCommandShortcutScope> {
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    // A global handler works without focus, unlike a Focus-based listener
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (!mounted) return false;
    // Inside a page, only react while that page is on top, so a covered page
    // doesn't open its palette. Around MaterialApp there's no route and the
    // shortcut stays app-wide.
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;
    final target = _paletteContext();
    if (target == null) return false;
    if (!HuxCommandShortcuts._isCommandK(event, Theme.of(target).platform)) {
      return false;
    }
    if (!_isOpen) _open(target);
    return true;
  }

  /// A context that can show a dialog: this one when the wrapper sits inside
  /// a `MaterialApp`, otherwise the overlay of the first navigator below it.
  BuildContext? _paletteContext() {
    if (Navigator.maybeOf(context) != null) return context;
    NavigatorState? navigator;
    void visit(Element element) {
      if (navigator != null) return;
      if (element is StatefulElement && element.state is NavigatorState) {
        navigator = element.state as NavigatorState;
        return;
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return navigator?.overlay?.context;
  }

  Future<void> _open(BuildContext target) async {
    _isOpen = true;
    try {
      await showHuxCommand(
        context: target,
        commands: widget.commands,
        placeholder: widget.placeholder,
        emptyText: widget.emptyText,
        onCommandSelected: widget.onCommandSelected,
        onClose: widget.onClose,
      );
    } finally {
      _isOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
