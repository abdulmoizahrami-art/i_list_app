import 'package:flutter_test/flutter_test.dart';
import 'package:ilist/app/router.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('router can be created with the onboarding initial location', () {
    final router = createRouter(initialLocation: '/onboarding');

    expect(router, isNotNull);
  });

  test('onboarding completion flag persists reliably in preferences', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    expect(prefs.getBool(PrefKeys.onboardingComplete), isNull);
    await prefs.setBool(PrefKeys.onboardingComplete, true);
    expect(prefs.getBool(PrefKeys.onboardingComplete), isTrue);
  });
}
