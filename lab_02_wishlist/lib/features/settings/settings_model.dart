import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// R20: loaded before runApp, so the first frame already has the right theme.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const sortOptions = ['title', 'price', 'rating'];

  bool dark = false;

  /// The default sort of the catalogue (a filter default).
  String sortBy = 'title';

  /// Absolute path of the profile photo in the documents directory (R32).
  String? photoPath;

  Future<void> load() async {
    dark = await _prefs.getBool('dark') ?? false;
    sortBy = await _prefs.getString('sortBy') ?? 'title';
    photoPath = await _prefs.getString('photoPath');
  }

  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await _prefs.setBool('dark', value);
  }

  Future<void> setSortBy(String value) async {
    sortBy = value;
    notifyListeners();
    await _prefs.setString('sortBy', value);
  }

  Future<void> setPhotoPath(String path) async {
    photoPath = path;
    notifyListeners();
    await _prefs.setString('photoPath', path);
  }
}
