import 'package:dot_navigation_bar/dot_navigation_bar.dart';
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../capture/capture_button.dart';

/// The two tabs and the capture button.
class ShellPage extends StatelessWidget {
  const ShellPage({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// One entry per shell branch, in branch order.
  static const tabs = [
    (icon: EneftyIcons.folder_2_outline, label: 'Albums'),
    (icon: EneftyIcons.gallery_outline, label: 'All photos'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navTheme = theme.bottomNavigationBarTheme;
    final selected = navTheme.selectedItemColor ?? theme.colorScheme.primary;

    return Scaffold(
      body: shell,
      extendBody: true,
      floatingActionButton: const CaptureButton(),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 80,
          margin: const EdgeInsets.fromLTRB(15, 0, 15, 12),
          decoration: BoxDecoration(
            color: navTheme.backgroundColor ?? theme.colorScheme.surface,
            border: Border.all(color: theme.colorScheme.onSurface),
            borderRadius: BorderRadius.circular(40),
          ),
          child: DotNavigationBar(
            currentIndex: shell.currentIndex,
            onTap: (index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            backgroundColor: Colors.transparent,
            enableFloatingNavBar: false,
            margin: const EdgeInsets.symmetric(horizontal: 15),
            itemPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            marginR: EdgeInsets.zero,
            paddingR: EdgeInsets.zero,
            selectedItemColor: selected,
            unselectedItemColor:
                navTheme.unselectedItemColor ?? theme.colorScheme.onSurfaceVariant,
            dotIndicatorColor: selected,
            items: [
              for (final tab in tabs)
                DotNavigationBarItem(
                  icon: Icon(tab.icon, semanticLabel: tab.label),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
