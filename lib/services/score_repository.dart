import 'package:goose/game/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScoreRepository {
  static const String _bestScoreKey = 'goose_best_score';
  static const String _mutedKey = 'goose_muted';
  static const String _skinKey = 'goose_selected_skin';
  static const String _winterThemeKey = 'goose_winter_theme';
  static const String _pipesTotalKey = 'goose_pipes_total';
  static const String _cornTotalKey = 'goose_corn_total';

  Future<int> loadBestScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_bestScoreKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> saveBestScore(int score) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestScoreKey, score);
    } catch (_) {}
  }

  Future<bool> loadMuted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_mutedKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveMuted(bool muted) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_mutedKey, muted);
    } catch (_) {}
  }

  Future<GooseSkin> loadSelectedSkin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString(_skinKey);
      if (name == null) return GooseSkin.classic;
      return GooseSkin.values.firstWhere(
        (s) => s.name == name,
        orElse: () => GooseSkin.classic,
      );
    } catch (_) {
      return GooseSkin.classic;
    }
  }

  Future<void> saveSelectedSkin(GooseSkin skin) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_skinKey, skin.name);
    } catch (_) {}
  }

  Future<bool> loadWinterTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_winterThemeKey) ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<void> saveWinterTheme(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_winterThemeKey, enabled);
    } catch (_) {}
  }

  Future<int> loadPipesTotal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_pipesTotalKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> savePipesTotal(int total) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_pipesTotalKey, total);
    } catch (_) {}
  }

  Future<int> loadCornTotal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_cornTotalKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> saveCornTotal(int total) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_cornTotalKey, total);
    } catch (_) {}
  }
}
