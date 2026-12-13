import 'dart:async';

import 'package:hive/hive.dart';

import '../../../core/services/kreate_logger.dart';
import '../domain/history_entry.dart';

/// Never truncate, replace or delete an unreadable user database automatically.
Future<Box<HistoryEntryV2>?> openHistoryStorage() =>
    openPreservedBox<HistoryEntryV2>('kreate_history_box_v2');

/// Hive 2 can also report a failed open through an internal concurrent-open
/// completer. Contain that duplicate asynchronous error at the storage boundary.
Future<Box<T>?> openPreservedBox<T>(String name) {
  final result = Completer<Box<T>?>();
  void fail(Object error, StackTrace stack) {
    if (!result.isCompleted) {
      KreateLogger.error(
        'History unavailable; original data preserved.',
        error,
        stack,
      );
      result.complete(null);
    }
  }

  runZonedGuarded(() async {
    try {
      final box = await Hive.openBox<T>(name, crashRecovery: false);
      if (!result.isCompleted) result.complete(box);
    } catch (error, stack) {
      fail(error, stack);
    }
  }, fail);
  return result.future;
}
