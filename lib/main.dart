import 'features/history/data/history_storage.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/theme/k_theme.dart';
import 'features/history/domain/history_entry.dart';
import 'features/history/data/history_repository.dart';
import 'features/history/data/history_migration_service.dart';
import 'features/history/providers/history_provider.dart';
import 'features/favorites/providers/favorites_provider.dart';
import 'features/calculator/providers/calculator_provider.dart';
import 'features/tools/application/recent_tools_provider.dart';
import 'features/settings/providers/theme_provider.dart';
import 'features/settings/providers/app_settings_provider.dart';
import 'core/services/feedback_service.dart';
import 'core/services/kreate_logger.dart';
import 'app/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Hive.initFlutter();
    Hive.registerAdapter(HistoryEntryAdapter());
    Hive.registerAdapter(HistoryEntryV2Adapter());
  } catch (e, st) {
    KreateLogger.error('Hive initialization error: $e', e, st);
  }

  try {
    await HistoryMigrationService.runMigration();
  } catch (e, st) {
    KreateLogger.error('History migration error: $e', e, st);
  }

  try {
    await ThemeNotifier.init();
    await AppSettingsNotifier.init();
    await FeedbackNotifier.init();
    await FavoritesNotifier.init();
    await RecentToolsNotifier.init();
    await CalculatorNotifier.init();
  } catch (e, st) {
    KreateLogger.error('Notifier initialization error: $e', e, st);
  }

  final newBox = await openHistoryStorage();

  final historyRepo = HiveHistoryRepository(newBox);

  runApp(
    ProviderScope(
      overrides: [historyRepositoryProvider.overrideWithValue(historyRepo)],
      child: const KreateCalculatorApp(),
    ),
  );
}

class KreateCalculatorApp extends ConsumerWidget {
  const KreateCalculatorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeProvider);
    final colorTheme = ref.watch(colorThemeProvider);

    return MaterialApp.router(
      title: 'KreateCalc+',
      debugShowCheckedModeBanner: false,
      theme: KTheme.buildTheme(
        brightness: Brightness.light,
        colorTheme: colorTheme,
      ),
      darkTheme: KTheme.buildTheme(
        brightness: Brightness.dark,
        colorTheme: colorTheme,
      ),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) => Column(
        children: [
          if (historyRepoUnavailable(ref))
            Material(
              color: Theme.of(context).colorScheme.errorContainer,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'History storage could not be opened. Existing data was preserved. New calculations are temporary until you restart successfully.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ),
            ),
          Expanded(child: child ?? const SizedBox.shrink()),
        ],
      ),
    );
  }
}

bool historyRepoUnavailable(WidgetRef ref) {
  final repository = ref.watch(historyRepositoryProvider);
  return repository is HiveHistoryRepository && !repository.isAvailable;
}
