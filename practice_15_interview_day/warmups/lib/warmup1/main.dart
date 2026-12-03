// Warm-up 1: a counter in a ChangeNotifier, shared by two screens.
// flutter run -t lib/warmup1/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Counter extends ChangeNotifier {
  int value = 0;

  void increment() {
    value++;
    notifyListeners();
  }
}

// Provider above MaterialApp: every route sees the same Counter.
void main() => runApp(
  ChangeNotifierProvider(create: (_) => Counter(), child: const App()),
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(home: CountScreen(title: 'First', second: true));
}

class CountScreen extends StatelessWidget {
  const CountScreen({super.key, required this.title, this.second = false});

  final String title;
  final bool second;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<Counter>().value; // watch in build
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text('$count', style: Theme.of(context).textTheme.displayLarge),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: context.read<Counter>().increment, // read in callbacks
        child: const Icon(Icons.add),
      ),
      persistentFooterButtons: [
        if (second)
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CountScreen(title: 'Second'),
              ),
            ),
            child: const Text('Open second screen'),
          ),
      ],
    );
  }
}
