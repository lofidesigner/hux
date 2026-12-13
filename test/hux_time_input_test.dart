import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

Widget _app(Widget child) => MaterialApp(
      home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child)),
    );

void main() {
  group('HuxTimeInput.parse / format', () {
    test('round-trips valid times', () {
      const time = TimeOfDay(hour: 7, minute: 5);
      expect(HuxTimeInput.format(time), '07:05');
      expect(HuxTimeInput.parse('07:05'), time);
      expect(HuxTimeInput.parse('7:05'), time);
    });

    test('rejects invalid times', () {
      expect(HuxTimeInput.parse('24:00'), isNull);
      expect(HuxTimeInput.parse('12:60'), isNull);
      expect(HuxTimeInput.parse('1230'), isNull);
      expect(HuxTimeInput.parse(''), isNull);
    });
  });

  group('HuxTimeInput', () {
    testWidgets('shows the initial time', (tester) async {
      await tester.pumpWidget(_app(
          const HuxTimeInput(initialTime: TimeOfDay(hour: 9, minute: 30))));
      expect(find.text('09:30'), findsOneWidget);
    });

    testWidgets('typing digits inserts the colon and parses', (tester) async {
      TimeOfDay? changed;
      await tester
          .pumpWidget(_app(HuxTimeInput(onTimeChanged: (t) => changed = t)));
      await tester.enterText(find.byType(TextField), '1445');
      await tester.pump();
      expect(find.text('14:45'), findsOneWidget);
      expect(changed, const TimeOfDay(hour: 14, minute: 45));
    });

    testWidgets('invalid complete times show an error', (tester) async {
      await tester.pumpWidget(_app(const HuxTimeInput()));
      await tester.enterText(find.byType(TextField), '2599');
      await tester.pump();
      expect(find.text('Enter a valid time (HH:MM)'), findsOneWidget);
    });

    testWidgets('validator runs in a Form', (tester) async {
      final key = GlobalKey<FormState>();
      await tester.pumpWidget(_app(Form(
        key: key,
        child: HuxTimeInput(validator: (t) => t == null ? 'Required' : null),
      )));
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
    });

    testWidgets('clock button opens the picker', (tester) async {
      await tester.pumpWidget(_app(const HuxTimeInput()));
      await tester.tap(find.byIcon(LucideIcons.clock));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(HuxTimePickerDialog), findsOneWidget);
    });

    testWidgets('readOnly hides the clock button', (tester) async {
      await tester.pumpWidget(_app(const HuxTimeInput(readOnly: true)));
      expect(find.byIcon(LucideIcons.clock), findsNothing);
    });

    testWidgets('isDisabled blocks input and hides the clock button',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: HuxTimeInput(
            isDisabled: true,
            initialTime: const TimeOfDay(hour: 9, minute: 30),
          ),
        ),
      ));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enabled, isFalse);
      expect(find.text('09:30'), findsOneWidget);
      expect(find.byIcon(LucideIcons.clock), findsNothing);
    });
  });
}
