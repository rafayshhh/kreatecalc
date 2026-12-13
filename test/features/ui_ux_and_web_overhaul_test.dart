import 'dart:convert';
import 'dart:io';

import 'package:kreatecalc/app/router/app_router.dart';
import 'package:kreatecalc/core/providers/platform_layout_provider.dart';
import 'package:kreatecalc/core/widgets/result_display_card.dart';
import 'package:kreatecalc/features/calculator/domain/math_engine.dart';
import 'package:kreatecalc/features/calculator/presentation/graphing_screen.dart';
import 'package:kreatecalc/features/calculator/presentation/table_screen.dart';
import 'package:kreatecalc/features/calculator/providers/calculator_provider.dart';
import 'package:kreatecalc/features/history/data/history_repository.dart';
import 'package:kreatecalc/features/history/domain/history_entry.dart';
import 'package:kreatecalc/features/history/providers/history_provider.dart';
import 'package:kreatecalc/features/settings/presentation/settings_screen.dart';
import 'package:kreatecalc/features/tools/data/tools_registry.dart';
import 'package:kreatecalc/features/tools/presentation/all_tools_screen.dart';
import 'package:kreatecalc/features/tools/unit_converter/presentation/unit_converter_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

class _InMemoryHistoryRepo implements HistoryRepository {
  final List<HistoryEntryV2> _items = [];

  @override
  Future<void> addEntry(HistoryEntryV2 entry) async {
    _items.insert(0, entry);
  }

  @override
  Future<void> clearAll() async {
    _items.clear();
  }

  @override
  Future<void> deleteEntry(String id) async {
    _items.removeWhere((e) => e.id == id);
  }

  @override
  List<HistoryEntryV2> getEntries() => List.unmodifiable(_items);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('overhaul_test_');
    Hive.init(tempDir.path);
    await Hive.openBox('kreate_settings_box');
    await Hive.openBox('kreate_favorites_box');
    await Hive.openBox('kreate_history_box_v2');
    await Hive.openBox<double>('kreate_calculator_memory');
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('Calculator State, Graph, Table & Registry Bug Fixes', () {
    test('CalculatorNotifier.delete pushes undo state and errors populate errorType', () {
      final repo = _InMemoryHistoryRepo();
      final container = ProviderContainer(
        overrides: [historyRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(calculatorProvider.notifier);
      notifier.append('1');
      notifier.append('2');
      notifier.append('3');
      expect(container.read(calculatorProvider).expression, '123');

      notifier.delete();
      expect(container.read(calculatorProvider).expression, '12');
      expect(container.read(calculatorProvider).canUndo, isTrue);

      notifier.undo();
      expect(container.read(calculatorProvider).expression, '123');

      notifier.redo();
      expect(container.read(calculatorProvider).expression, '12');

      notifier.setExpression('10÷0');
      notifier.calculate();
      var state = container.read(calculatorProvider);
      expect(state.hasError, isTrue);
      expect(state.errorType, 'Division by Zero');

      notifier.append('5');
      state = container.read(calculatorProvider);
      expect(state.hasError, isFalse);
      expect(state.errorType, isNull);

      notifier.setExpression('2+*3');
      notifier.calculate();
      expect(container.read(calculatorProvider).errorType, 'Syntax Error');

      notifier.setExpression('2+3×4');
      expect(notifier.computeLivePreview(), '14');
    });

    test('CalculatorEngine evaluates exp(x) and implicit 2x cleanly for graph/table', () {
      final expAtZero = CalculatorEngine.evaluateNumeric(
        'exp(x)',
        variables: const {'x': 0, 'X': 0},
        angleMode: AngleMode.radians,
      );
      expect(expAtZero, closeTo(1.0, 1e-9));

      final linearAtThree = CalculatorEngine.evaluateNumeric(
        '2x + 1',
        variables: const {'x': 3, 'X': 3},
        angleMode: AngleMode.radians,
      );
      expect(linearAtThree, closeTo(7.0, 1e-9));
    });

    test('ToolsRegistry contains complete restored titles without apostrophe truncation', () {
      final titles = {for (final t in ToolsRegistry.allTools) t.id: t.title};
      expect(titles['euler_totient'], "Euler's Totient Function φ(n)");
      expect(titles['t_distribution'], "Student's t-Distribution Calculator");
      expect(titles['ohms_law'], "Ohm's Law Calculator");
      expect(titles['spring_force'], "Spring Force (Hooke's Law)");
      expect(titles['young_modulus'], "Young's Modulus");
    });

    testWidgets(
      'TableExplorerView evaluates exp(x) properly without string corruption',
      (tester) async {
        final repo = _InMemoryHistoryRepo();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [historyRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp(
              home: Scaffold(
                body: TableExplorerView(
                  initialStateJson: jsonEncode({
                    'func': 'exp(x)',
                    'start': 0,
                    'end': 1,
                    'step': 1,
                  }),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Error'), findsNothing);
        expect(find.text('1'), findsWidgets);
        expect(find.textContaining('2.71828'), findsOneWidget);
      },
    );

    testWidgets(
      'GraphExplorerView parses initialStateJson and paints without error',
      (tester) async {
        final repo = _InMemoryHistoryRepo();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [historyRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp(
              home: Scaffold(
                body: GraphExplorerView(
                  initialStateJson: jsonEncode({'expression': 'exp(x/4) + 1'}),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('exp(x/4) + 1'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ResultDisplayCard provides working Share button even when onShare omitted',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ResultDisplayCard(
                  label: 'Result',
                  value: '42',
                  formula: '6 × 7',
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Share'), findsOneWidget);
        expect(find.byIcon(Icons.share_rounded), findsWidgets);
      },
    );
  });

  group('Distinct Mobile vs Web UI/UX & Safe Routing', () {
    testWidgets(
      'Router handles unknown routes cleanly and safePop avoids GoError on deep link',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final repo = _InMemoryHistoryRepo();
        final container = ProviderContainer(
          overrides: [
            historyRepositoryProvider.overrideWithValue(repo),
            isWebPlatformProvider.overrideWithValue(true),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(appRouterProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        router.go('/unknown-route-404');
        await tester.pumpAndSettle();
        expect(find.text('Page Not Found'), findsOneWidget);
        expect(find.text('Open Calculator'), findsOneWidget);

        router.go('/tools/math/quadratic_solver');
        await tester.pumpAndSettle();
        expect(find.text('Quadratic Equation Solver'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
        await tester.pumpAndSettle();
        expect(find.text('Tools / Mathematics'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
        await tester.pumpAndSettle();
        expect(find.text('Tools / Toolbox Hub'), findsOneWidget);
        expect(find.text('200 Specialized Calculators'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Mobile vs Web layout renders distinct shells and Web live tape instead of placeholder',
      (tester) async {
        final repo = _InMemoryHistoryRepo();
        await repo.addEntry(
          HistoryEntryV2(
            id: '1',
            expression: '8 * 9',
            result: '72',
            timestamp: DateTime(2026, 1, 1, 12, 0),
          ),
        );

        // 1. Mobile layout on phone size
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;

        final mobileContainer = ProviderContainer(
          overrides: [
            historyRepositoryProvider.overrideWithValue(repo),
            isWebPlatformProvider.overrideWithValue(false),
          ],
        );
        addTearDown(mobileContainer.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: mobileContainer,
            child: MaterialApp.router(
              routerConfig: mobileContainer.read(appRouterProvider),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.text('WORKBENCH STUDIO'), findsNothing);
        expect(find.text('Graph'), findsOneWidget);
        expect(find.text('Solve'), findsOneWidget);
        expect(find.text('Table'), findsOneWidget);

        // 2. Web layout even on narrow browser window still uses Web shell (no bottom bar)
        tester.view.physicalSize = const Size(700, 800);
        final narrowWebContainer = ProviderContainer(
          overrides: [
            historyRepositoryProvider.overrideWithValue(repo),
            isWebPlatformProvider.overrideWithValue(true),
          ],
        );
        addTearDown(narrowWebContainer.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: narrowWebContainer,
            child: MaterialApp.router(
              routerConfig: narrowWebContainer.read(appRouterProvider),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byTooltip('Search tools and formulas'), findsOneWidget);
        expect(find.text('WORKBENCH STUDIO'), findsOneWidget);

        // 3. Full Web layout shows live tape instead of static placeholder
        tester.view.physicalSize = const Size(1280, 800);
        await tester.pumpAndSettle();

        expect(find.text('History will appear here.'), findsNothing);
        expect(find.textContaining('Tape (1)'), findsOneWidget);
        expect(find.text('8 * 9'), findsOneWidget);
        expect(find.text('= 72'), findsOneWidget);
        expect(tester.takeException(), isNull);

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );

    testWidgets(
      'Web UnitConverter, AllToolsScreen, and SettingsScreen adapt cleanly without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final repo = _InMemoryHistoryRepo();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              historyRepositoryProvider.overrideWithValue(repo),
              isWebPlatformProvider.overrideWithValue(true),
            ],
            child: const MaterialApp(home: UnitConverterScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('ALL LENGTH UNITS (TAP TO SELECT)'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              historyRepositoryProvider.overrideWithValue(repo),
              isWebPlatformProvider.overrideWithValue(true),
            ],
            child: const MaterialApp(home: AllToolsScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Mathematics'), findsWidgets);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              historyRepositoryProvider.overrideWithValue(repo),
              isWebPlatformProvider.overrideWithValue(true),
            ],
            child: const MaterialApp(home: SettingsScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('KreateKode'), findsOneWidget);
        expect(find.text('KreateCalc+ Version 1.1.0'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
