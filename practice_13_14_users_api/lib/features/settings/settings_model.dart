import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs);

  final SharedPreferencesAsync _prefs;

  bool dark = false;

  Future<void> load() async {
    dark = await _prefs.getBool('dark') ?? false;
  }

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool('dark', value);
  }
}
