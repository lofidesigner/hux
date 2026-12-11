import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

/// Opens the picker from a button and collects what it returns.
Future<List<TimeOfDay?>> _open(WidgetTester tester, TimeOfDay initial) async {
  final results = <TimeOfDay?>[];
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showHuxTimePickerDialog(
            context: context,
            initialTime: initial,
          ).then(results.add),
          child: const Text('Open'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return results;
}

/// The large hour or minute digits at the top of the picker.
Finder _header(String text) => find.text(text).hitTestable().first;

Finder _inList(String text) => find
    .descendant(of: find.byType(ListView), matching: find.text(text))
    .hitTestable();

void main() {
  group('showHuxTimePickerDialog', () {
    testWidgets('choosing an hour moves on to minutes and stays open',
        (tester) async {
      final results = await _open(tester, const TimeOfDay(hour: 9, minute: 30));
      await tester.tap(_header('09'));
      await tester.pumpAndSettle();
      await tester.tap(_inList('11'));
      await tester.pumpAndSettle();

      expect(results, isEmpty, reason: 'still open after the hour');
      // The minute list is open, centred on the current minute
      expect(_inList('30'), findsOneWidget);

      await tester.tap(_inList('32'));
      await tester.pumpAndSettle();
      expect(results, [const TimeOfDay(hour: 11, minute: 32)]);
    });

    testWidgets('lists open scrolled to the selected value', (tester) async {
      await _open(tester, const TimeOfDay(hour: 18, minute: 45));
      await tester.tap(_header('18'));
      await tester.pumpAndSettle();
      expect(_inList('18'), findsOneWidget);
      expect(_inList('00'), findsNothing);

      await tester.tap(_header('45'));
      await tester.pumpAndSettle();
      expect(_inList('45'), findsOneWidget);
    });

    testWidgets('lists near the end do not scroll past it', (tester) async {
      await _open(tester, const TimeOfDay(hour: 23, minute: 59));
      await tester.tap(_header('59'));
      await tester.pumpAndSettle();
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      expect(position.pixels, position.maxScrollExtent);
      expect(_inList('59'), findsOneWidget);
    });

    testWidgets('choosing only a minute keeps the hour', (tester) async {
      final results = await _open(tester, const TimeOfDay(hour: 7, minute: 5));
      await tester.tap(_header('05'));
      await tester.pumpAndSettle();
      await tester.tap(_inList('07'));
      await tester.pumpAndSettle();
      expect(results, [const TimeOfDay(hour: 7, minute: 7)]);
    });

    testWidgets('tapping outside cancels', (tester) async {
      final results = await _open(tester, const TimeOfDay(hour: 9, minute: 30));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(results, [null]);
    });
  });
}
