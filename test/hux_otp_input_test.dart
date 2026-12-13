import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

void main() {
  group('HuxOtpInput', () {
    test('asserts when length is zero', () {
      expect(
        () => HuxOtpInput(length: 0),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            'length must be > 0',
          ),
        ),
      );
    });

    testWidgets('renders when length is positive', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: HuxOtpInput(length: 4),
          ),
        ),
      );

      expect(find.byType(TextField), findsNWidgets(4));
    });

    testWidgets('shows validator errors as digits are typed, without a Form',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HuxOtpInput(
              length: 4,
              validator: (v) => (v ?? '').length < 4 ? 'Too short' : null,
            ),
          ),
        ),
      );
      expect(find.text('Too short'), findsNothing);

      await tester.enterText(find.byType(TextField).first, '1');
      await tester.pump();

      expect(find.text('Too short'), findsOneWidget);
    });
  });
}
