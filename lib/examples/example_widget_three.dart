import 'package:ilist/ilist.dart';

class ExampleOFWidgetThree extends StatelessWidget {
  const ExampleOFWidgetThree({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Padding(
        padding: EdgeInsets.all(30),
        child: ListView(
          children: [
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            ElevatedButton(onPressed: () {}, child: Icon(Icons.conveyor_belt)),
            MySwith(),
            Switch(
              value: true,

              onChanged: (v) {},
              activeThumbColor: Colors.green,
              inactiveTrackColor: Colors.red,
            ),
            Slider(value: 0.4, onChanged: (v) {}),
            Slider(value: 0.4, onChanged: (v) {}),
            Slider(value: 0.4, onChanged: (v) {}),
            Slider(value: 0.4, onChanged: (v) {}),
            Slider(value: 0.4, onChanged: (v) {}),
            Slider(value: 0.4, onChanged: (v) {}),
            Slider(value: 0.4, onChanged: (v) {}),
            Slider(value: 0.4, onChanged: (v) {}),
            Slider(value: 0.4, onChanged: (v) {}),
            Slider(value: 0.4, onChanged: (v) {}),
            Text("data"),
            Text("data"),
            Text("data"),
            Slider(value: 0.4, onChanged: (v) {}),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
            Text("data"),
          ],
        ),
      ),
    );
  }
}

class MySwith extends StatefulWidget {
  const MySwith({super.key});

  @override
  State<MySwith> createState() => _MySwithState();
}

class _MySwithState extends State<MySwith> {
  bool value = false;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: (v) {
        setState(() {
          value = v;
        });
      },
      activeThumbColor: Colors.green,
      inactiveTrackColor: Colors.red,
    );
  }
}
