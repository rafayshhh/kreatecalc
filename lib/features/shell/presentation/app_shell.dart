import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/platform_layout_provider.dart';
import '../../../core/theme/k_theme_extension.dart';
import '../../../core/widgets/quick_launcher_dialog.dart';
import 'web_desktop_shell.dart';

class AppNavigationShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  final String currentPath;

  const AppNavigationShell({
    super.key,
    required this.navigationShell,
    this.currentPath = '/',
  });

  void _onBranchTapped(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.kPalette;
    final primaryColor = palette.primary;
    final bgElevated = palette.backgroundElevated;
    final indicatorColor = palette.glassSurface;
    final borderColor = palette.glassBorder;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWebPlatform = ref.watch(isWebPlatformProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: bgElevated,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyK, control: true): () {
            QuickLauncherDialog.show(context);
          },
          const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () {
            QuickLauncherDialog.show(context);
          },
        },
        child: Focus(
          autofocus: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (isWebPlatform || constraints.maxWidth >= 900) {
                return WebDesktopShell(
                  navigationShell: navigationShell,
                  currentPath: currentPath,
                  isCompactViewport: constraints.maxWidth < 900,
                );
              } else if (constraints.maxWidth >= 600) {
                // Tablet: 3-destination Navigation Rail
                return Scaffold(
                  body: Row(
                    children: [
                      NavigationRail(
                        selectedIndex: navigationShell.currentIndex,
                        onDestinationSelected: _onBranchTapped,
                        backgroundColor: bgElevated,
                        indicatorColor: indicatorColor,
                        labelType: NavigationRailLabelType.all,
                        leading: Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: IconButton(
                            tooltip: 'Quick Launcher (Ctrl+K)',
                            icon: const Icon(Icons.search_rounded),
                            onPressed: () => QuickLauncherDialog.show(context),
                          ),
                        ),
                        destinations: [
                          NavigationRailDestination(
                            icon: const Icon(Icons.calculate_outlined),
                            selectedIcon: Icon(
                              Icons.calculate,
                              color: primaryColor,
                            ),
                            label: const Text('Calculator'),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.grid_view_outlined),
                            selectedIcon: Icon(
                              Icons.grid_view,
                              color: primaryColor,
                            ),
                            label: const Text('Tools'),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.settings_outlined),
                            selectedIcon: Icon(
                              Icons.settings,
                              color: primaryColor,
                            ),
                            label: const Text('Settings'),
                          ),
                          const NavigationRailDestination(
                            icon: Icon(Icons.history_rounded),
                            label: Text('History'),
                          ),
                        ],
                      ),
                      VerticalDivider(
                        thickness: 1,
                        width: 1,
                        color: borderColor,
                      ),
                      Expanded(child: navigationShell),
                    ],
                  ),
                );
              } else {
                // Mobile: 3-destination Bottom Navigation Bar
                return Scaffold(
                  body: navigationShell,
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _onBranchTapped,
                    backgroundColor: bgElevated,
                    indicatorColor: indicatorColor,
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.calculate_outlined),
                        selectedIcon: Icon(
                          Icons.calculate,
                          color: primaryColor,
                        ),
                        label: 'Calculate',
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.grid_view_outlined),
                        selectedIcon: Icon(
                          Icons.grid_view,
                          color: primaryColor,
                        ),
                        label: 'Tools',
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.settings_outlined),
                        selectedIcon: Icon(Icons.settings, color: primaryColor),
                        label: 'Settings',
                      ),
                      const NavigationDestination(
                        icon: Icon(Icons.history_rounded),
                        label: 'History',
                      ),
                    ],
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
