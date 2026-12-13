import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/k_color_theme.dart';
import '../../../core/theme/k_theme_extension.dart';
import '../../../core/utils/web_state_serializer.dart';
import '../../../core/widgets/quick_launcher_dialog.dart';
import '../../calculator/domain/math_engine.dart';
import '../../calculator/providers/calculator_provider.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../../history/domain/history_entry.dart';
import '../../history/providers/history_provider.dart';
import '../../settings/providers/theme_provider.dart';
import '../../tools/data/tools_registry.dart';
import '../../tools/domain/tool_definition.dart';

class WebDesktopShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;
  final String currentPath;
  final bool isCompactViewport;

  const WebDesktopShell({
    super.key,
    required this.navigationShell,
    this.currentPath = '/',
    this.isCompactViewport = false,
  });

  @override
  ConsumerState<WebDesktopShell> createState() => _WebDesktopShellState();
}

class _WebDesktopShellState extends ConsumerState<WebDesktopShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _sidebarCollapsed = false;
  bool _showHistoryPanel = false;

  void _navigateBranch(int branchIndex, {bool initialLocation = false}) {
    widget.navigationShell.goBranch(
      branchIndex,
      initialLocation:
          initialLocation || branchIndex == widget.navigationShell.currentIndex,
    );
  }

  void _navigatePath(String path) {
    final router = GoRouter.maybeOf(context);
    router?.go(path);
    if (widget.isCompactViewport) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  String _breadcrumbForPath(String uriPath) {
    if (uriPath == '/' || uriPath.isEmpty) {
      return 'KreateCalc+ / Scientific Studio';
    }
    if (uriPath == '/calculator/graph') return 'KreateCalc+ / 2D Grapher';
    if (uriPath == '/calculator/equation')
      return 'KreateCalc+ / Equation Solver';
    if (uriPath == '/calculator/table') return 'KreateCalc+ / Function Table';
    if (uriPath == '/tools') return 'Tools / Toolbox Hub';
    if (uriPath == '/tools/directory' || uriPath == '/tools/all') {
      return 'Tools / All ${ToolsRegistry.allTools.length} Tools';
    }
    if (uriPath.startsWith('/tools/category/')) {
      final slug = uriPath.replaceFirst('/tools/category/', '');
      final cat = ToolCategory.values.where((c) => c.name == slug).firstOrNull;
      return 'Tools / ${cat?.displayName ?? slug}';
    }
    const groupNames = <String, String>{
      '/tools/math': 'Mathematics',
      '/tools/physics': 'Physics',
      '/tools/chemistry': 'Chemistry',
      '/tools/engineering': 'Engineering',
      '/tools/finance': 'Finance',
      '/tools/financial': 'Finance',
      '/tools/developer': 'Developer & CS',
      '/tools/date_time': 'Date & Time',
      '/tools/everyday': 'Everyday',
      '/tools/conversion': 'Conversion',
    };
    if (groupNames.containsKey(uriPath)) {
      return 'Tools / ${groupNames[uriPath]}';
    }
    if (uriPath == '/tools/conversion/unit_converter' ||
        uriPath == '/tools/unit_converter') {
      return 'Tools / Unit Matrix';
    }
    if (uriPath.startsWith('/tools/')) {
      final match = ToolsRegistry.allTools
          .where((t) => t.route == uriPath)
          .firstOrNull;
      if (match != null) {
        return '${match.category.displayName} / ${match.title}';
      }
      return 'Tools / Calculator Workspace';
    }
    if (uriPath.startsWith('/history')) return 'System / History Archive';
    if (uriPath == '/settings/about') return 'System / About';
    if (uriPath == '/settings/support') return 'System / Support';
    if (uriPath.startsWith('/settings')) return 'System / Preferences';
    return 'KreateCalc+';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final currentUri = widget.currentPath.isNotEmpty
        ? widget.currentPath
        : (GoRouter.maybeOf(context)
                  ?.routerDelegate
                  .currentConfiguration
                  .uri
                  .path ??
              '/');
    final calcState = ref.watch(calculatorProvider);
    final activeColorTheme = ref.watch(colorThemeProvider);
    final history = ref.watch(historyProvider);
    final favorites = ref.watch(favoritesProvider);

    final sidebarWidth = widget.isCompactViewport
        ? 268.0
        : (_sidebarCollapsed ? 76.0 : 252.0);
    final collapsed = !widget.isCompactViewport && _sidebarCollapsed;

    final sidebarContent = Container(
      width: sidebarWidth,
      color: palette.backgroundElevated,
      child: Column(
        children: [
          // Brand Header + Collapse Control
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: collapsed ? 12 : 18,
              vertical: 16,
            ),
            child: Row(
              mainAxisAlignment: collapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.spaceBetween,
              children: [
                if (!collapsed)
                  Expanded(
                    child: InkWell(
                      onTap: () => _navigatePath('/'),
                      borderRadius: BorderRadius.circular(10),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/brand/logo.png',
                              width: 40,
                              height: 40,
                              semanticLabel: 'KreateCalc+',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'KreateCalc+',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                    color: palette.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'More than a calculator.',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                    color: palette.primary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (!widget.isCompactViewport)
                  IconButton(
                    tooltip: collapsed ? 'Expand sidebar' : 'Collapse sidebar',
                    icon: Icon(
                      collapsed
                          ? Icons.keyboard_double_arrow_right_rounded
                          : Icons.keyboard_double_arrow_left_rounded,
                      color: palette.textSecondary,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() => _sidebarCollapsed = !_sidebarCollapsed);
                    },
                  ),
              ],
            ),
          ),

          Divider(height: 1, color: palette.glassBorder),

          // Scrollable Workspace & Categories
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              children: [
                _SectionLabel(label: 'WORKSPACE', collapsed: collapsed),
                _SidebarNavTile(
                  icon: Icons.calculate_outlined,
                  selectedIcon: Icons.calculate_rounded,
                  label: 'Scientific Studio',
                  collapsed: collapsed,
                  isSelected:
                      currentUri == '/' ||
                      currentUri.startsWith('/calculator/'),
                  onTap: () {
                    _navigateBranch(0, initialLocation: true);
                    if (widget.isCompactViewport) {
                      _scaffoldKey.currentState?.closeDrawer();
                    }
                  },
                ),
                const SizedBox(height: 4),
                _SidebarNavTile(
                  icon: Icons.dashboard_outlined,
                  selectedIcon: Icons.dashboard_rounded,
                  label: 'Toolbox Hub',
                  collapsed: collapsed,
                  isSelected: currentUri == '/tools',
                  onTap: () => _navigatePath('/tools'),
                ),
                const SizedBox(height: 4),
                _SidebarNavTile(
                  icon: Icons.grid_view_outlined,
                  selectedIcon: Icons.grid_view_rounded,
                  label: 'All Tools Directory',
                  badge: '${ToolsRegistry.allTools.length}',
                  collapsed: collapsed,
                  isSelected:
                      currentUri == '/tools/directory' ||
                      currentUri == '/tools/all',
                  onTap: () => _navigatePath('/tools/directory'),
                ),
                const SizedBox(height: 4),
                _SidebarNavTile(
                  icon: Icons.swap_horiz_rounded,
                  selectedIcon: Icons.swap_horiz_rounded,
                  label: 'Unit Converter',
                  collapsed: collapsed,
                  isSelected: currentUri.startsWith(
                    '/tools/conversion/unit_converter',
                  ),
                  onTap: () =>
                      _navigatePath('/tools/conversion/unit_converter'),
                ),
                const SizedBox(height: 4),
                _SidebarNavTile(
                  icon: Icons.history_rounded,
                  selectedIcon: Icons.history_rounded,
                  label: 'History Archive',
                  badge: history.isNotEmpty ? '${history.length}' : null,
                  collapsed: collapsed,
                  isSelected: currentUri == '/history',
                  onTap: () {
                    _navigateBranch(3, initialLocation: true);
                    if (widget.isCompactViewport) {
                      _scaffoldKey.currentState?.closeDrawer();
                    }
                  },
                ),

                if (!collapsed && favorites.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const _SectionLabel(
                    label: 'PINNED FAVORITES',
                    collapsed: false,
                  ),
                  ...favorites.take(5).map((toolId) {
                    final tool = ToolsRegistry.getToolById(toolId);
                    if (tool == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: _SidebarNavTile(
                        icon: tool.icon,
                        selectedIcon: tool.icon,
                        label: tool.title,
                        collapsed: false,
                        isSelected: currentUri == tool.route,
                        onTap: () => _navigatePath(tool.route),
                      ),
                    );
                  }),
                ],

                const SizedBox(height: 16),
                _SectionLabel(label: 'CATEGORIES', collapsed: collapsed),
                ...ToolCategory.values
                    .where(
                      (c) => ToolsRegistry.getToolsByCategory(c).isNotEmpty,
                    )
                    .map((cat) {
                      final count = ToolsRegistry.getToolsByCategory(cat)
                          .length;
                      final path = '/tools/category/${cat.name}';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: _SidebarNavTile(
                          icon: cat.icon,
                          selectedIcon: cat.icon,
                          label: cat.displayName,
                          badge: '$count',
                          collapsed: collapsed,
                          isSelected: currentUri == path,
                          onTap: () => _navigatePath(path),
                        ),
                      );
                    }),
              ],
            ),
          ),

          Divider(height: 1, color: palette.glassBorder),

          // Footer Navigation
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                _SidebarNavTile(
                  icon: Icons.settings_outlined,
                  selectedIcon: Icons.settings_rounded,
                  label: 'Settings',
                  collapsed: collapsed,
                  isSelected: currentUri == '/settings',
                  onTap: () {
                    _navigateBranch(2, initialLocation: true);
                    if (widget.isCompactViewport) {
                      _scaffoldKey.currentState?.closeDrawer();
                    }
                  },
                ),
                if (!collapsed) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => _navigatePath('/settings/about'),
                          child: Text(
                            'About',
                            style: TextStyle(
                              fontSize: 12,
                              color: currentUri == '/settings/about'
                                  ? palette.primary
                                  : palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextButton(
                          onPressed: () => _navigatePath('/settings/support'),
                          child: Text(
                            'Support',
                            style: TextStyle(
                              fontSize: 12,
                              color: currentUri == '/settings/support'
                                  ? palette.primary
                                  : palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    final showDockedHistory =
        _showHistoryPanel && MediaQuery.of(context).size.width >= 1120;

    return Scaffold(
      key: _scaffoldKey,
      drawer: widget.isCompactViewport ? Drawer(child: sidebarContent) : null,
      body: Row(
        children: [
          if (!widget.isCompactViewport) ...[
            sidebarContent,
            VerticalDivider(width: 1, thickness: 1, color: palette.glassBorder),
          ],
          Expanded(
            child: Column(
              children: [
                // Web Top Command Bar
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    border: Border(
                      bottom: BorderSide(color: palette.glassBorder),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (widget.isCompactViewport) ...[
                        IconButton(
                          tooltip: 'Open Navigation Menu',
                          icon: const Icon(Icons.menu_rounded),
                          onPressed: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                        ),
                        const SizedBox(width: 4),
                      ],
                      // Breadcrumb
                      Expanded(
                        flex: 3,
                        child: Text(
                          widget.isCompactViewport
                              ? 'KreateCalc+'
                              : _breadcrumbForPath(currentUri),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: palette.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ),

                      // Compact search preserves a full touch target on phones.
                      if (widget.isCompactViewport)
                        IconButton(
                          tooltip: 'Search tools and formulas',
                          icon: const Icon(Icons.search_rounded),
                          onPressed: () => QuickLauncherDialog.show(context),
                        )
                      else
                        Expanded(
                          flex: 4,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: InkWell(
                                onTap: () => QuickLauncherDialog.show(context),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  height: 48,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.inputBg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: palette.glassBorder,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.search_rounded,
                                        size: 18,
                                        color: palette.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Search tools & formulas...',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: palette.textSecondary,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.surfaceElevated,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          'Ctrl+K',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: palette.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(width: 8),

                      // Quick Angle Mode Chip
                      if (!widget.isCompactViewport)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            label: Text(
                              calcState.angleMode == AngleMode.degrees
                                  ? 'DEG'
                                  : calcState.angleMode == AngleMode.radians
                                  ? 'RAD'
                                  : 'GRAD',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: palette.primary,
                              ),
                            ),
                            onPressed: () => ref
                                .read(calculatorProvider.notifier)
                                .toggleAngleMode(),
                          ),
                        ),

                      // Quick Accent Theme Selector Dots
                      if (!widget.isCompactViewport)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children:
                              [
                                (
                                  KColorTheme.kreateBlue,
                                  const Color(0xFF00E5FF),
                                  'Electric Cyan',
                                ),
                                (
                                  KColorTheme.emeraldGreen,
                                  const Color(0xFF00E676),
                                  'Emerald Mint',
                                ),
                                (
                                  KColorTheme.royalPurple,
                                  const Color(0xFFB388FF),
                                  'Royal Violet',
                                ),
                              ].map((item) {
                                final selected = activeColorTheme == item.$1;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: Tooltip(
                                    message: item.$3,
                                    child: InkWell(
                                      onTap: () => ref
                                          .read(colorThemeProvider.notifier)
                                          .setColorTheme(item.$1),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: item.$2,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: selected
                                                ? palette.textPrimary
                                                : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                        ),

                      // Brightness Toggle
                      IconButton(
                        tooltip: 'Toggle Light / Dark Mode',
                        icon: Icon(
                          Theme.of(context).brightness == Brightness.dark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          color: palette.textSecondary,
                        ),
                        onPressed: () {
                          final currentMode =
                              Theme.of(context).brightness == Brightness.dark
                              ? ThemeMode.light
                              : ThemeMode.dark;
                          ref
                              .read(themeProvider.notifier)
                              .setThemeMode(currentMode);
                        },
                      ),

                      // Docked History Panel Toggle
                      IconButton(
                        tooltip: 'Toggle History Panel',
                        icon: Icon(
                          Icons.history_rounded,
                          color: _showHistoryPanel
                              ? palette.primary
                              : palette.textSecondary,
                        ),
                        onPressed: () {
                          if (MediaQuery.of(context).size.width >= 1120) {
                            setState(
                              () => _showHistoryPanel = !_showHistoryPanel,
                            );
                          } else {
                            _navigateBranch(3, initialLocation: true);
                          }
                        },
                      ),
                    ],
                  ),
                ),

                // Main Content + Optional Docked Right History Inspector
                Expanded(
                  child: Row(
                    children: [
                      Expanded(child: ClipRect(child: widget.navigationShell)),
                      if (showDockedHistory) ...[
                        VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: palette.glassBorder,
                        ),
                        _DockedHistoryPanel(
                          history: history,
                          onClose: () =>
                              setState(() => _showHistoryPanel = false),
                          onOpenFull: () =>
                              _navigateBranch(3, initialLocation: true),
                          onRestore: (entry) {
                            if (entry.toolRoute != null &&
                                entry.toolRoute!.isNotEmpty) {
                              if (entry.toolStateJson != null &&
                                  entry.toolStateJson!.isNotEmpty) {
                                final encoded = WebStateSerializer.encodeState(
                                  entry.toolStateJson!,
                                );
                                _navigatePath(
                                  Uri(
                                    path: entry.toolRoute!,
                                    queryParameters: {'state': encoded},
                                  ).toString(),
                                );
                              } else {
                                _navigatePath(entry.toolRoute!);
                              }
                            } else {
                              final calc = ref.read(
                                calculatorProvider.notifier,
                              );
                              calc.setExpression(entry.expression);
                              calc.calculate();
                              _navigateBranch(0, initialLocation: true);
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DockedHistoryPanel extends StatelessWidget {
  final List<HistoryEntryV2> history;
  final VoidCallback onClose;
  final VoidCallback onOpenFull;
  final ValueChanged<HistoryEntryV2> onRestore;

  const _DockedHistoryPanel({
    required this.history,
    required this.onClose,
    required this.onOpenFull,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    return Container(
      width: 310,
      color: palette.backgroundElevated,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Icon(Icons.history_rounded, size: 18, color: palette.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'HISTORY PANEL',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
                TextButton(onPressed: onOpenFull, child: const Text('All')),
                IconButton(
                  tooltip: 'Close panel',
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: onClose,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: palette.glassBorder),
          Expanded(
            child: history.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No calculations recorded yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: palette.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: history.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final entry = history[index];
                      return InkWell(
                        onTap: () => onRestore(entry),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: palette.surfaceElevated.withValues(
                              alpha: 0.7,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: palette.glassBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.expression,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '= ${entry.result}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: palette.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool collapsed;

  const _SectionLabel({required this.label, required this.collapsed});

  @override
  Widget build(BuildContext context) {
    if (collapsed) return const SizedBox(height: 8);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 8, 6),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: context.kPalette.textMuted,
        ),
      ),
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? badge;
  final bool collapsed;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarNavTile({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge,
    required this.collapsed,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    return Tooltip(
      message: collapsed ? label : '',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: collapsed ? 0 : 12,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? palette.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isSelected
                ? Border.all(color: palette.primary.withValues(alpha: 0.35))
                : null,
          ),
          child: Row(
            mainAxisAlignment: collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                size: 19,
                color: isSelected ? palette.primary : palette.textSecondary,
              ),
              if (!collapsed) ...[
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? palette.primary
                          : palette.textSecondary,
                    ),
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge!,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? palette.primary : palette.textMuted,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
