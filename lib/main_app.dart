import 'package:ilist/core/config/theme/i_app_theme.dart';
import 'package:ilist/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:ilist/ilist.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    //
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ilist',
      theme: IAppTheme().lightTheme,
      darkTheme: IAppTheme().darkTheme,
      themeMode: ThemeMode.system,
      home: OnboardingPage(),
    );
  }
}
