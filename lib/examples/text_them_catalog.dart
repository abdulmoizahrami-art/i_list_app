import 'package:ilist/ilist.dart';

class TextThemCatalog extends StatelessWidget {
  const TextThemCatalog({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.onSecondary,
          ),
        ),
      ),
      body: Column(
        children: [
          Text("displayLarge", style: Theme.of(context).textTheme.displayLarge),
          Text(
            "displayMedum",
            style: Theme.of(context).textTheme.displayMedium,
          ),
          Text("displaySmall", style: Theme.of(context).textTheme.displaySmall),
          Text("HeadLarge", style: Theme.of(context).textTheme.headlineLarge),
          Text("HeadMedum", style: Theme.of(context).textTheme.headlineMedium),
          Text("HeadSmall", style: Theme.of(context).textTheme.headlineSmall),
          Text("titleLarge", style: Theme.of(context).textTheme.titleLarge),
          Text("titleeMedum", style: Theme.of(context).textTheme.titleMedium),
          Text("titleSmall", style: Theme.of(context).textTheme.titleSmall),
          Text("bodylarge", style: Theme.of(context).textTheme.bodyLarge),
          Text("bodyMedum", style: Theme.of(context).textTheme.bodyMedium),
          Text("bodySmall", style: Theme.of(context).textTheme.bodySmall),
          Text("laballarge", style: Theme.of(context).textTheme.labelLarge),
          Text("labalMedum", style: Theme.of(context).textTheme.labelMedium),
          Text("LabalSmall", style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
