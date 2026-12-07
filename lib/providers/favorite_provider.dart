import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteProvider extends ChangeNotifier {
  FavoriteProvider(this._prefs) {
    // Pertemuan 22: memuat status favorit saat aplikasi dibuka.
    for (final key in _prefs.getKeys()) {
      if (key.startsWith('favorite_') && _prefs.getBool(key) == true) {
        _favorites.add(key.substring('favorite_'.length));
      }
    }
  }

  final SharedPreferences _prefs;
  final Set<String> _favorites = {};
  int get count => _favorites.length;
  bool isFavorite(String name) => _favorites.contains(name);

  Future<void> toggle(String name) async {
    final favoriteStatus = !_favorites.contains(name);
    if (favoriteStatus) {
      _favorites.add(name);
    } else {
      _favorites.remove(name);
    }
    notifyListeners();
    await _prefs.setBool('favorite_$name', favoriteStatus);
  }
}
