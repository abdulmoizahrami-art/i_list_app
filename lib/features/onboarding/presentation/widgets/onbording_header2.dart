import 'package:ilist/features/onboarding/presentation/widgets/onboarding_squares.dart';
import 'package:ilist/ilist.dart';

class OnbordingHeader2 extends StatelessWidget {
  const OnbordingHeader2({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 500,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const OnboardingSquares(
            leftImage: 'assets/images/shopping_left.png',
            rightImage: 'assets/images/grocery_right.png',
          ),
          const SizedBox(height: 10),

          Text(
            'راحت لیست\nبگیر و خرید کن',
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 30),

          Text(
            'مبلغ مورد نظر خود را\nانتخاب کن و به خرید\nادامه بده',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSecondary.withAlpha(140),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
