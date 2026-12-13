import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';
import 'package:hux/src/utils/hux_menu_keyboard.dart';

Widget _app(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('HuxDropdown keyboard', () {
    const items = [
      HuxDropdownItem(value: 'apple', child: Text('Apple')),
      HuxDropdownItem(value: 'banana', child: Text('Banana')),
      HuxDropdownItem(value: 'cherry', child: Text('Cherry')),
    ];

    Future<void> focusTrigger(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }

    testWidgets('arrow down opens, arrows move, enter selects', (tester) async {
      String? selected;
      await tester.pumpWidget(_app(HuxDropdown<String>(
        items: items,
        onChanged: (v) => selected = v,
      )));
      await focusTrigger(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsOneWidget);

      // First item is focused; move to the second and select it
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, 'banana');
    });

    testWidgets('type-ahead jumps to a matching item', (tester) async {
      String? selected;
      await tester.pumpWidget(_app(HuxDropdown<String>(
        items: items,
        onChanged: (v) => selected = v,
      )));
      await focusTrigger(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, 'cherry');
    });

    testWidgets('escape closes without selecting', (tester) async {
      String? selected;
      await tester.pumpWidget(_app(HuxDropdown<String>(
        items: items,
        onChanged: (v) => selected = v,
      )));
      await focusTrigger(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsNothing);
      expect(selected, isNull);
    });

    testWidgets('keys do not open a disabled dropdown', (tester) async {
      await tester.pumpWidget(_app(HuxDropdown<String>(
        items: items,
        isDisabled: true,
        onChanged: (_) {},
      )));
      await focusTrigger(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(find.text('Banana'), findsNothing);
    });

    test('findMatch wraps around and skips nulls', () {
      final labels = ['Apple', null, 'Avocado', 'Banana'];
      // Avocado comes after Apple
      expect(HuxMenuKeyboard.findMatch(labels, 'a', 0), 2);
      // From Avocado it wraps back to Apple
      expect(HuxMenuKeyboard.findMatch(labels, 'a', 2), 0);
      expect(HuxMenuKeyboard.findMatch(labels, 'z', 0), -1);
    });
  });

  group('HuxContextMenu keyboard', () {
    testWidgets('shift+F10 opens, arrows and enter activate', (tester) async {
      var copied = 0;
      var pasted = 0;
      await tester.pumpWidget(_app(HuxContextMenu(
        menuItems: [
          HuxContextMenuItem(text: 'Copy', onTap: () => copied++),
          const HuxContextMenuDivider(),
          HuxContextMenuItem(text: 'Paste', onTap: () => pasted++),
        ],
        child: Focus(
          autofocus: true,
          child: const SizedBox(width: 100, height: 100),
        ),
      )));
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(find.text('Paste'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(pasted, 1);
      expect(copied, 0);
    });

    testWidgets('shift+F10 does nothing when disabled', (tester) async {
      await tester.pumpWidget(_app(HuxContextMenu(
        isDisabled: true,
        menuItems: [HuxContextMenuItem(text: 'Paste', onTap: () {})],
        child: Focus(
          autofocus: true,
          child: const SizedBox(width: 100, height: 100),
        ),
      )));
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(find.text('Paste'), findsNothing);
    });
  });
}
