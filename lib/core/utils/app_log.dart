import 'dart:developer' as developer;

/// Named-section logger so form and screen errors are easy to find in DevTools.
///
/// Filter the debug console by `ilist` or by a section such as `list_form`.
abstract final class AppLog {
  static const name = 'ilist';

  static const startup = 'startup';
  static const onboarding = 'onboarding';
  static const lists = 'lists';
  static const listForm = 'list_form';
  static const listDetails = 'list_details';
  static const itemForm = 'item_form';
  static const items = 'items';
  static const wallet = 'wallet';
  static const image = 'image';
  static const database = 'database';
  static const validation = 'validation';

  static void info(String section, String message) {
    developer.log('[$section] $message', name: name, level: 800);
  }

  static void warn(String section, String message) {
    developer.log('[$section] $message', name: name, level: 900);
  }

  static void error(
    String section,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      '[$section] $message',
      name: name,
      error: error,
      stackTrace: stackTrace,
      level: 1000,
    );
  }
}
