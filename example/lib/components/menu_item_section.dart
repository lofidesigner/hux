import 'package:flutter/material.dart';
import 'package:hux/hux.dart';
import 'section_with_documentation.dart';

/// A custom settings menu built from [HuxMenuItem] rows.
class MenuItemSection extends StatefulWidget {
  const MenuItemSection({super.key, required this.onShowSnackBar});

  final void Function(String) onShowSnackBar;

  @override
  State<MenuItemSection> createState() => _MenuItemSectionState();
}

class _MenuItemSectionState extends State<MenuItemSection> {
  String _view = 'List';

  @override
  Widget build(BuildContext context) {
    return SectionWithDocumentation(
      componentName: 'menu-item',
      child: HuxCard(
        size: HuxCardSize.large,
        borderColor: HuxTokens.borderSecondary(context),
        title: 'Menu Item',
        subtitle: 'The row behind Hux menus, for building your own',
        child: Align(
          alignment: Alignment.topLeft,
          child: Container(
            margin: const EdgeInsets.only(top: HuxSpacing.lg),
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.all(HuxSpacing.xs),
            decoration: BoxDecoration(
              color: HuxTokens.surfaceElevated(context),
              border: Border.all(color: HuxTokens.borderPrimary(context)),
              borderRadius: BorderRadius.circular(HuxRadius.md),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final view in const ['List', 'Board', 'Calendar'])
                  HuxMenuItem(
                    label: view,
                    icon: switch (view) {
                      'List' => LucideIcons.list,
                      'Board' => LucideIcons.columns3,
                      _ => LucideIcons.calendar,
                    },
                    isSelected: view == _view,
                    trailing: view == _view
                        ? Icon(
                            LucideIcons.check,
                            size: 16,
                            color: HuxTokens.primary(context),
                          )
                        : null,
                    onTap: () => setState(() => _view = view),
                  ),
                const HuxContextMenuDivider(),
                HuxMenuItem(
                  label: 'Export',
                  icon: LucideIcons.download,
                  description: 'Download as CSV',
                  shortcut: '⌘E',
                  onTap: () => widget.onShowSnackBar('Exported'),
                ),
                const HuxMenuItem(
                  label: 'Share',
                  icon: LucideIcons.share2,
                  description: 'Available on paid plans',
                  isDisabled: true,
                ),
                const HuxContextMenuDivider(),
                HuxMenuItem(
                  label: 'Delete view',
                  icon: LucideIcons.trash2,
                  isDestructive: true,
                  onTap: () => widget.onShowSnackBar('View deleted'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
