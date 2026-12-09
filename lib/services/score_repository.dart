import 'package:goose/game/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScoreRepository {
  static const String _bestScoreKey = 'goose_best_score';
  static const String _mutedKey = 'goose_muted';
  static const String _skinKey = 'goose_selected_skin';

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
}
