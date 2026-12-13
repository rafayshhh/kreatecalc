import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:kreatecalc/app/router/app_router.dart';
import 'package:kreatecalc/features/history/data/history_repository.dart';
import 'package:kreatecalc/features/history/domain/history_entry.dart';
import 'package:kreatecalc/features/history/providers/history_provider.dart';
import 'package:kreatecalc/features/tools/data/tools_registry.dart';
import 'package:kreatecalc/features/tools/domain/tool_definition.dart';
import 'package:kreatecalc/features/tools/math/presentation/extended/extended_math_tools_catalog.dart';
import 'package:kreatecalc/features/tools/math/presentation/extended/generic_math_tool_screen.dart';
import 'package:kreatecalc/features/tools/presentation/all_tools_screen.dart';
import 'package:kreatecalc/features/tools/presentation/tools_screen.dart';

class _InMemoryHistoryRepo implements HistoryRepository {
  final List<HistoryEntryV2> entries = [];

  @override
  List<HistoryEntryV2> getEntries() => List.unmodifiable(entries);

  @override
  Future<void> addEntry(HistoryEntryV2 entry) async {
    entries.insert(0, entry);
  }

  @override
  Future<void> deleteEntry(String id) async {
    entries.removeWhere((e) => e.id == id);
  }

  @override
  Future<void> clearAll() async {
    entries.clear();
  }
}

void main() {
  final tempDir = Directory.systemTemp.createTempSync(
    'hive_extended_math_test',
  );

  setUpAll(() async {
    Hive.init(tempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('50 Extended Math Tools Registry & Router Integrity', () {
    test(
      'Total tools = 200 (101 Mathematics) with zero duplicate IDs or routes',
      () {
        expect(ExtendedMathToolsCatalog.allSpecs.length, 50);
        expect(ToolsRegistry.allTools.length, 200);
        expect(
          ToolsRegistry.getToolsByCategory(ToolCategory.mathematics).length,
          101,
        );

        final ids = ToolsRegistry.allTools.map((t) => t.id).toList();
        final routes = ToolsRegistry.allTools.map((t) => t.route).toList();
        expect(ids.toSet().length, 200, reason: 'Duplicate tool ID detected');
        expect(
          routes.toSet().length,
          200,
          reason: 'Duplicate tool route detected',
        );
      },
    );

    test(
      'Every one of the 50 math tool specs computes cleanly with defaults',
      () {
        for (final spec in ExtendedMathToolsCatalog.allSpecs) {
          final defaults = {for (final f in spec.fields) f.key: f.defaultValue};
          final output = spec.compute(defaults);
          expect(
            output.primaryValue,
            isNotEmpty,
            reason: '${spec.id} produced empty value',
          );
        }
      },
    );

    test('All 50 extended routes are registered in GoRouter and resolve without error', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final router = container.read(appRouterProvider);

      for (final spec in ExtendedMathToolsCatalog.allSpecs) {
        final matches = router.configuration.findMatch(Uri.parse(spec.route));
        expect(
          matches.matches,
          isNotEmpty,
          reason: 'Missing route for ${spec.route}',
        );
      }
    });
  });

  group('Extended Math UI Screen & Hub Dynamic Counts', () {
    late _InMemoryHistoryRepo repo;

    setUp(() {
      repo = _InMemoryHistoryRepo();
    });

    Widget wrap(Widget child) => ProviderScope(
      overrides: [historyRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(home: child),
    );

    testWidgets(
      'ToolsScreen and AllToolsScreen reflect 200 tools dynamically',
      (tester) async {
        await tester.pumpWidget(wrap(const ToolsScreen()));
        await tester.pumpAndSettle();
        expect(find.text('200 Specialized Calculators'), findsOneWidget);

        await tester.pumpWidget(wrap(const AllToolsScreen()));
        await tester.pumpAndSettle();
        expect(find.text('Search 200 tools...'), findsOneWidget);
      },
    );

    testWidgets(
      'GenericMathToolScreen renders, computes live, saves history, and restores JSON state',
      (tester) async {
        final spec = ExtendedMathToolsCatalog.byId('cubic_solver');
        await tester.pumpWidget(wrap(GenericMathToolScreen(spec: spec)));
        await tester.pumpAndSettle();

        expect(find.text('Cubic Equation Solver'), findsOneWidget);
        expect(find.text('1, 2, 3'), findsOneWidget);

        // Save to history
        await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
        await tester.pumpAndSettle();
        expect(repo.entries.length, 1);
        expect(repo.entries.first.toolRoute, spec.route);
        final savedState = jsonDecode(
          repo.entries.first.toolStateJson!,
        ) as Map<String, dynamic>;
        expect(savedState['b'], '-6');

        // Render with custom saved state restored
        await tester.pumpWidget(
          wrap(
            GenericMathToolScreen(
              spec: spec,
              initialStateJson: jsonEncode({
                'a': '1',
                'b': '0',
                'c': '1',
                'd': '-2',
              }),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('1 Real & 2 Complex Conjugate Roots'), findsOneWidget);
      },
    );

    testWidgets(
      'GenericMathToolScreen renders all 50 specs without layout exceptions',
      (tester) async {
        for (final spec in ExtendedMathToolsCatalog.allSpecs) {
          await tester.pumpWidget(
            wrap(
              GenericMathToolScreen(
                key: ValueKey('smoke_${spec.id}'),
                spec: spec,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.text(spec.title),
            findsWidgets,
            reason: 'Failed rendering ${spec.id}',
          );
        }
      },
    );
  });
}
