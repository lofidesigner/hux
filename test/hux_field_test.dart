import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child)),
    );

void main() {
  group('HuxField', () {
    testWidgets('shows label and helper text', (tester) async {
      await tester.pumpWidget(_wrap(const HuxField(
        label: 'Name',
        helperText: 'Your full name',
        child: SizedBox(height: 40),
      )));
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Your full name'), findsOneWidget);
    });

    testWidgets('error replaces helper text', (tester) async {
      await tester.pumpWidget(_wrap(const HuxField(
        helperText: 'Helper',
        errorText: 'Required',
        child: SizedBox(height: 40),
      )));
      expect(find.text('Required'), findsOneWidget);
      expect(find.text('Helper'), findsNothing);
    });
  });

  group('HuxInput', () {
    testWidgets('uses initialValue without a controller', (tester) async {
      await tester.pumpWidget(_wrap(const HuxInput(initialValue: 'hello')));
      expect(find.text('hello'), findsOneWidget);
    });

    testWidgets('maxLength blocks extra input without a counter',
        (tester) async {
      await tester.pumpWidget(_wrap(const HuxInput(maxLength: 3)));
      await tester.enterText(find.byType(TextField), 'abcdef');
      expect(find.text('abc'), findsOneWidget);
      expect(find.text('3/3'), findsNothing);
    });

    testWidgets('password toggle is labelled for screen readers',
        (tester) async {
      await tester.pumpWidget(_wrap(const HuxInput(obscureText: true)));
      expect(find.bySemanticsLabel('Show password'), findsOneWidget);
    });
  });

  group('HuxTextarea', () {
    testWidgets('accepts focusNode and readOnly', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester
          .pumpWidget(_wrap(HuxTextarea(focusNode: node, readOnly: true)));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.focusNode, node);
      expect(field.readOnly, isTrue);
    });

    testWidgets('shows character count', (tester) async {
      await tester.pumpWidget(
          _wrap(const HuxTextarea(maxLength: 10, showCharacterCount: true)));
      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.text('3 / 10'), findsOneWidget);
    });

    testWidgets('swapping controllers keeps the new text', (tester) async {
      final a = TextEditingController(text: 'a');
      final b = TextEditingController(text: 'b');
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      await tester.pumpWidget(_wrap(HuxTextarea(controller: a)));
      await tester.pumpWidget(_wrap(HuxTextarea(controller: b)));
      expect(find.text('b'), findsOneWidget);
    });
  });

  group('HuxDateInput', () {
    testWidgets('readOnly hides the calendar button', (tester) async {
      await tester.pumpWidget(_wrap(const HuxDateInput(readOnly: true)));
      expect(find.byType(HuxDatePicker), findsNothing);
    });

    testWidgets('forwards focusNode', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(_wrap(HuxDateInput(focusNode: node)));
      expect(tester.widget<TextField>(find.byType(TextField)).focusNode, node);
    });
  });

  group('HuxOtpInput validation', () {
    testWidgets('does not show validator error before validation',
        (tester) async {
      await tester.pumpWidget(_wrap(HuxOtpInput(
        length: 4,
        validator: (v) => (v?.length ?? 0) < 4 ? 'Enter the code' : null,
      )));
      expect(find.text('Enter the code'), findsNothing);
    });

    testWidgets('shows validator error when the Form validates',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(_wrap(Form(
        key: formKey,
        child: HuxOtpInput(
          length: 4,
          validator: (v) => (v?.length ?? 0) < 4 ? 'Enter the code' : null,
        ),
      )));
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter the code'), findsOneWidget);
    });
  });

  group('HuxDropdown field', () {
    const items = [
      HuxDropdownItem(value: 'a', child: Text('Apple')),
      HuxDropdownItem(value: 'b', child: Text('Banana')),
    ];

    testWidgets('shows label and helper text', (tester) async {
      await tester.pumpWidget(_wrap(const HuxDropdown<String>(
        items: items,
        label: 'Fruit',
        helperText: 'Pick one',
      )));
      expect(find.text('Fruit'), findsOneWidget);
      expect(find.text('Pick one'), findsOneWidget);
    });

    testWidgets('validates inside a Form', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(_wrap(Form(
        key: formKey,
        child: HuxDropdown<String>(
          items: items,
          label: 'Fruit',
          validator: (v) => v == null ? 'Required' : null,
        ),
      )));
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
    });
  });

  group('isDisabled', () {
    testWidgets('HuxInput isDisabled disables the field', (tester) async {
      await tester.pumpWidget(_wrap(const HuxInput(isDisabled: true)));
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    });

    testWidgets('HuxTextarea isDisabled disables the field', (tester) async {
      await tester.pumpWidget(_wrap(const HuxTextarea(isDisabled: true)));
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    });

    testWidgets('deprecated enabled: false still disables', (tester) async {
      // ignore: deprecated_member_use_from_same_package
      await tester.pumpWidget(_wrap(const HuxInput(enabled: false)));
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    });
  });
}
