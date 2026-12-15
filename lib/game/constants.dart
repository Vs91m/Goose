enum GameState {
  ready,
  playing,
  paused,
  dying,
  gameOver,
}

enum MedalTier {
  none,
  bronze,
  silver,
  gold,
  platinum,
}

enum GooseSkin {
  classic('CLASSIC', 0),
  mallard('MALLARD', 10),
  phoenix('PHOENIX', 25),
  golden('GOLDEN', 50),
  cyber('CYBER', 75),
  royal('ROYAL', 100);

  final String label;
  final int unlockScore;

  const GooseSkin(this.label, this.unlockScore);
}

class MissionProgress {
  final String label;
  final int current;
  final int target;

  const MissionProgress({
    required this.label,
    required this.current,
    required this.target,
  });

  bool get completed => current >= target;
}

class GameConstants {
  static const double defaultWorldWidth = 456.0;
  static const double worldHeight = 256.0;
  static const double groundHeight = 44.0;
  static const double playableHeight = worldHeight - groundHeight;

  static const double gooseStartX = 96.0;
  static const double gooseStartY = 104.0;
  static const double gooseWidth = 24.0;
  static const double gooseHeight = 18.0;
  static const double gooseHitboxInsetX = 5.0;
  static const double gooseHitboxInsetY = 4.0;

  static const double gravity = 640.0;
  static const double flapVelocity = -185.0;
  static const double maxFallSpeed = 280.0;
  static const double minPitch = -0.45;
  static const double maxPitch = 1.45;

  static const double scrollSpeed = 92.0;
  static const double pipeWidth = 28.0;
  static const double pipeCapWidth = 32.0;
  static const double pipeCapHeight = 12.0;
  static const double pipeGap = 62.0;
  static const double pipeSpacing = 128.0;
  static const double pipeMinCenterY = 54.0;
  static const double pipeMaxCenterY = playableHeight - 54.0;

  static const double hitStopDuration = 0.065;
  static const double gameOverCooldown = 0.4;

  static MedalTier medalForScore(int score) {
    if (score >= 40) return MedalTier.platinum;
    if (score >= 30) return MedalTier.gold;
    if (score >= 20) return MedalTier.silver;
    if (score >= 10) return MedalTier.bronze;
    return MedalTier.none;
  }
}
