import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hux/hux.dart';

Future<BuildContext> _context(WidgetTester tester, ThemeData theme) async {
  late BuildContext ctx;
  await tester.pumpWidget(MaterialApp(
    theme: theme,
    home: Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    }),
  ));
  return ctx;
}

void main() {
  group('HuxThemeData', () {
    testWidgets('defaults apply without the extension', (tester) async {
      final ctx = await _context(tester, HuxTheme.lightTheme);
      expect(HuxTokens.primary(ctx), HuxColors.black);
      expect(HuxTokens.textWarning(ctx), HuxColors.amber);
    });

    testWidgets('overrides are read by tokens', (tester) async {
      const brand = Color(0xFF665CFF);
      const warning = Color(0xFF123456);
      final ctx = await _context(
        tester,
        HuxTheme.lightTheme.copyWith(extensions: const [
          HuxThemeData(primary: brand, textWarning: warning),
        ]),
      );
      expect(HuxTokens.primary(ctx), brand);
      expect(HuxTokens.textWarning(ctx), warning);
      // Untouched tokens keep defaults
      expect(HuxTokens.textPrimary(ctx), HuxColors.black);
    });

    testWidgets('dark mode warning text uses the light amber', (tester) async {
      final ctx = await _context(tester, HuxTheme.darkTheme);
      expect(HuxTokens.textWarning(ctx), HuxColors.amberLight);
    });

    testWidgets('every token can be overridden', (tester) async {
      const c = Color(0xFF00FF00);
      final ctx = await _context(
        tester,
        HuxTheme.lightTheme.copyWith(extensions: const [
          HuxThemeData(
            focus: c,
            textTertiary: c,
            textDisabled: c,
            textInvert: c,
            surfaceHover: c,
            surfaceSelected: c,
            surfaceOverlay: c,
            iconPrimary: c,
            iconSecondary: c,
            overlay: c,
            shadowColor: c,
            buttonPrimaryHover: c,
            buttonSecondaryBackground: c,
            buttonSecondaryText: c,
            buttonSecondaryBorder: c,
            tabActiveBackground: c,
            tabHoverBackground: c,
            chartGrid: c,
            chartAxis: c,
            chartAxisText: c,
          ),
        ]),
      );
      final tokens = <Color Function(BuildContext)>[
        HuxTokens.focus,
        HuxTokens.textTertiary,
        HuxTokens.textDisabled,
        HuxTokens.textInvert,
        HuxTokens.surfaceHover,
        HuxTokens.surfaceSelected,
        HuxTokens.surfaceOverlay,
        HuxTokens.iconPrimary,
        HuxTokens.iconSecondary,
        HuxTokens.overlay,
        HuxTokens.shadowColor,
        HuxTokens.buttonPrimaryHover,
        HuxTokens.buttonSecondaryBackground,
        HuxTokens.buttonSecondaryText,
        HuxTokens.buttonSecondaryBorder,
        HuxTokens.tabActiveBackground,
        HuxTokens.tabHoverBackground,
        HuxTokens.chartGrid,
        HuxTokens.chartAxis,
        HuxTokens.chartAxisText,
      ];
      for (final token in tokens) {
        expect(token(ctx), c);
      }
    });

    testWidgets('derived tokens follow overridden bases', (tester) async {
      const brand = Color(0xFF665CFF);
      final ctx = await _context(
        tester,
        HuxTheme.lightTheme
            .copyWith(extensions: const [HuxThemeData(primary: brand)]),
      );
      expect(HuxTokens.focus(ctx), brand);
      expect(HuxTokens.tabIndicator(ctx), brand);
      expect(HuxTokens.surfaceSelected(ctx), brand.withValues(alpha: 0.06));
    });

    test('copyWith keeps unchanged values', () {
      const a = HuxThemeData(primary: Colors.red, success: Colors.green);
      final b = a.copyWith(primary: Colors.blue);
      expect(b.primary, Colors.blue);
      expect(b.success, Colors.green);
    });

    test('lerp blends colors', () {
      const a = HuxThemeData(primary: Color(0xFF000000));
      const b = HuxThemeData(primary: Color(0xFFFFFFFF));
      final mid = a.lerp(b, 0.5).primary!;
      expect((mid.r * 255).round(), closeTo(128, 1));
    });
  });

  testWidgets('HuxAlert warning uses warning tokens', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: HuxTheme.lightTheme.copyWith(extensions: const [
        HuxThemeData(textWarning: Color(0xFF00AA00)),
      ]),
      home: const Scaffold(
        body: HuxAlert(variant: HuxAlertVariant.warning, message: 'Careful'),
      ),
    ));
    final text = tester.widget<Text>(find.text('Careful'));
    expect(text.style?.color, const Color(0xFF00AA00));
  });

  group('HuxTypography', () {
    testWidgets('defaults form the scale', (tester) async {
      final ctx = await _context(tester, HuxTheme.lightTheme);
      expect(HuxTypography.heading(ctx).fontSize, 24);
      expect(HuxTypography.title(ctx).fontSize, 18);
      expect(HuxTypography.body(ctx).fontSize, 14);
      expect(HuxTypography.label(ctx).fontWeight, FontWeight.w500);
      expect(HuxTypography.small(ctx).fontSize, 12);
      expect(HuxTypography.code(ctx).fontFamily, 'monospace');
    });

    testWidgets('font family and step overrides apply', (tester) async {
      final ctx = await _context(
        tester,
        HuxTheme.lightTheme.copyWith(extensions: const [
          HuxThemeData(
            typography: HuxTypographyData(
              fontFamily: 'Brand',
              body: TextStyle(fontSize: 15),
            ),
          ),
        ]),
      );
      expect(HuxTypography.body(ctx).fontFamily, 'Brand');
      expect(HuxTypography.body(ctx).fontSize, 15);
      // Other steps keep their size but take the family
      expect(HuxTypography.title(ctx).fontSize, 18);
      expect(HuxTypography.title(ctx).fontFamily, 'Brand');
      // Code keeps its monospace family
      expect(HuxTypography.code(ctx).fontFamily, 'monospace');
    });

    test('lerp blends text styles', () {
      const a = HuxTypographyData(body: TextStyle(fontSize: 10));
      const b = HuxTypographyData(body: TextStyle(fontSize: 20));
      expect(HuxTypographyData.lerp(a, b, 0.5)!.body!.fontSize, 15);
    });
  });

  group('HuxMenuItem', () {
    Widget app(Widget child, [ThemeData? theme]) => MaterialApp(
        theme: theme ?? HuxTheme.lightTheme,
        home: Scaffold(body: SizedBox(width: 300, child: child)));

    testWidgets('shows label, description, shortcut and check', (tester) async {
      await tester.pumpWidget(app(const HuxMenuItem(
        label: 'Rename',
        description: 'Change the name',
        shortcut: '⌘R',
        isSelected: true,
      )));
      expect(find.text('Rename'), findsOneWidget);
      expect(find.text('Change the name'), findsOneWidget);
      expect(find.text('⌘R'), findsOneWidget);
      expect(find.byIcon(LucideIcons.check), findsOneWidget);
    });

    testWidgets('disabled rows ignore taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
          app(HuxMenuItem(label: 'Go', isDisabled: true, onTap: () => taps++)));
      await tester.tap(find.text('Go'));
      expect(taps, 0);
    });

    testWidgets('uses theme typography and tokens', (tester) async {
      const ink = Color(0xFF112233);
      await tester.pumpWidget(app(
        const HuxMenuItem(label: 'Go', isDestructive: true),
        HuxTheme.lightTheme.copyWith(extensions: const [
          HuxThemeData(
            textDestructive: ink,
            typography: HuxTypographyData(label: TextStyle(fontSize: 17)),
          ),
        ]),
      ));
      final style = tester.widget<Text>(find.text('Go')).style!;
      expect(style.color, ink);
      expect(style.fontSize, 17);
    });
  });
}
