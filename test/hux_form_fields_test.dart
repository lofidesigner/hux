import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

Widget _form(GlobalKey<FormState> key, Widget child) => MaterialApp(
      home: Scaffold(body: Form(key: key, child: child)),
    );

void main() {
  group('HuxCheckboxFormField', () {
    testWidgets('shows error until checked', (tester) async {
      final key = GlobalKey<FormState>();
      await tester.pumpWidget(_form(
        key,
        HuxCheckboxFormField(
          label: 'Accept terms',
          validator: (v) => (v ?? false) ? null : 'Please accept',
        ),
      ));
      expect(find.text('Please accept'), findsNothing);
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Please accept'), findsOneWidget);

      await tester.tap(find.byType(HuxCheckbox));
      await tester.pump();
      expect(key.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Please accept'), findsNothing);
    });

    testWidgets('onSaved receives the value', (tester) async {
      final key = GlobalKey<FormState>();
      bool? saved;
      await tester.pumpWidget(_form(
        key,
        HuxCheckboxFormField(initialValue: true, onSaved: (v) => saved = v),
      ));
      key.currentState!.save();
      expect(saved, isTrue);
    });
  });

  group('HuxSwitchFormField', () {
    testWidgets('toggles and reports changes', (tester) async {
      final key = GlobalKey<FormState>();
      bool? changed;
      await tester.pumpWidget(_form(
        key,
        HuxSwitchFormField(label: 'Notify me', onChanged: (v) => changed = v),
      ));
      expect(find.text('Notify me'), findsOneWidget);
      await tester.tap(find.byType(HuxSwitch));
      await tester.pumpAndSettle();
      expect(changed, isTrue);
    });

    testWidgets('validates', (tester) async {
      final key = GlobalKey<FormState>();
      await tester.pumpWidget(_form(
        key,
        HuxSwitchFormField(validator: (v) => (v ?? false) ? null : 'Required'),
      ));
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
    });
  });

  group('HuxSliderFormField', () {
    testWidgets('shows label and validates', (tester) async {
      final key = GlobalKey<FormState>();
      await tester.pumpWidget(_form(
        key,
        HuxSliderFormField(
          label: 'Volume',
          initialValue: 5,
          validator: (v) => (v ?? 0) < 10 ? 'Too quiet' : null,
        ),
      ));
      expect(find.text('Volume'), findsOneWidget);
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Too quiet'), findsOneWidget);
    });

    testWidgets('reset restores the initial value', (tester) async {
      final key = GlobalKey<FormState>();
      double? saved;
      await tester.pumpWidget(_form(
        key,
        HuxSliderFormField(initialValue: 30, onSaved: (v) => saved = v),
      ));
      key.currentState!.reset();
      key.currentState!.save();
      expect(saved, 30);
    });
  });
}
