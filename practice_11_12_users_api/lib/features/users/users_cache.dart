import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:users_api/features/users/user.dart';

/// The last good list, as users.json in Documents. Never Temporary: the OS
/// may clear that directory whenever it likes.
class UsersCache {
  UsersCache([this._directory = getApplicationDocumentsDirectory]);

  final Future<Directory> Function() _directory;

  Future<File> get _file async =>
      File('${(await _directory()).path}/users.json');

  Future<void> save(List<User> users) async => (await _file).writeAsString(
    jsonEncode([for (final u in users) u.toJson()]),
  );

  /// null when there is no file (or it cannot be read): "nothing saved".
  Future<List<User>?> load() async {
    final file = await _file;
    if (!await file.exists()) return null;
    try {
      final json = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [for (final e in json) User.fromJson(e as Map<String, dynamic>)];
    } on FormatException {
      return null;
    } on TypeError {
      return null; // a file from an older model version: same as no cache
    }
  }
}
