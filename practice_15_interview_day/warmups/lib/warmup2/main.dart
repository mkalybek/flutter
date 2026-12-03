// Warm-up 2: a list from a fake repository that fails on demand.
// Four branches in one switch; the model gets its repository by constructor.
// flutter run -t lib/warmup2/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract interface class ItemRepository {
  Future<List<String>> getAll();
}

class FakeItemRepository implements ItemRepository {
  bool fail = true; // the first load fails, Retry succeeds
  bool empty = false;

  @override
  Future<List<String>> getAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (fail) {
      fail = false;
      throw Exception('offline');
    }
    return empty ? [] : ['Apples', 'Bread', 'Coffee'];
  }
}

sealed class ItemsState {}

class Loading extends ItemsState {}

class Failed extends ItemsState {}

class Loaded extends ItemsState {
  Loaded(this.items);
  final List<String> items;
}

/// No BuildContext and no mounted: the screen just watches it.
class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);

  final ItemRepository _repo;
  ItemsState state = Loading();

  Future<void> load() async {
    state = Loading();
    notifyListeners();
    try {
      state = Loaded(await _repo.getAll());
    } on Exception {
      state = Failed();
    }
    notifyListeners();
  }
}

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => ItemsModel(FakeItemRepository())..load(),
    child: const MaterialApp(home: ItemsScreen()),
  ),
);

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ItemsModel>().state;
    final retry = context.read<ItemsModel>().load;
    return Scaffold(
      appBar: AppBar(title: const Text('Items')),
      body: switch (state) {
        Loading() => const Center(child: CircularProgressIndicator()),
        Failed() => Center(
          child: FilledButton(onPressed: retry, child: const Text('Retry')),
        ),
        Loaded(:final items) when items.isEmpty => Center(
          child: TextButton(
            onPressed: retry,
            child: const Text('Nothing yet. Reload'),
          ),
        ),
        Loaded(:final items) => ListView(
          children: [for (final i in items) ListTile(title: Text(i))],
        ),
      },
    );
  }
}
