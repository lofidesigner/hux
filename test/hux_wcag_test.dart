import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

void main() {
  group('HuxWCAG.getRelativeLuminance', () {
    test('white is 1 and black is 0', () {
      expect(HuxWCAG.getRelativeLuminance(Colors.white), closeTo(1, 0.001));
      expect(HuxWCAG.getRelativeLuminance(Colors.black), closeTo(0, 0.001));
    });

    test('mid grey matches the WCAG formula', () {
      // #777777 has a relative luminance of about 0.184
      expect(
        HuxWCAG.getRelativeLuminance(const Color(0xFF777777)),
        closeTo(0.184, 0.002),
      );
    });
  });

  group('HuxWCAG.calculateContrastRatio', () {
    test('black on white is 21:1', () {
      expect(
        HuxWCAG.calculateContrastRatio(Colors.black, Colors.white),
        closeTo(21, 0.01),
      );
    });

    test('is symmetric', () {
      const a = Color(0xFF665CFF);
      expect(
        HuxWCAG.calculateContrastRatio(a, Colors.white),
        HuxWCAG.calculateContrastRatio(Colors.white, a),
      );
    });

    test('same color is 1:1', () {
      expect(
        HuxWCAG.calculateContrastRatio(Colors.red, Colors.red),
        closeTo(1, 0.001),
      );
    });
  });

  group('HuxWCAG.meetsContrastAA', () {
    test('passes black on white', () {
      expect(
        HuxWCAG.meetsContrastAA(
          foreground: Colors.black,
          background: Colors.white,
        ),
        isTrue,
      );
    });

    test('fails light grey on white for normal text', () {
      expect(
        HuxWCAG.meetsContrastAA(
          foreground: const Color(0xFFBBBBBB),
          background: Colors.white,
        ),
        isFalse,
      );
    });

    test('uses 3:1 for large text', () {
      // #949494 on white is about 3.03:1
      const grey = Color(0xFF949494);
      expect(
        HuxWCAG.meetsContrastAA(foreground: grey, background: Colors.white),
        isFalse,
      );
      expect(
        HuxWCAG.meetsContrastAA(
          foreground: grey,
          background: Colors.white,
          isLargeText: true,
        ),
        isTrue,
      );
    });
  });

  group('HuxWCAG.getContrastingTextColor', () {
    Future<Color> pick(WidgetTester tester, Color bg) async {
      late Color result;
      await tester.pumpWidget(
        MaterialApp(
          theme: HuxTheme.lightTheme,
          home: Builder(
            builder: (context) {
              result = HuxWCAG.getContrastingTextColor(
                backgroundColor: bg,
                context: context,
              );
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('picks white text on a dark background', (tester) async {
      expect(await pick(tester, const Color(0xFF1E1B4B)), HuxColors.white);
    });

    testWidgets('picks black text on a light background', (tester) async {
      expect(await pick(tester, const Color(0xFFFDE68A)), HuxColors.black);
    });
  });
}
