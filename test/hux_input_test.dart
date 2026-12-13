import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

Widget _wrap(Widget child, {double textScale = 1}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

double _decoratorHeight(WidgetTester tester) =>
    tester.getSize(find.byType(InputDecorator)).height;

void main() {
  group('HuxInput height', () {
    testWidgets('defaults to a fixed 40px box', (tester) async {
      await tester.pumpWidget(_wrap(const HuxInput(hint: 'Name')));
      expect(_decoratorHeight(tester), moreOrLessEquals(40, epsilon: 0.5));
    });

    testWidgets('keeps 40px with prefix and suffix icons', (tester) async {
      await tester.pumpWidget(_wrap(const HuxInput(
        hint: 'Search',
        prefixIcon: Icon(Icons.search),
        suffixIcon: Icon(Icons.close),
      )));
      expect(_decoratorHeight(tester), moreOrLessEquals(40, epsilon: 0.5));
    });

    testWidgets('error text renders below without squeezing the box',
        (tester) async {
      await tester.pumpWidget(_wrap(const HuxInput(hint: 'Name')));
      final inputTop = tester.getTopLeft(find.byType(EditableText)).dy;
      final inputHeight = tester.getSize(find.byType(EditableText)).height;

      await tester.pumpWidget(
        _wrap(const HuxInput(hint: 'Name', errorText: 'Required')),
      );

      expect(find.text('Required'), findsOneWidget);
      expect(_decoratorHeight(tester), greaterThan(40));
      expect(tester.getSize(find.byType(EditableText)).height, inputHeight);
      expect(
        tester.getTopLeft(find.text('Required')).dy,
        greaterThan(inputTop + inputHeight),
      );
    });

    testWidgets('respects a custom height', (tester) async {
      await tester.pumpWidget(_wrap(const HuxInput(hint: 'Name', height: 48)));
      expect(_decoratorHeight(tester), moreOrLessEquals(48, epsilon: 0.5));
    });

    testWidgets('height: null hugs content', (tester) async {
      await tester
          .pumpWidget(_wrap(const HuxInput(hint: 'Name', height: null)));
      // 14px * 1.4 line height + 12px vertical padding on each side
      expect(_decoratorHeight(tester), moreOrLessEquals(43.6, epsilon: 0.5));
    });

    testWidgets('multi-line fields grow past the fixed height', (tester) async {
      await tester.pumpWidget(
        _wrap(const HuxInput(hint: 'Notes', minLines: 3, maxLines: 5)),
      );
      expect(_decoratorHeight(tester), greaterThan(40));
    });

    testWidgets('grows with large system text scale', (tester) async {
      await tester.pumpWidget(
        _wrap(const HuxInput(hint: 'Name'), textScale: 3),
      );
      expect(_decoratorHeight(tester), greaterThan(40));
    });
  });

  group('HuxInput readOnly', () {
    testWidgets('blocks typing but keeps the field enabled', (tester) async {
      final controller = TextEditingController(text: 'fixed');
      await tester.pumpWidget(
        _wrap(HuxInput(controller: controller, readOnly: true)),
      );

      await tester.enterText(find.byType(TextField), 'changed');
      expect(controller.text, 'fixed');
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
    });
  });
}
