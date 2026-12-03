import 'package:flutter/foundation.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

class UsersModel extends ChangeNotifier {
  final _repo = HttpUserRepository(ApiClient());

  bool loading = false;
  ApiException? error;
  List<User> items = [];
  String query = '';

  List<User> get visible => [
    for (final u in items)
      if (u.name.toLowerCase().contains(query.toLowerCase())) u,
  ];

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repo.getAll();
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  void search(String value) {
    query = value;
    notifyListeners();
  }
}
