import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Adds standard menu keyboard behavior to a list of focusable items.
///
/// - Arrow Down / Arrow Up move focus to the next / previous item.
/// - Typing a character calls [onTypeAhead], which can move focus to a
///   matching item.
///
/// Enter and Space already activate a focused `InkWell`, and Escape closes
/// the surrounding route, so those need no extra handling.
class HuxMenuKeyboard extends StatelessWidget {
  /// Creates menu keyboard handling around [child].
  const HuxMenuKeyboard({super.key, required this.child, this.onTypeAhead});

  /// The menu items. Each item should be focusable (for example an `InkWell`).
  final Widget child;

  /// Called with a typed printable character. Return true if handled.
  final bool Function(String character)? onTypeAhead;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowDown): NextFocusIntent(),
        SingleActivator(LogicalKeyboardKey.arrowUp): PreviousFocusIntent(),
      },
      child: FocusTraversalGroup(
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (node, event) {
            final character = event.character;
            if (onTypeAhead == null ||
                event is KeyUpEvent ||
                character == null ||
                character.trim().isEmpty) {
              return KeyEventResult.ignored;
            }
            return onTypeAhead!(character)
                ? KeyEventResult.handled
                : KeyEventResult.ignored;
          },
          child: child,
        ),
      ),
    );
  }

  /// Returns the index of the first label after [from] that starts with
  /// [character] (case-insensitive), wrapping around. Returns -1 if none.
  static int findMatch(List<String?> labels, String character, int from) {
    final needle = character.toLowerCase();
    for (var offset = 1; offset <= labels.length; offset++) {
      final i = (from + offset) % labels.length;
      final label = labels[i];
      if (label != null && label.toLowerCase().startsWith(needle)) return i;
    }
    return -1;
  }
}

/// Opens a menu when Arrow Down, Arrow Up or Alt+Arrow Down is pressed while
/// a descendant (such as the trigger button) has focus.
class HuxMenuTriggerKeys extends StatelessWidget {
  /// Creates key handling for a menu trigger.
  const HuxMenuTriggerKeys({
    super.key,
    required this.child,
    required this.onOpen,
  });

  /// The trigger widget, which must be focusable itself.
  final Widget child;

  /// Opens the menu.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        final key = event.logicalKey;
        if (key == LogicalKeyboardKey.arrowDown ||
            key == LogicalKeyboardKey.arrowUp) {
          onOpen();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }
}
