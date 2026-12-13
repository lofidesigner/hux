import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

Future<void> pressCommandK(WidgetTester tester, {bool apple = true}) async {
  final modifier =
      apple ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
  await tester.sendKeyUpEvent(modifier);
  await tester.pumpAndSettle();
}

void main() {
  final commands = [
    HuxCommandItem(id: 'alpha', label: 'Alpha', onExecute: () {}),
  ];

  testWidgets('opens around MaterialApp with nothing focused', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(
      HuxCommandShortcuts.wrapper(
        commands: commands,
        child: const MaterialApp(home: Scaffold(body: Text('Page'))),
      ),
    );

    await pressCommandK(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Alpha'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('opens when placed inside the app', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(
      MaterialApp(
        home: HuxCommandShortcuts.wrapper(
          commands: commands,
          child: const Scaffold(body: Text('Page')),
        ),
      ),
    );

    await pressCommandK(tester);

    expect(find.text('Alpha'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('uses Ctrl+K outside Apple platforms', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await tester.pumpWidget(
      HuxCommandShortcuts.wrapper(
        commands: commands,
        child: const MaterialApp(home: Scaffold(body: Text('Page'))),
      ),
    );

    await pressCommandK(tester, apple: true);
    expect(find.text('Alpha'), findsNothing);

    await pressCommandK(tester, apple: false);
    expect(find.text('Alpha'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('pressing it again does not stack palettes', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(
      HuxCommandShortcuts.wrapper(
        commands: commands,
        child: const MaterialApp(home: Scaffold(body: Text('Page'))),
      ),
    );

    await pressCommandK(tester);
    await pressCommandK(tester);

    expect(find.byType(HuxCommand), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a page covered by another page does not open its palette',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: HuxCommandShortcuts.wrapper(
          commands: commands,
          child: const Scaffold(body: Text('Page')),
        ),
      ),
    );
    unawaited(navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Other page')),
      ),
    ));
    await tester.pumpAndSettle();

    await pressCommandK(tester);
    expect(find.text('Alpha'), findsNothing);

    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    await pressCommandK(tester);
    expect(find.text('Alpha'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });
}
