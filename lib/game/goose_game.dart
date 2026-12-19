import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:goose/art/goose_sprites.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/game/components/floating_text.dart';
import 'package:goose/game/components/goose_player.dart';
import 'package:goose/game/components/pipe_spawner.dart';
import 'package:goose/game/components/retro_background.dart';
import 'package:goose/game/components/scrolling_ground.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/services/score_repository.dart';
import 'package:goose/services/sound_service.dart';
import 'package:material_ui/material_ui.dart';

class GooseGame extends FlameGame
    with TapCallbacks, KeyboardEvents, HasCollisionDetection {
  static const String titleOverlayId = 'title';
  static const String hudOverlayId = 'hud';
  static const String pauseOverlayId = 'pause';
  static const String gameOverOverlayId = 'gameOver';
  static const String unlockablesOverlayId = 'unlockables';

  final ScoreRepository scoreRepository;
  final SoundService soundService;
  final GooseSpriteSheet? preloadedSprites;
  final Random? rng;

  final ValueNotifier<GameState> stateNotifier = ValueNotifier(GameState.ready);
  final ValueNotifier<int> scoreNotifier = ValueNotifier(0);
  final ValueNotifier<int> bestScoreNotifier = ValueNotifier(0);
  final ValueNotifier<bool> isNewBestNotifier = ValueNotifier(false);
  final ValueNotifier<bool> mutedNotifier = ValueNotifier(false);
  final ValueNotifier<GooseSkin> skinNotifier = ValueNotifier(GooseSkin.classic);
  final ValueNotifier<bool> winterThemeNotifier = ValueNotifier(true);
  final ValueNotifier<int> cornStreakNotifier = ValueNotifier(0);
  final ValueNotifier<bool> hasShieldNotifier = ValueNotifier(false);
  final ValueNotifier<List<MissionProgress>> missionsNotifier =
      ValueNotifier(const []);
final ValueNotifier<bool> godModeNotifier = ValueNotifier(true);
  late final GooseSpriteSheet sprites;
  late final GoosePlayer goose;
  late final PipeSpawner pipeSpawner;
  late final RectangleComponent _hitFlash;

  double _worldWidth = GameConstants.defaultWorldWidth;
  double _trauma = 0;
  double _shakeTime = 0;
  double _hitStopTimer = 0;
  double _flashAlpha = 0;
  double _gameOverTimer = 0;
  double _invulnTimer = 0;
  int _pipesTotal = 0;
  int _cornTotal = 0;

  GooseGame({
    ScoreRepository? scoreRepository,
    SoundService? soundService,
    this.preloadedSprites,
    this.rng,
  })  : scoreRepository = scoreRepository ?? ScoreRepository(),
        soundService = soundService ?? SoundService();

  double get worldWidth => _worldWidth;
  GameState get state => stateNotifier.value;
  int get score => scoreNotifier.value;
  int get bestScore => bestScoreNotifier.value;
  GooseSkin get skin => skinNotifier.value;
  double get trauma => _trauma;
  bool get isInHitStop => _hitStopTimer > 0;
  bool get isInvulnerable => _invulnTimer > 0;
  double get currentScrollSpeed => state == GameState.playing
      ? (GameConstants.scrollSpeed + (score ~/ 10) * 4.0)
          .clamp(GameConstants.scrollSpeed, 132.0)
      : GameConstants.scrollSpeed;

  @override
  Color backgroundColor() => PixelPalette.backdrop;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (size.y <= 0 || size.x <= 0) return;
    final zoom = size.y / GameConstants.worldHeight;
    _worldWidth = (size.x / zoom).clamp(240.0, 1200.0);
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.zoom = zoom;
    if (isLoaded) {
      _hitFlash.size.setValues(_worldWidth, GameConstants.worldHeight);
    }
  }

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;

    sprites = preloadedSprites ?? await GooseSpriteSheet.load();
    await soundService.preload();

    bestScoreNotifier.value = await scoreRepository.loadBestScore();
    final muted = await scoreRepository.loadMuted();
    mutedNotifier.value = muted;
    soundService.setMuted(muted);

    final savedSkin = await scoreRepository.loadSelectedSkin();
    if (bestScoreNotifier.value >= savedSkin.unlockScore) {
      skinNotifier.value = savedSkin;
    }

    winterThemeNotifier.value = await scoreRepository.loadWinterTheme();
    _pipesTotal = await scoreRepository.loadPipesTotal();
    _cornTotal = await scoreRepository.loadCornTotal();
    _refreshMissions();

    world.add(RetroBackground(sprites: sprites));
    pipeSpawner = PipeSpawner(sprites: sprites, rng: rng);
    world.add(pipeSpawner);
    world.add(ScrollingGround(sprites: sprites));
    goose = GoosePlayer(sprites: sprites);
    world.add(goose);

    _hitFlash = RectangleComponent(
      size: Vector2(_worldWidth, GameConstants.worldHeight),
      paint: Paint()..color = const Color(0x00FFFFFF),
      priority: 20,
    );
    world.add(_hitFlash);

    overlays.add(titleOverlayId);
  }

  void selectSkin(GooseSkin target) {
    if (bestScoreNotifier.value < target.unlockScore) return;
    skinNotifier.value = target;
    goose.applySkin(target);
    scoreRepository.saveSelectedSkin(target);
    soundService.playSwoosh();
  }

  void openUnlockables() {
    if (state != GameState.ready) return;
    overlays.remove(titleOverlayId);
    overlays.add(unlockablesOverlayId);
    soundService.playSwoosh();
  }

  void closeUnlockables() {
    if (!overlays.isActive(unlockablesOverlayId)) return;
    overlays.remove(unlockablesOverlayId);
    if (state == GameState.ready) {
      overlays.add(titleOverlayId);
    }
    soundService.playSwoosh();
  }

  void flap() {
    if (state == GameState.ready) {
      stateNotifier.value = GameState.playing;
      overlays.remove(titleOverlayId);
      overlays.add(hudOverlayId);
      goose.flap();
      soundService.playFlap();
    } else if (state == GameState.playing) {
      goose.flap();
      soundService.playFlap();
    }
  }

  void _refreshMissions() {
    final pipesTarget = ((_pipesTotal ~/ 25) + 1) * 25;
    final cornTarget = ((_cornTotal ~/ 15) + 1) * 15;
    final bestTarget = ((bestScoreNotifier.value ~/ 10) + 1) * 10;
    missionsNotifier.value = [
      MissionProgress(
        label: 'PASS $pipesTarget PIPES',
        current: _pipesTotal,
        target: pipesTarget,
      ),
      MissionProgress(
        label: 'COLLECT $cornTarget CORN',
        current: _cornTotal,
        target: cornTarget,
      ),
      MissionProgress(
        label: 'BEST SCORE $bestTarget',
        current: bestScoreNotifier.value,
        target: bestTarget,
      ),
    ];
  }

  void incrementScore({Vector2? worldPos}) {
    _pipesTotal++;
    _refreshMissions();
    addScore(1, worldPos: worldPos, color: PixelPalette.white, isCoin: false);
  }

  void collectCorn({required Vector2 worldPos}) {
    final streak = cornStreakNotifier.value + 1;
    cornStreakNotifier.value = streak;
    _cornTotal++;
    _refreshMissions();
    final points = (2 + (streak - 1)).clamp(2, 5);
    addScore(
      points,
      worldPos: worldPos,
      color: PixelPalette.goldLight,
      isCoin: true,
      labelOverride: streak > 1 ? '+$points x$streak!' : null,
    );
  }

  void resetCornStreak() {
    if (cornStreakNotifier.value != 0) {
      cornStreakNotifier.value = 0;
    }
  }

  void activateShield({Vector2? worldPos}) {
    hasShieldNotifier.value = true;
    soundService.playCoin();
    if (worldPos != null) {
      world.add(
        FloatingTextComponent(
          text: 'SHIELD!',
          position: worldPos,
          color: PixelPalette.iceHighlight,
        ),
      );
    }
  }

  void addScore(
    int amount, {
    Vector2? worldPos,
    Color color = PixelPalette.white,
    bool isCoin = false,
    String? labelOverride,
  }) {
    if (state != GameState.playing) return;
    final prev = scoreNotifier.value;
    final next = prev + amount;
    scoreNotifier.value = next;

    if (isCoin) {
      soundService.playCoin();
    } else {
      soundService.playScore();
    }

    if (worldPos != null) {
      final isMilestone = (next ~/ 10) > (prev ~/ 10);
      world.add(
        FloatingTextComponent(
          text: labelOverride ?? (isMilestone ? '+$amount NICE!' : '+$amount'),
          position: worldPos,
          color: isMilestone ? PixelPalette.goldLight : color,
        ),
      );
    }
  }

  void onGooseHit({bool fromGround = false}) {
    if (state != GameState.playing) return;
    if (_invulnTimer > 0) return;
      if (godModeNotifier.value) {
  if (fromGround) {
    goose.velocityY = GameConstants.flapVelocity * 0.9;
  }
  return;
      }
    if (hasShieldNotifier.value) {
      hasShieldNotifier.value = false;
      _invulnTimer = 1.0;
      _hitStopTimer = GameConstants.hitStopDuration;
      _trauma = 0.5;
      _flashAlpha = 0.45;
      soundService.playHit();
      if (fromGround) {
        goose.velocityY = GameConstants.flapVelocity * 0.9;
      }
      world.add(
        FloatingTextComponent(
          text: 'SAVED!',
          position: Vector2(goose.x, goose.y - 16),
          color: PixelPalette.iceHighlight,
        ),
      );
      return;
    }
    stateNotifier.value = GameState.dying;
    _hitStopTimer = GameConstants.hitStopDuration;
    _trauma = 0.85;
    _flashAlpha = 0.85;
    soundService.playHit();
    goose.die();
  }

  void onGooseLanded() {
    if (state == GameState.gameOver) return;
    stateNotifier.value = GameState.gameOver;
    _gameOverTimer = 0;

    if (scoreNotifier.value > bestScoreNotifier.value) {
      bestScoreNotifier.value = scoreNotifier.value;
      isNewBestNotifier.value = true;
      scoreRepository.saveBestScore(bestScoreNotifier.value);
    }
    scoreRepository.savePipesTotal(_pipesTotal);
    scoreRepository.saveCornTotal(_cornTotal);
    _refreshMissions();

    overlays.remove(hudOverlayId);
    overlays.add(gameOverOverlayId);
    soundService.playSwoosh();
  }

  void togglePause() {
    if (state == GameState.playing) {
      stateNotifier.value = GameState.paused;
      overlays.add(pauseOverlayId);
      soundService.playSwoosh();
    } else if (state == GameState.paused) {
      stateNotifier.value = GameState.playing;
      overlays.remove(pauseOverlayId);
      soundService.playSwoosh();
    }
  }

  void toggleMute() {
    final next = !mutedNotifier.value;
    mutedNotifier.value = next;
    soundService.setMuted(next);
    scoreRepository.saveMuted(next);
  }

  void toggleWinterTheme() {
    final next = !winterThemeNotifier.value;
    winterThemeNotifier.value = next;
    scoreRepository.saveWinterTheme(next);
  }

  void _resetRunState() {
    pipeSpawner.reset();
    goose.reset();
    scoreNotifier.value = 0;
    isNewBestNotifier.value = false;
    cornStreakNotifier.value = 0;
    hasShieldNotifier.value = false;
    _invulnTimer = 0;
    _hitStopTimer = 0;
    _trauma = 0;
    camera.viewfinder.position = Vector2.zero();
  }

  void resetToReady() {
    _resetRunState();
    stateNotifier.value = GameState.ready;
    overlays.remove(gameOverOverlayId);
    overlays.remove(pauseOverlayId);
    overlays.remove(hudOverlayId);
    overlays.add(titleOverlayId);
    soundService.playSwoosh();
  }

  void playAgain() {
    _resetRunState();
    stateNotifier.value = GameState.playing;
    overlays.remove(gameOverOverlayId);
    overlays.remove(pauseOverlayId);
    overlays.remove(titleOverlayId);
    overlays.add(hudOverlayId);
    goose.flap();
    soundService.playFlap();
  }

  @override
  void update(double dt) {
    if (_trauma > 0) {
      _trauma = (_trauma - 1.8 * dt).clamp(0.0, 1.0);
      _shakeTime += dt * 35.0;
      final shake = _trauma * _trauma;
      camera.viewfinder.position = Vector2(
        (sin(_shakeTime * 1.7) * 7.0 * shake).roundToDouble(),
        (sin(_shakeTime * 2.3) * 5.0 * shake).roundToDouble(),
      );
      if (_trauma == 0) {
        camera.viewfinder.position = Vector2.zero();
      }
    }

    if (_flashAlpha > 0) {
      _flashAlpha = (_flashAlpha - dt * 4.5).clamp(0.0, 1.0);
      _hitFlash.paint.color = Colors.white.withValues(alpha: _flashAlpha);
    }

    if (_hitStopTimer > 0) {
      _hitStopTimer = (_hitStopTimer - dt).clamp(0.0, 1.0);
      return;
    }

    if (_invulnTimer > 0 && state == GameState.playing) {
      _invulnTimer = (_invulnTimer - dt).clamp(0.0, 1.0);
    }

    super.update(dt);

    if (state == GameState.gameOver) {
      _gameOverTimer += dt;
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (overlays.isActive(unlockablesOverlayId)) return;
    if (state == GameState.ready || state == GameState.playing) {
      flap();
    }
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    if (overlays.isActive(unlockablesOverlayId)) {
      if (key == LogicalKeyboardKey.escape) {
        closeUnlockables();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.keyW) {
      if (state == GameState.ready || state == GameState.playing) {
        flap();
        return KeyEventResult.handled;
      }
      if (state == GameState.gameOver &&
          _gameOverTimer >= GameConstants.gameOverCooldown) {
        resetToReady();
        return KeyEventResult.handled;
      }
    }

    if (key == LogicalKeyboardKey.keyR || key == LogicalKeyboardKey.enter) {
      if (state == GameState.gameOver &&
          _gameOverTimer >= GameConstants.gameOverCooldown) {
        resetToReady();
        return KeyEventResult.handled;
      }
    }

    if (key == LogicalKeyboardKey.keyP || key == LogicalKeyboardKey.escape) {
      if (state == GameState.playing || state == GameState.paused) {
        togglePause();
        return KeyEventResult.handled;
      }
    }

    if (key == LogicalKeyboardKey.keyM) {
      toggleMute();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  void onRemove() {
    soundService.dispose();
    stateNotifier.dispose();
    scoreNotifier.dispose();
    bestScoreNotifier.dispose();
    isNewBestNotifier.dispose();
    mutedNotifier.dispose();
    skinNotifier.dispose();
    super.onRemove();
  }
}
