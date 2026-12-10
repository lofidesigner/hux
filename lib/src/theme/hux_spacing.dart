/// Corner radius scale used by Hux components.
///
/// ```dart
/// BorderRadius.circular(HuxRadius.md)
/// ```
abstract final class HuxRadius {
  /// 2px: handles and hairline indicators.
  static const double xs = 2;

  /// 4px: menu items, small chips and inner elements.
  static const double sm = 4;

  /// 8px: inputs, buttons, dropdown panels. The default control radius.
  static const double md = 8;

  /// 10px: badges, toggles, sidebar items and focus rings.
  static const double lg = 10;

  /// 12px: cards and dialogs.
  static const double xl = 12;

  /// 16px: sheets, snackbars and command palettes.
  static const double xxl = 16;

  /// Fully rounded (pills and circles).
  static const double full = 999;
}

/// Spacing scale used by Hux components, on a 4px grid with a 6px step for
/// tight label gaps.
///
/// ```dart
/// const SizedBox(height: HuxSpacing.sm)
/// EdgeInsets.all(HuxSpacing.lg)
/// ```
abstract final class HuxSpacing {
  /// 2px
  static const double xxs = 2;

  /// 4px
  static const double xs = 4;

  /// 6px: label-to-field and field-to-message gaps.
  static const double xsm = 6;

  /// 8px
  static const double sm = 8;

  /// 12px
  static const double md = 12;

  /// 16px
  static const double lg = 16;

  /// 20px
  static const double xl = 20;

  /// 24px
  static const double xxl = 24;

  /// 32px
  static const double xxxl = 32;
}
