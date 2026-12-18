import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

QueryExecutor openConnection() {
  return LazyDatabase(() async {
    try {
      if (Platform.isAndroid) {
        await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
      }

      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'ilist.sqlite'));

      AppLog.info(AppLog.database, 'Opening SQLite at ${file.path}');
      return NativeDatabase.createInBackground(file);
    } catch (error, stack) {
      AppLog.error(
        AppLog.database,
        'Failed to open SQLite',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  });
}

QueryExecutor memoryConnection() => NativeDatabase.memory();
