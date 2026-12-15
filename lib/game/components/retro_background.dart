import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:goose/art/goose_sprites.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/art/pixel_sprite_builder.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';

class RetroBackground extends PositionComponent with HasGameReference<GooseGame> {
  final GooseSpriteSheet sprites;
  late final Paint _paint;
  late final SpriteComponent _sun;
  late final SpriteComponent _moon;
  final List<_CloudInstance> _clouds = [];
  final List<_StarPoint> _stars = [];
  final List<_SnowFlake> _snowflakes = [];
  double _hillOffsetFar = 0;
  double _hillOffsetNear = 0;
  double _starTime = 0;

  RetroBackground({required this.sprites})
      : super(
          size: Vector2(
            GameConstants.defaultWorldWidth,
            GameConstants.playableHeight,
          ),
          priority: 0,
        );

  @override
  Future<void> onLoad() async {
    _paint = PixelSpriteBuilder.pixelPaint();

    _sun = SpriteComponent(
      sprite: sprites.sun,
      position: Vector2(game.worldWidth - 52, 20),
      paint: PixelSpriteBuilder.pixelPaint(),
    );
    add(_sun);

    _moon = SpriteComponent(
      sprite: sprites.moon,
      position: Vector2(game.worldWidth - 50, 22),
      paint: PixelSpriteBuilder.pixelPaint(),
    );

    final rng = Random(77);
    for (var i = 0; i < 28; i++) {
      _stars.add(
        _StarPoint(
          xRatio: rng.nextDouble(),
          y: 8 + rng.nextDouble() * (GameConstants.playableHeight * 0.55),
          phase: rng.nextDouble() * 6.28,
        ),
      );
    }

    for (var i = 0; i < 32; i++) {
      _snowflakes.add(
        _SnowFlake(
          xRatio: rng.nextDouble(),
          y: rng.nextDouble() * GameConstants.playableHeight,
          speedY: 16.0 + rng.nextDouble() * 20.0,
          driftX: -0.02 - rng.nextDouble() * 0.03,
          size: i % 3 == 0 ? 2.0 : 1.0,
          alpha: 0.65 + rng.nextDouble() * 0.35,
        ),
      );
    }

    _clouds.addAll([
      _CloudInstance(
        component: SpriteComponent(
          sprite: sprites.cloudLarge,
          position: Vector2(28, 28),
          paint: PixelSpriteBuilder.pixelPaint(),
        ),
        speed: 9.0,
      ),
      _CloudInstance(
        component: SpriteComponent(
          sprite: sprites.cloudSmall,
          position: Vector2(150, 52),
          paint: PixelSpriteBuilder.pixelPaint(),
        ),
        speed: 13.0,
      ),
      _CloudInstance(
        component: SpriteComponent(
          sprite: sprites.cloudLarge,
          position: Vector2(270, 22),
          paint: PixelSpriteBuilder.pixelPaint(),
        ),
        speed: 8.0,
      ),
      _CloudInstance(
        component: SpriteComponent(
          sprite: sprites.cloudSmall,
          position: Vector2(380, 44),
          paint: PixelSpriteBuilder.pixelPaint(),
        ),
        speed: 11.0,
      ),
    ]);

    for (final c in _clouds) {
      add(c.component);
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (!isLoaded) return;
    this.size.setValues(game.worldWidth, GameConstants.playableHeight);
    _sun.x = game.worldWidth - 52;
    _moon.x = game.worldWidth - 50;
  }

  SkyTheme get _currentTheme {
    if (game.winterThemeNotifier.value) {
      return PixelPalette.winterSkyTheme;
    }
    final index = (game.score ~/ 10) % PixelPalette.skyThemes.length;
    return PixelPalette.skyThemes[index];
  }

  @override
  void update(double dt) {
    super.update(dt);
    _starTime += dt * 3.0;

    final theme = _currentTheme;
    if (theme.showMoon) {
      if (_sun.parent != null) _sun.removeFromParent();
      if (_moon.parent == null) add(_moon);
    } else {
      if (_moon.parent != null) _moon.removeFromParent();
      if (_sun.parent == null) add(_sun);
    }

    final state = game.state;
    if (state == GameState.paused ||
        state == GameState.dying ||
        state == GameState.gameOver) {
      return;
    }

    final speedFactor = state == GameState.playing ? 1.0 : 0.4;
    _hillOffsetFar = (_hillOffsetFar + 10.0 * speedFactor * dt) % 72.0;
    _hillOffsetNear = (_hillOffsetNear + 20.0 * speedFactor * dt) % 48.0;

    for (final c in _clouds) {
      c.component.x -= c.speed * speedFactor * dt;
      if (c.component.x + c.component.width < 0) {
        c.component.x = game.worldWidth + 8;
      }
    }

    if (game.winterThemeNotifier.value) {
      for (final flake in _snowflakes) {
        flake.y += flake.speedY * dt;
        flake.xRatio = (flake.xRatio + flake.driftX * dt) % 1.0;
        if (flake.xRatio < 0) flake.xRatio += 1.0;
        if (flake.y >= GameConstants.playableHeight) {
          flake.y -= GameConstants.playableHeight;
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final h = GameConstants.playableHeight;
    final w = game.worldWidth;
    final theme = _currentTheme;

    const bandStops = [
      (0.0, 0.28),
      (0.28, 0.52),
      (0.52, 0.74),
      (0.74, 0.90),
      (0.90, 1.0),
    ];

    for (var i = 0; i < bandStops.length; i++) {
      _paint.color = theme.bands[i];
      final top = (bandStops[i].$1 * h).floorToDouble();
      final bottom = (bandStops[i].$2 * h).ceilToDouble();
      canvas.drawRect(Rect.fromLTRB(0, top, w, bottom), _paint);
    }

    if (theme.showStars) {
      for (final star in _stars) {
        final twinkle = 0.5 + 0.5 * sin(_starTime + star.phase);
        _paint.color = PixelPalette.white.withValues(alpha: 0.35 + twinkle * 0.65);
        final sx = (star.xRatio * w).roundToDouble();
        final sy = star.y.roundToDouble();
        canvas.drawRect(Rect.fromLTWH(sx, sy, 2, 2), _paint);
      }
    }

    _drawHills(
      canvas,
      offset: _hillOffsetFar,
      period: 72.0,
      baseY: h - 18,
      peakHeight: 22,
      color: theme.hillFar,
    );

    _drawHills(
      canvas,
      offset: _hillOffsetNear,
      period: 48.0,
      baseY: h - 8,
      peakHeight: 16,
      color: theme.hillNear,
    );

    if (game.winterThemeNotifier.value) {
      for (final flake in _snowflakes) {
        _paint.color = PixelPalette.snowTop.withValues(alpha: flake.alpha);
        final sx = (flake.xRatio * w).roundToDouble();
        final sy = flake.y.roundToDouble();
        canvas.drawRect(Rect.fromLTWH(sx, sy, flake.size, flake.size), _paint);
      }
    }
  }

  void _drawHills(
    Canvas canvas, {
    required double offset,
    required double period,
    required double baseY,
    required double peakHeight,
    required Color color,
  }) {
    _paint.color = color;
    final w = game.worldWidth;
    final h = GameConstants.playableHeight;

    for (var startX = -offset; startX < w + period; startX += period) {
      final centerX = startX + period / 2;
      const step = 4.0;
      for (var dx = 0.0; dx < period; dx += step) {
        final x = startX + dx;
        if (x + step < 0 || x > w) continue;
        final norm =
            ((x + step / 2 - centerX).abs() / (period / 2)).clamp(0.0, 1.0);
        final hillH = ((1.0 - norm * norm) * peakHeight / 2).round() * 2.0;
        final topY = baseY - hillH;
        canvas.drawRect(Rect.fromLTRB(x, topY, x + step, h), _paint);
      }
    }
  }
}

class _CloudInstance {
  final SpriteComponent component;
  final double speed;

  _CloudInstance({required this.component, required this.speed});
}

class _StarPoint {
  final double xRatio;
  final double y;
  final double phase;

  _StarPoint({required this.xRatio, required this.y, required this.phase});
}

class _SnowFlake {
  double xRatio;
  double y;
  final double speedY;
  final double driftX;
  final double size;
  final double alpha;

  _SnowFlake({
    required this.xRatio,
    required this.y,
    required this.speedY,
    required this.driftX,
    required this.size,
    required this.alpha,
  });
}
