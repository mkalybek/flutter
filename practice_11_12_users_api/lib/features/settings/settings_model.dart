import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The initial values are read in main() before runApp, so the first frame
/// already has the right theme: no flash of light before dark.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required this.dark, this.city, this.avatarPath});

  final SharedPreferencesAsync _prefs;

  bool dark;
  String? city;

  /// Path of avatar.jpg in Documents, so the photo survives a restart.
  String? avatarPath;

  // notifyListeners first: the screen must not wait for the disk.
  Future<void> setDark(bool v) async {
    dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    city = c;
    notifyListeners();
    c == null
        ? await _prefs.remove('cityFilter')
        : await _prefs.setString('cityFilter', c);
  }

  Future<void> setAvatarPath(String path) async {
    avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }
}
