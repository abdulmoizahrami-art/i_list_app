import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/features/onboarding/presentation/widgets/onbording_header1.dart';
import 'package:ilist/features/onboarding/presentation/widgets/onbording_header2.dart';
import 'package:ilist/features/widgets/i_button.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int step = 1;

  Future<void> _finishOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(PrefKeys.onboardingComplete, true);

    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              if (step == 1) const OnbordingHeader1(),
              if (step == 2) const OnbordingHeader2(),
              IButton(
                text: step == 1 ? 'ادامه دهید' : 'شروع',
                width: 322,
                onTap: () async {
                  if (step == 1) {
                    setState(() {
                      step = 2;
                    });
                    return;
                  }

                  await _finishOnboarding();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
