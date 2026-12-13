import 'package:flutter/material.dart';
import 'hux_theme_data.dart';

/// Overrides for the Hux type scale, set through [HuxThemeData.typography].
///
/// [fontFamily] changes the font everywhere. Each style is merged over the
/// Hux default for that step, so you can change only what you need, such as
/// `body: TextStyle(fontSize: 15)`.
@immutable
class HuxTypographyData {
  /// Creates typography overrides.
  const HuxTypographyData({
    this.fontFamily,
    this.heading,
    this.title,
    this.subtitle,
    this.body,
    this.label,
    this.small,
    this.labelSmall,
    this.code,
  });

  /// Font family for every step. Defaults to the app theme's font.
  final String? fontFamily;

  /// Overrides [HuxTypography.heading].
  final TextStyle? heading;

  /// Overrides [HuxTypography.title].
  final TextStyle? title;

  /// Overrides [HuxTypography.subtitle].
  final TextStyle? subtitle;

  /// Overrides [HuxTypography.body].
  final TextStyle? body;

  /// Overrides [HuxTypography.label].
  final TextStyle? label;

  /// Overrides [HuxTypography.small].
  final TextStyle? small;

  /// Overrides [HuxTypography.labelSmall].
  final TextStyle? labelSmall;

  /// Overrides [HuxTypography.code].
  final TextStyle? code;

  /// Blends two sets of overrides, for theme animations.
  static HuxTypographyData? lerp(
      HuxTypographyData? a, HuxTypographyData? b, double t) {
    if (a == null && b == null) return null;
    TextStyle? l(TextStyle? x, TextStyle? y) => TextStyle.lerp(x, y, t);
    return HuxTypographyData(
      fontFamily: t < 0.5 ? a?.fontFamily : b?.fontFamily,
      heading: l(a?.heading, b?.heading),
      title: l(a?.title, b?.title),
      subtitle: l(a?.subtitle, b?.subtitle),
      body: l(a?.body, b?.body),
      label: l(a?.label, b?.label),
      small: l(a?.small, b?.small),
      labelSmall: l(a?.labelSmall, b?.labelSmall),
      code: l(a?.code, b?.code),
    );
  }
}

/// The Hux type scale. Every component takes its text styles from here, so
/// [HuxThemeData.typography] restyles the whole library.
///
/// Styles carry size, weight and font only. Components add the color from
/// `HuxTokens`:
///
/// ```dart
/// Text(
///   'Settings',
///   style: HuxTypography.title(context)
///       .copyWith(color: HuxTokens.textPrimary(context)),
/// )
/// ```
class HuxTypography {
  HuxTypography._();

  static TextStyle _resolve(
    BuildContext context,
    TextStyle base,
    TextStyle? Function(HuxTypographyData data) pick,
  ) {
    final data = Theme.of(context).extension<HuxThemeData>()?.typography;
    final family =
        data?.fontFamily ?? Theme.of(context).textTheme.bodyMedium?.fontFamily;
    final style = family == null || base.fontFamily != null
        ? base
        : base.copyWith(fontFamily: family);
    final override = data == null ? null : pick(data);
    return override == null ? style : style.merge(override);
  }

  /// 24px semibold. Page and empty-state headings.
  static TextStyle heading(BuildContext context) => _resolve(
      context,
      const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, height: 1.25),
      (d) => d.heading);

  /// 18px semibold. Dialog, sheet and card titles.
  static TextStyle title(BuildContext context) => _resolve(
      context,
      const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.3),
      (d) => d.title);

  /// 16px semibold. Section titles and large controls.
  static TextStyle subtitle(BuildContext context) => _resolve(
      context,
      const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.4),
      (d) => d.subtitle);

  /// 14px regular. Body text, field values and descriptions.
  static TextStyle body(BuildContext context) => _resolve(
      context,
      const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4),
      (d) => d.body);

  /// 14px medium. Buttons, menu items, tabs and field labels.
  static TextStyle label(BuildContext context) => _resolve(
      context,
      const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.4),
      (d) => d.label);

  /// 12px regular. Helper text, hints, captions and metadata.
  static TextStyle small(BuildContext context) => _resolve(
      context,
      const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.4),
      (d) => d.small);

  /// 12px medium. Badges, table headers and compact labels.
  static TextStyle labelSmall(BuildContext context) => _resolve(
      context,
      const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 1.4),
      (d) => d.labelSmall);

  /// 10px monospace. Keyboard shortcuts and inline code.
  static TextStyle code(BuildContext context) => _resolve(
      context,
      const TextStyle(
          fontSize: 10, fontWeight: FontWeight.w500, fontFamily: 'monospace'),
      (d) => d.code);
}
