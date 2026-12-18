import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:ilist/core/utils/app_log.dart';

QueryExecutor openConnection() {
  return LazyDatabase(() async {
    try {
      final result = await WasmDatabase.open(
        databaseName: 'ilist',
        sqlite3Uri: Uri.parse('sqlite3.wasm'),
        driftWorkerUri: Uri.parse('drift_worker.js'),
      );

      AppLog.info(
        AppLog.database,
        'Opened browser database using ${result.chosenImplementation}',
      );
      return result.resolvedExecutor;
    } catch (error, stack) {
      AppLog.error(
        AppLog.database,
        'Failed to open browser SQLite database',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  });
}

QueryExecutor memoryConnection() => throw UnsupportedError(
  'AppDatabase.memory() is only available on native test platforms.',
);
