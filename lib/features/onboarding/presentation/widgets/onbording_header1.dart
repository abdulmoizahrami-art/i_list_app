import 'package:ilist/features/onboarding/presentation/widgets/onboarding_squares.dart';
import 'package:ilist/ilist.dart';

class OnbordingHeader1 extends StatelessWidget {
  const OnbordingHeader1({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const OnboardingSquares(
          leftImage: 'assets/images/shopping_right (1).png',
          rightImage: 'assets/images/grocery_left.png',
        ),

        const SizedBox(height: 10),

        Text(
          'هر روز نیاز\nداری',
          style: Theme.of(context).textTheme.displaySmall,
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 30),

        Text(
          'خرید خود را هوشمند کن',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSecondary.withAlpha(140),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
