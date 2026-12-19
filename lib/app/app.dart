import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilist/app/router.dart';
import 'package:ilist/app/theme/app_theme.dart';
import 'package:ilist/app/theme/theme_mode_provider.dart';
import 'package:ilist/core/constants/app_constants.dart';
import 'package:ilist/core/providers/core_providers.dart';
import 'package:ilist/l10n/app_localizations.dart';

class IlistApp extends ConsumerStatefulWidget {
  const IlistApp({super.key});

  @override
  ConsumerState<IlistApp> createState() => _IlistAppState();
}

class _IlistAppState extends ConsumerState<IlistApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final done =
        ref
            .read(sharedPreferencesProvider)
            .getBool(PrefKeys.onboardingComplete) ??
        false;
    _router = createRouter(
      initialLocation: done ? '/splash?next=/' : '/splash?next=/onboarding',
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: const Locale('fa'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
    );
  }
}
