import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs);

  final SharedPreferencesAsync _prefs;

  bool dark = false;

  /// Debug-only override of Env.host, picked at runtime by a tester.
  String? devHost;

  Future<void> load() async {
    dark = await _prefs.getBool('dark') ?? false;
    devHost = kDebugMode ? await _prefs.getString('devHost') : null;
  }

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool('dark', value);
  }

  /// Takes effect on the next start: main.dart reads it once.
  Future<void> setDevHost(String? host) async {
    devHost = host;
    notifyListeners();
    host == null
        ? await _prefs.remove('devHost')
        : await _prefs.setString('devHost', host);
  }
}
