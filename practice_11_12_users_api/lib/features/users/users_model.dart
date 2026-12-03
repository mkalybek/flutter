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

  /// The list is the saved copy because the network is gone.
  bool fromCache = false;

  /// The city filter from Settings; null shows everyone.
  List<User> inCity(String? city) => city == null
      ? items
      : [
          for (final u in items)
            if (u.address.city == city) u,
        ];

  List<String> get cities => {for (final u in items) u.address.city}.toList();

  /// A POST is in flight: Save is disabled, a double tap sends one request.
  bool saving = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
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
