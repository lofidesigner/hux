import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../theme/hux_spacing.dart';
import '../../theme/hux_tokens.dart';
import '../../theme/hux_typography.dart';
import '../command/hux_kbd.dart';

/// The shared row used inside Hux menus and option lists, such as the
/// menubar, combobox and multi-select. Use it for custom menus so they match.
///
/// ```dart
/// HuxMenuItem(
///   label: 'Rename',
///   icon: LucideIcons.pencil,
///   shortcut: '⌘R',
///   onTap: rename,
/// )
/// ```
class HuxMenuItem extends StatelessWidget {
  /// Creates a menu row.
  const HuxMenuItem({
    super.key,
    required this.label,
    this.onTap,
    this.description,
    this.icon,
    this.shortcut,
    this.trailing,
    this.isSelected = false,
    this.isHighlighted = false,
    this.isDisabled = false,
    this.isDestructive = false,
    this.onHover,
    this.focusNode,
    this.autofocus = false,
    this.canRequestFocus = true,
  });

  /// Row text.
  final String label;

  /// Called when the row is chosen.
  final VoidCallback? onTap;

  /// Smaller text under the label.
  final String? description;

  /// Leading icon.
  final IconData? icon;

  /// Shortcut hint shown at the end, such as "⌘S".
  final String? shortcut;

  /// Widget shown at the end, before the selected check.
  final Widget? trailing;

  /// Whether the row is the chosen value. Shows a check.
  final bool isSelected;

  /// Whether the row is the active one while navigating with the keyboard
  /// from elsewhere, such as a combobox's text field.
  final bool isHighlighted;

  /// Whether the row can't be chosen.
  final bool isDisabled;

  /// Whether the action is destructive.
  final bool isDestructive;

  /// Called when the pointer moves onto the row.
  final VoidCallback? onHover;

  /// Focus node for keyboard navigation between rows.
  final FocusNode? focusNode;

  /// Whether the row takes focus when first built.
  final bool autofocus;

  /// Whether the row can take keyboard focus. Turn off when focus stays in
  /// another widget, such as a combobox's text field.
  final bool canRequestFocus;

  @override
  Widget build(BuildContext context) {
    final textColor = isDisabled
        ? HuxTokens.textDisabled(context)
        : isDestructive
            ? HuxTokens.textDestructive(context)
            : HuxTokens.textPrimary(context);
    final iconColor = isDisabled || isDestructive
        ? textColor
        : HuxTokens.iconSecondary(context);
    final radius = BorderRadius.circular(HuxRadius.md);

    return Semantics(
      button: true,
      enabled: !isDisabled,
      selected: isSelected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: isDisabled ? null : onTap,
          onHover: (hovering) {
            if (hovering && !isDisabled) onHover?.call();
          },
          focusNode: focusNode,
          autofocus: autofocus,
          canRequestFocus: canRequestFocus && !isDisabled,
          borderRadius: radius,
          hoverColor: HuxTokens.surfaceHover(context),
          focusColor: HuxTokens.surfaceHover(context),
          splashFactory: NoSplash.splashFactory,
          child: Ink(
            decoration: BoxDecoration(
              color: isHighlighted ? HuxTokens.surfaceHover(context) : null,
              borderRadius: radius,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: HuxSpacing.md,
              vertical: HuxSpacing.sm,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: iconColor),
                  const SizedBox(width: HuxSpacing.sm),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HuxTypography.label(context)
                            .copyWith(color: textColor),
                      ),
                      if (description != null)
                        Text(
                          description!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HuxTypography.small(context).copyWith(
                              color: HuxTokens.textSecondary(context)),
                        ),
                    ],
                  ),
                ),
                if (shortcut != null) ...[
                  const SizedBox(width: HuxSpacing.lg),
                  HuxKBD(shortcut: shortcut!),
                ],
                if (trailing != null) ...[
                  const SizedBox(width: HuxSpacing.sm),
                  trailing!,
                ],
                if (isSelected) ...[
                  const SizedBox(width: HuxSpacing.sm),
                  Icon(LucideIcons.check,
                      size: 16, color: HuxTokens.primary(context)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
