import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kreatecalc/app/router/app_router.dart';
import 'package:kreatecalc/features/tools/data/tools_registry.dart';
import 'package:kreatecalc/features/history/data/history_storage.dart';
import 'package:kreatecalc/features/history/data/history_migration_service.dart';
import 'package:kreatecalc/features/history/domain/history_entry.dart';
import 'package:kreatecalc/features/settings/providers/theme_provider.dart';
import 'package:kreatecalc/core/constants/k_color_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All 200 exact tool identities and routes resolve without errors', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    expect(ToolsRegistry.allTools.length, 200);
    expect(ToolsRegistry.allTools.map((t) => t.id).toSet().length, 200);
    expect(ToolsRegistry.allTools.map((t) => t.route).toSet().length, 200);
    for (final tool in ToolsRegistry.allTools) {
      expect(ToolsRegistry.getById(tool.id), same(tool));
      expect(
        router.configuration.findMatch(Uri.parse(tool.route)).error,
        isNull,
        reason: tool.route,
      );
    }
    for (final invalid in [
      '',
      'math',
      'interest',
      'loan_',
      'COMPLEX_NUMBER',
      ' complex_number ',
    ]) {
      expect(ToolsRegistry.getById(invalid), isNull, reason: invalid);
    }
  });

  group('History recovery and preferences', () {
    late Directory directory;
    setUp(() {
      directory = Directory.systemTemp.createTempSync('history_recovery_');
      Hive.init(directory.path);
      if (!Hive.isAdapterRegistered(1))
        Hive.registerAdapter(HistoryEntryAdapter());
      if (!Hive.isAdapterRegistered(0))
        Hive.registerAdapter(HistoryEntryV2Adapter());
    });
    tearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });
    test('Unreadable history survives startup byte-for-byte', () async {
      final file = File('${directory.path}/kreate_history_box_v2.hive');
      final original = List<int>.filled(35, 255);
      await file.writeAsBytes(original);
      expect(await openHistoryStorage(), isNull);
      expect(await file.readAsBytes(), original);
    });
    test('Migration retains newer V2 entries and is restart safe', () async {
      final old = await Hive.openBox<HistoryEntry>('kreate_history_box');
      final newer = await Hive.openBox<HistoryEntryV2>('kreate_history_box_v2');
      final now = DateTime(2026, 1, 1);
      await old.put(
        'same',
        HistoryEntry(
          id: 'same',
          expression: '1+1',
          result: '2',
          timestamp: now,
        ),
      );
      await newer.put(
        'same',
        HistoryEntryV2(
          id: 'same',
          expression: '2+2',
          result: '4',
          timestamp: now,
        ),
      );
      await HistoryMigrationService.runMigration();
      expect(newer.get('same')!.result, '4');
      expect(await Hive.boxExists('kreate_history_box'), isFalse);
      await HistoryMigrationService.runMigration();
      expect(newer.length, 1);
    });
    test(
      'Legacy display labels and stable palette identifiers both restore',
      () async {
        final box = await Hive.openBox('kreate_settings_box');
        for (final value in [
          'Kreate Blue',
          'kreateBlue',
          'Royal Purple',
          'royalPurple',
        ]) {
          await box.put('color_theme', value);
          final container = ProviderContainer();
          final expected = value.contains('Purple') || value.contains('purple')
              ? KColorTheme.royalPurple
              : KColorTheme.kreateBlue;
          expect(container.read(colorThemeProvider), expected);
          container.dispose();
        }
        final container = ProviderContainer();
        await container
            .read(colorThemeProvider.notifier)
            .setColorTheme(KColorTheme.amoled);
        expect(box.get('color_theme'), 'amoled');
        expect(
          KColorTheme.amoled.palette(Brightness.dark).background,
          Colors.black,
        );
        container.dispose();
      },
    );
  });
}
