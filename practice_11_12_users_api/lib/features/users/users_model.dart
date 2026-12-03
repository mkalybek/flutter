import 'package:flutter/foundation.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

/// Owns loading / error / items. Not a State (no mounted, no BuildContext)
/// and not a repository (no http).
class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;

  /// A POST is in flight: Save is disabled, a double tap sends one request.
  bool saving = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repo.getAll();
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Puts the server's version (with its id) at the top. Throws ApiException
  /// to the form, which shows a SnackBar and stays open.
  Future<void> create(User draft) async {
    saving = true;
    notifyListeners();
    try {
      final saved = await _repo.create(draft);
      items = [saved, ...items];
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
