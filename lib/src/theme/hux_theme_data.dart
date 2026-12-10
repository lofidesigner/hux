import 'package:flutter/material.dart';
import 'hux_typography.dart';

/// Theme extension for customising Hux colors and typography across an app.
///
/// Every field is optional. Fields you leave null keep the Hux defaults, which
/// adapt to light and dark mode. Set the extension separately on your light
/// and dark [ThemeData] so each mode can have its own values.
///
/// ```dart
/// MaterialApp(
///   theme: HuxTheme.lightTheme.copyWith(
///     extensions: const [
///       HuxThemeData(
///         primary: Color(0xFF665CFF),
///         warning: Color(0xFFB45309),
///         typography: HuxTypographyData(fontFamily: 'Inter'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// Components read these through `HuxTokens` and `HuxTypography`, so custom
/// widgets that use them pick up the overrides too.
@immutable
class HuxThemeData extends ThemeExtension<HuxThemeData> {
  /// Creates a Hux theme extension.
  const HuxThemeData({
    this.primary,
    this.focus,
    this.textPrimary,
    this.textSecondary,
    this.textTertiary,
    this.textDisabled,
    this.textInvert,
    this.surfacePrimary,
    this.surfaceSecondary,
    this.surfaceElevated,
    this.surfaceHover,
    this.surfaceSelected,
    this.surfaceOverlay,
    this.borderPrimary,
    this.borderSecondary,
    this.iconPrimary,
    this.iconSecondary,
    this.overlay,
    this.shadowColor,
    this.buttonPrimaryHover,
    this.buttonSecondaryBackground,
    this.buttonSecondaryText,
    this.buttonSecondaryBorder,
    this.tabActiveBackground,
    this.tabHoverBackground,
    this.chartGrid,
    this.chartAxis,
    this.chartAxisText,
    this.destructive,
    this.textDestructive,
    this.surfaceDestructive,
    this.success,
    this.textSuccess,
    this.surfaceSuccess,
    this.warning,
    this.textWarning,
    this.surfaceWarning,
    this.info,
    this.textInfo,
    this.surfaceInfo,
    this.typography,
  });

  /// Brand color for primary buttons, focus rings and selected states.
  final Color? primary;

  /// Focus ring color. Defaults to [primary].
  final Color? focus;

  /// Main text color.
  final Color? textPrimary;

  /// Secondary text color for labels and descriptions.
  final Color? textSecondary;

  /// Tertiary text color for hints and less prominent content.
  final Color? textTertiary;

  /// Text color of disabled controls.
  final Color? textDisabled;

  /// Text color on inverted surfaces, such as primary buttons.
  final Color? textInvert;

  /// Main background color of fields and surfaces.
  final Color? surfacePrimary;

  /// Subtle background for disabled fields and secondary areas.
  final Color? surfaceSecondary;

  /// Background of cards, menus and dialogs.
  final Color? surfaceElevated;

  /// Background of hovered rows, items and ghost buttons.
  final Color? surfaceHover;

  /// Background of selected rows and active drop areas.
  final Color? surfaceSelected;

  /// Background of floating overlays.
  final Color? surfaceOverlay;

  /// Default border color.
  final Color? borderPrimary;

  /// Subtle border color for dividers and disabled fields.
  final Color? borderSecondary;

  /// Main icon color.
  final Color? iconPrimary;

  /// Secondary icon color for leading and trailing icons.
  final Color? iconSecondary;

  /// Backdrop color behind dialogs and sheets.
  final Color? overlay;

  /// Shadow color of floating surfaces.
  final Color? shadowColor;

  /// Hover color of primary buttons.
  final Color? buttonPrimaryHover;

  /// Background of secondary buttons.
  final Color? buttonSecondaryBackground;

  /// Text color of secondary buttons.
  final Color? buttonSecondaryText;

  /// Border color of secondary buttons.
  final Color? buttonSecondaryBorder;

  /// Background of the active tab.
  final Color? tabActiveBackground;

  /// Background of hovered tabs.
  final Color? tabHoverBackground;

  /// Chart grid line color.
  final Color? chartGrid;

  /// Chart axis line color.
  final Color? chartAxis;

  /// Chart axis label color.
  final Color? chartAxisText;

  /// Destructive accent color.
  final Color? destructive;

  /// Destructive text color.
  final Color? textDestructive;

  /// Destructive background color.
  final Color? surfaceDestructive;

  /// Success accent color.
  final Color? success;

  /// Success text color.
  final Color? textSuccess;

  /// Success background color.
  final Color? surfaceSuccess;

  /// Warning accent color, used for borders.
  final Color? warning;

  /// Warning text and icon color.
  final Color? textWarning;

  /// Warning background color.
  final Color? surfaceWarning;

  /// Info accent color, used for borders.
  final Color? info;

  /// Info text and icon color.
  final Color? textInfo;

  /// Info background color.
  final Color? surfaceInfo;

  /// Font family and text style overrides for the Hux type scale.
  final HuxTypographyData? typography;

  @override
  HuxThemeData copyWith({
    Color? primary,
    Color? focus,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textDisabled,
    Color? textInvert,
    Color? surfacePrimary,
    Color? surfaceSecondary,
    Color? surfaceElevated,
    Color? surfaceHover,
    Color? surfaceSelected,
    Color? surfaceOverlay,
    Color? borderPrimary,
    Color? borderSecondary,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? overlay,
    Color? shadowColor,
    Color? buttonPrimaryHover,
    Color? buttonSecondaryBackground,
    Color? buttonSecondaryText,
    Color? buttonSecondaryBorder,
    Color? tabActiveBackground,
    Color? tabHoverBackground,
    Color? chartGrid,
    Color? chartAxis,
    Color? chartAxisText,
    Color? destructive,
    Color? textDestructive,
    Color? surfaceDestructive,
    Color? success,
    Color? textSuccess,
    Color? surfaceSuccess,
    Color? warning,
    Color? textWarning,
    Color? surfaceWarning,
    Color? info,
    Color? textInfo,
    Color? surfaceInfo,
    HuxTypographyData? typography,
  }) {
    return HuxThemeData(
      primary: primary ?? this.primary,
      focus: focus ?? this.focus,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textDisabled: textDisabled ?? this.textDisabled,
      textInvert: textInvert ?? this.textInvert,
      surfacePrimary: surfacePrimary ?? this.surfacePrimary,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      surfaceSelected: surfaceSelected ?? this.surfaceSelected,
      surfaceOverlay: surfaceOverlay ?? this.surfaceOverlay,
      borderPrimary: borderPrimary ?? this.borderPrimary,
      borderSecondary: borderSecondary ?? this.borderSecondary,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      overlay: overlay ?? this.overlay,
      shadowColor: shadowColor ?? this.shadowColor,
      buttonPrimaryHover: buttonPrimaryHover ?? this.buttonPrimaryHover,
      buttonSecondaryBackground:
          buttonSecondaryBackground ?? this.buttonSecondaryBackground,
      buttonSecondaryText: buttonSecondaryText ?? this.buttonSecondaryText,
      buttonSecondaryBorder:
          buttonSecondaryBorder ?? this.buttonSecondaryBorder,
      tabActiveBackground: tabActiveBackground ?? this.tabActiveBackground,
      tabHoverBackground: tabHoverBackground ?? this.tabHoverBackground,
      chartGrid: chartGrid ?? this.chartGrid,
      chartAxis: chartAxis ?? this.chartAxis,
      chartAxisText: chartAxisText ?? this.chartAxisText,
      destructive: destructive ?? this.destructive,
      textDestructive: textDestructive ?? this.textDestructive,
      surfaceDestructive: surfaceDestructive ?? this.surfaceDestructive,
      success: success ?? this.success,
      textSuccess: textSuccess ?? this.textSuccess,
      surfaceSuccess: surfaceSuccess ?? this.surfaceSuccess,
      warning: warning ?? this.warning,
      textWarning: textWarning ?? this.textWarning,
      surfaceWarning: surfaceWarning ?? this.surfaceWarning,
      info: info ?? this.info,
      textInfo: textInfo ?? this.textInfo,
      surfaceInfo: surfaceInfo ?? this.surfaceInfo,
      typography: typography ?? this.typography,
    );
  }

  @override
  HuxThemeData lerp(ThemeExtension<HuxThemeData>? other, double t) {
    if (other is! HuxThemeData) return this;
    Color? l(Color? a, Color? b) => Color.lerp(a, b, t);
    return HuxThemeData(
      primary: l(primary, other.primary),
      focus: l(focus, other.focus),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      textDisabled: l(textDisabled, other.textDisabled),
      textInvert: l(textInvert, other.textInvert),
      surfacePrimary: l(surfacePrimary, other.surfacePrimary),
      surfaceSecondary: l(surfaceSecondary, other.surfaceSecondary),
      surfaceElevated: l(surfaceElevated, other.surfaceElevated),
      surfaceHover: l(surfaceHover, other.surfaceHover),
      surfaceSelected: l(surfaceSelected, other.surfaceSelected),
      surfaceOverlay: l(surfaceOverlay, other.surfaceOverlay),
      borderPrimary: l(borderPrimary, other.borderPrimary),
      borderSecondary: l(borderSecondary, other.borderSecondary),
      iconPrimary: l(iconPrimary, other.iconPrimary),
      iconSecondary: l(iconSecondary, other.iconSecondary),
      overlay: l(overlay, other.overlay),
      shadowColor: l(shadowColor, other.shadowColor),
      buttonPrimaryHover: l(buttonPrimaryHover, other.buttonPrimaryHover),
      buttonSecondaryBackground:
          l(buttonSecondaryBackground, other.buttonSecondaryBackground),
      buttonSecondaryText: l(buttonSecondaryText, other.buttonSecondaryText),
      buttonSecondaryBorder:
          l(buttonSecondaryBorder, other.buttonSecondaryBorder),
      tabActiveBackground: l(tabActiveBackground, other.tabActiveBackground),
      tabHoverBackground: l(tabHoverBackground, other.tabHoverBackground),
      chartGrid: l(chartGrid, other.chartGrid),
      chartAxis: l(chartAxis, other.chartAxis),
      chartAxisText: l(chartAxisText, other.chartAxisText),
      destructive: l(destructive, other.destructive),
      textDestructive: l(textDestructive, other.textDestructive),
      surfaceDestructive: l(surfaceDestructive, other.surfaceDestructive),
      success: l(success, other.success),
      textSuccess: l(textSuccess, other.textSuccess),
      surfaceSuccess: l(surfaceSuccess, other.surfaceSuccess),
      warning: l(warning, other.warning),
      textWarning: l(textWarning, other.textWarning),
      surfaceWarning: l(surfaceWarning, other.surfaceWarning),
      info: l(info, other.info),
      textInfo: l(textInfo, other.textInfo),
      surfaceInfo: l(surfaceInfo, other.surfaceInfo),
      typography: HuxTypographyData.lerp(typography, other.typography, t),
    );
  }
}
