import 'package:ilist/ilist.dart';

class ColorCatalog extends StatelessWidget {
  const ColorCatalog({super.key});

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
          Container(
            width: 200,
            height: 60,
            color: Theme.of(context).colorScheme.primary,
            child: Text("primary"),
          ),
          Container(
            width: 200,
            height: 60,
            color: Theme.of(context).colorScheme.secondary,
            child: Text("secondary"),
          ),
          Container(
            width: 200,
            height: 60,
            color: Theme.of(context).colorScheme.surface,
            child: Text("surface"),
          ),
          Container(
            width: 200,
            height: 60,
            color: Theme.of(context).colorScheme.onSecondary,
            child: Text(
              "Text",
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.surface,
              ),
            ),
          ),
          Container(
            width: 200,
            height: 60,
            color: Theme.of(context).colorScheme.error,
            child: Text("error"),
          ),
          Container(
            width: 200,
            height: 60,
            color: Theme.of(context).colorScheme.surface,
            child: Text("Bakground"),
          ),
        ],
      ),
    );
  }
}
