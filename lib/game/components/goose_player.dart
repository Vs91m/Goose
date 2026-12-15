import 'dart:math';
import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:goose/art/goose_sprites.dart';
import 'package:goose/art/pixel_palette.dart';
import 'package:goose/art/pixel_sprite_builder.dart';
import 'package:goose/game/components/feather_particle.dart';
import 'package:goose/game/components/hazard_wasp.dart';
import 'package:goose/game/components/pipe_pair.dart';
import 'package:goose/game/components/scrolling_ground.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';

class GoosePlayer extends PositionComponent
    with HasGameReference<GooseGame>, CollisionCallbacks {
  final GooseSpriteSheet sprites;
  final Random _rng = Random();

  late final PositionComponent _visualPivot;
  late final SpriteAnimationComponent _flyingSprite;
  late final SpriteComponent _stunnedSprite;

  double velocityY = 0;
  double _bobTime = 0;
  bool _landed = false;
  final Paint _shieldPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..color = PixelPalette.iceHighlight;
  Vector2 get visualScale => _visualPivot.scale;

  GoosePlayer({required this.sprites})
      : super(
          position: Vector2(GameConstants.gooseStartX, GameConstants.gooseStartY),
          size: Vector2(GameConstants.gooseWidth, GameConstants.gooseHeight),
          anchor: Anchor.center,
          priority: 6,
        );

  @override
  Future<void> onLoad() async {
    _visualPivot = PositionComponent(
      position: size / 2,
      size: size,
      anchor: Anchor.center,
    );
    add(_visualPivot);

    final skin = game.skin;
    _flyingSprite = SpriteAnimationComponent(
      animation: SpriteAnimation.spriteList(
        _flyingFramesFor(skin),
        stepTime: 0.1,
      ),
      size: size,
      paint: PixelSpriteBuilder.pixelPaint(),
    );
    _visualPivot.add(_flyingSprite);

    _stunnedSprite = SpriteComponent(
      sprite: _stunnedSpriteFor(skin),
      size: size,
      paint: PixelSpriteBuilder.pixelPaint(),
    );

    game.winterThemeNotifier.addListener(_onWinterThemeChanged);

    add(
      RectangleHitbox(
        position: Vector2(
          GameConstants.gooseHitboxInsetX,
          GameConstants.gooseHitboxInsetY,
        ),
        size: Vector2(
          GameConstants.gooseWidth - GameConstants.gooseHitboxInsetX * 2,
          GameConstants.gooseHeight - GameConstants.gooseHitboxInsetY * 2,
        ),
      ),
    );
  }

  @override
  void onRemove() {
    game.winterThemeNotifier.removeListener(_onWinterThemeChanged);
    super.onRemove();
  }

  List<Sprite> _flyingFramesFor(GooseSkin skin) {
    if (skin == GooseSkin.classic && game.winterThemeNotifier.value) {
      return sprites.winterClassicFlying;
    }
    return sprites.gooseSkinsFlying[skin]!;
  }

  Sprite _stunnedSpriteFor(GooseSkin skin) {
    if (skin == GooseSkin.classic && game.winterThemeNotifier.value) {
      return sprites.winterClassicStunned;
    }
    return sprites.gooseSkinsStunned[skin]!;
  }

  void _onWinterThemeChanged() => applySkin(game.skin);

  void applySkin(GooseSkin skin) {
    if (!isLoaded) return;
    _flyingSprite.animation = SpriteAnimation.spriteList(
      _flyingFramesFor(skin),
      stepTime: 0.1,
    );
    _stunnedSprite.sprite = _stunnedSpriteFor(skin);
  }

  void reset() {
    position.setValues(GameConstants.gooseStartX, GameConstants.gooseStartY);
    velocityY = 0;
    angle = 0;
    _bobTime = 0;
    _landed = false;
    _visualPivot.scale.setValues(1.0, 1.0);
    if (_stunnedSprite.parent != null) {
      _stunnedSprite.removeFromParent();
    }
    if (_flyingSprite.parent == null) {
      _visualPivot.add(_flyingSprite);
    }
    _flyingSprite.playing = true;
  }

  void flap() {
    velocityY = GameConstants.flapVelocity;
    angle = GameConstants.minPitch;
    _flyingSprite.playing = true;
    _visualPivot.scale.setValues(0.84, 1.24);

    final isWinter =
        game.skin == GooseSkin.classic && game.winterThemeNotifier.value;
    for (var i = 0; i < 3; i++) {
      game.world.add(
        FeatherParticle(
          position: Vector2(x - 6, y + 2),
          rng: _rng,
          color: isWinter
              ? (_rng.nextBool() ? PixelPalette.snowTop : PixelPalette.iceLight)
              : null,
          gravityY: isWinter ? 18.0 : 45.0,
          customLifetime: isWinter ? (0.45 + _rng.nextDouble() * 0.25) : null,
        ),
      );
    }
  }

  void die() {
    if (velocityY < 0) {
      velocityY = 0;
    }
    if (_flyingSprite.parent != null) {
      _flyingSprite.removeFromParent();
    }
    if (_stunnedSprite.parent == null) {
      _visualPivot.add(_stunnedSprite);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    _visualPivot.scale.x += (1.0 - _visualPivot.scale.x) * (12.0 * dt).clamp(0.0, 1.0);
    _visualPivot.scale.y += (1.0 - _visualPivot.scale.y) * (12.0 * dt).clamp(0.0, 1.0);
    if ((_visualPivot.scale.x - 1.0).abs() < 0.005) {
      _visualPivot.scale.x = 1.0;
    }
    if ((_visualPivot.scale.y - 1.0).abs() < 0.005) {
      _visualPivot.scale.y = 1.0;
    }

    final state = game.state;

    if (state == GameState.ready) {
      _bobTime += dt * 4.5;
      y = GameConstants.gooseStartY + sin(_bobTime) * 4.0;
      angle = 0;
      return;
    }

    if (state == GameState.paused || state == GameState.gameOver) {
      return;
    }

    velocityY = (velocityY + GameConstants.gravity * dt)
        .clamp(-999.0, GameConstants.maxFallSpeed);
    y += velocityY * dt;

    if (y < GameConstants.gooseHeight / 2) {
      y = GameConstants.gooseHeight / 2;
      if (velocityY < 0) {
        velocityY = 0;
      }
    }

    if (state == GameState.playing) {
      if (velocityY < 40) {
        angle = GameConstants.minPitch;
        _flyingSprite.playing = true;
      } else {
        final t = ((velocityY - 40) / (GameConstants.maxFallSpeed - 40))
            .clamp(0.0, 1.0);
        angle = GameConstants.minPitch +
            t * (GameConstants.maxPitch - GameConstants.minPitch);
        _flyingSprite.playing = velocityY < 150;
      }
    } else if (state == GameState.dying) {
      angle = (angle + 6.0 * dt).clamp(GameConstants.minPitch, GameConstants.maxPitch);
    }

    final groundLimit = GameConstants.playableHeight -
        (GameConstants.gooseHeight / 2 - GameConstants.gooseHitboxInsetY);
    if (y >= groundLimit) {
      y = groundLimit;
      if (state == GameState.playing) {
        game.onGooseHit(fromGround: true);
      }
      if (game.state == GameState.dying) {
        _completeLanding();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (game.hasShieldNotifier.value) {
      canvas.drawRect(
        Rect.fromLTWH(-2, -2, size.x + 4, size.y + 4),
        _shieldPaint,
      );
    }
  }

  void _completeLanding() {
    if (_landed) return;
    _landed = true;
    velocityY = 0;
    _visualPivot.scale.setValues(1.32, 0.70);

    for (var i = 0; i < 10; i++) {
      final vx = (_rng.nextDouble() * 2 - 1) * 55;
      final vy = -25 - _rng.nextDouble() * 45;
      game.world.add(
        FeatherParticle(
          position: Vector2(x, GameConstants.playableHeight - 2),
          rng: _rng,
          color: i.isEven ? PixelPalette.dirtLight : PixelPalette.grassTop,
          customVelocity: Vector2(vx, vy),
          gravityY: 160,
          customLifetime: 0.4,
        ),
      );
    }

    game.onGooseLanded();
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if ((other is PipePair || other is HazardWasp) &&
        game.state == GameState.playing) {
      game.onGooseHit();
    } else if (other is ScrollingGround) {
      if (game.state == GameState.playing) {
        game.onGooseHit(fromGround: true);
      }
      if (game.state == GameState.dying) {
        _completeLanding();
      }
    }
  }
}
