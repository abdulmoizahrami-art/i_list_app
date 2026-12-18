import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/core/utils/app_log.dart';

class OnboardingComplete extends Notifier<bool> {
  @override
  bool build() {
    return ref
            .watch(sharedPreferencesProvider)
            .getBool(PrefKeys.onboardingComplete) ??
        false;
  }

  Future<void> complete() async {
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setBool(PrefKeys.onboardingComplete, true);
      state = true;
    } catch (error, stack) {
      AppLog.error(
        AppLog.onboarding,
        'Failed to persist onboarding flag',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  }
}

final onboardingCompleteProvider = NotifierProvider<OnboardingComplete, bool>(
  OnboardingComplete.new,
);
