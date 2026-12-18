import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/app/app.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/app_log.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        AppLog.error(
          AppLog.startup,
          'Flutter framework error',
          error: details.exception,
          stackTrace: details.stack,
        );
        FlutterError.presentError(details);
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        AppLog.error(
          AppLog.startup,
          'Uncaught platform error',
          error: error,
          stackTrace: stack,
        );
        return true;
      };

      AppLog.info(AppLog.startup, 'Starting Ilist');
      await initializeDateFormatting('fa');
      final prefs = await SharedPreferences.getInstance();
      AppLog.info(AppLog.startup, 'Preferences loaded');

      runApp(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const IlistApp(),
        ),
      );
    },
    (error, stack) {
      AppLog.error(
        AppLog.startup,
        'Uncaught zone error',
        error: error,
        stackTrace: stack,
      );
    },
  );
}
