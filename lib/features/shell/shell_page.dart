import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../capture/capture_button.dart';

/// One tab of the shell, in shell branch order.
class ShellTab {
  const ShellTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// The tabs and the camera, in one floating bar.
class ShellPage extends StatelessWidget {
  const ShellPage({super.key, required this.shell});

  final StatefulNavigationShell shell;

  /// One entry per shell branch, in branch order. The camera sits in the
  /// middle, so the first half go before it and the rest after.
  static const tabs = [
    ShellTab('Albums', EneftyIcons.folder_2_outline, EneftyIcons.folder_2_bold),
    ShellTab('All photos', EneftyIcons.gallery_outline, EneftyIcons.gallery_bold),
  ];

  /// Room the bar takes over the content, for screens to pad their ends.
  static const overlap = 96.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      extendBody: true,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 8),
        child: _Bar(shell: shell),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tabs = ShellPage.tabs;
    final split = (tabs.length / 2).ceil();

    Widget tab(int index) => Expanded(
          child: _TabItem(
            tab: tabs[index],
            selected: shell.currentIndex == index,
            onTap: () => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        height: 76,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: scheme.outlineVariant),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  for (var i = 0; i < split; i++) tab(i),
                  const SizedBox(width: 84),
                  for (var i = split; i < tabs.length; i++) tab(i),
                ],
              ),
            ),
            const Positioned(
              top: 0,
              child: CaptureButton(look: CaptureLook.shutter),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.tab, required this.selected, required this.onTap});

  final ShellTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                selected ? tab.selectedIcon : tab.icon,
                key: ValueKey(selected),
                color: color,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
