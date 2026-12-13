import 'tool_routes.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/web_state_serializer.dart';
import '../../features/calculator/presentation/calculator_screen.dart';
import '../../features/calculator/presentation/equation_solver_screen.dart';
import '../../features/calculator/presentation/graphing_screen.dart';
import '../../features/calculator/presentation/table_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/presentation/screens/theme_settings_screen.dart';
import '../../features/settings/presentation/screens/haptics_settings_screen.dart';
import '../../features/settings/presentation/screens/data_settings_screen.dart';
import '../../features/settings/presentation/screens/ecosystem_screen.dart';
import '../../features/about/presentation/about_screen.dart';
import '../../features/support/presentation/support_screen.dart';
import '../../features/shell/presentation/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.explore_off_rounded,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Page Not Found',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No calculator or tool matches "${state.uri.path}".',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () => context.go('/'),
                        icon: const Icon(Icons.calculate_rounded),
                        label: const Text('Open Calculator'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/tools'),
                        icon: const Icon(Icons.grid_view_rounded),
                        label: const Text('Browse 200 Tools'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppNavigationShell(
            navigationShell: navigationShell,
            currentPath: state.uri.path,
          );
        },
        branches: [
          // Branch 0: Calculator (Home)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) {
                  final initialState = WebStateSerializer.decodeState(
                    state.uri.queryParameters['state'],
                  );
                  return CalculatorScreen(initialStateJson: initialState);
                },
                routes: [
                  GoRoute(
                    path: 'calculator/equation',
                    builder: (context, state) {
                      final initialState = WebStateSerializer.decodeState(
                        state.uri.queryParameters['state'],
                      );
                      return EquationSolverScreen(
                        initialStateJson: initialState,
                      );
                    },
                  ),
                  GoRoute(
                    path: 'calculator/graph',
                    builder: (context, state) {
                      final initialState = WebStateSerializer.decodeState(
                        state.uri.queryParameters['state'],
                      );
                      return GraphingScreen(initialStateJson: initialState);
                    },
                  ),
                  GoRoute(
                    path: 'calculator/table',
                    builder: (context, state) {
                      final initialState = WebStateSerializer.decodeState(
                        state.uri.queryParameters['state'],
                      );
                      return TableScreen(initialStateJson: initialState);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Branch 1: Tools (200 Specialized Calculation Tools)
          buildToolsBranch(),

          // Branch 2: Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'theme',
                    builder: (context, state) => const ThemeSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'haptics',
                    builder: (context, state) => const HapticsSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'data',
                    builder: (context, state) => const DataSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'ecosystem',
                    builder: (context, state) => const EcosystemScreen(),
                  ),
                  GoRoute(
                    path: 'about',
                    builder: (context, state) => const AboutScreen(),
                  ),
                  GoRoute(
                    path: 'support',
                    builder: (context, state) => const SupportScreen(),
                  ),
                ],
              ),
            ],
          ),

          // Branch 3: History
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

final routerProvider = appRouterProvider;
