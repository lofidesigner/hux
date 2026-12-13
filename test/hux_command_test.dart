import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

void main() {
  final commands = [
    for (var i = 0; i < 40; i++)
      HuxCommandItem(id: '$i', label: 'Command $i', onExecute: () {}),
  ];

  Future<void> openPalette(
    WidgetTester tester,
    List<HuxCommandItem> commands,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: HuxTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: HuxButton(
              onPressed: () =>
                  showHuxCommand(context: context, commands: commands),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('a long list scrolls instead of overflowing', (tester) async {
    await openPalette(tester, commands);

    expect(tester.takeException(), isNull);
    expect(find.text('Command 0'), findsOneWidget);
    expect(find.text('Command 39'), findsNothing);
  });

  testWidgets('arrow keys scroll the highlighted command into view',
      (tester) async {
    await openPalette(tester, commands);

    for (var i = 0; i < 30; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }

    expect(find.text('Command 30').hitTestable(), findsOneWidget);

    // Wrapping back to the top brings the first command back into view
    for (var i = 0; i < 10; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(find.text('Command 0').hitTestable(), findsOneWidget);
  });

  testWidgets('arrow keys with no matches do nothing', (tester) async {
    await openPalette(tester, commands);
    await tester.enterText(find.byType(TextField), 'nothing matches this');
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a command can open a dialog of its own', (tester) async {
    late BuildContext pageContext;
    await tester.pumpWidget(
      MaterialApp(
        theme: HuxTheme.lightTheme,
        home: Builder(
          builder: (context) {
            pageContext = context;
            return Scaffold(
              body: HuxButton(
                onPressed: () => showHuxCommand(
                  context: context,
                  commands: [
                    HuxCommandItem(
                      id: 'dialog',
                      label: 'Open dialog',
                      onExecute: () => showDialog<void>(
                        context: pageContext,
                        builder: (_) => const AlertDialog(
                          content: Text('Dialog from command'),
                        ),
                      ),
                    ),
                  ],
                ),
                child: const Text('Open'),
              ),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();

    expect(find.byType(HuxCommand), findsNothing);
    expect(find.text('Dialog from command'), findsOneWidget);
  });
}
