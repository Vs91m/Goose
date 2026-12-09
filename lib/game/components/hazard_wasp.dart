import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:goose/art/goose_sprites.dart';
import 'package:goose/art/pixel_sprite_builder.dart';
import 'package:goose/game/constants.dart';
import 'package:goose/game/goose_game.dart';

class HazardWasp extends PositionComponent with HasGameReference<GooseGame> {
  final GooseSpriteSheet sprites;
  final double baseY;
  double _warningTimer = 0.7;
  double _bobTime = 0;
  bool _active = false;
  late final SpriteComponent _warning;
  late final SpriteAnimationComponent _wasp;
  late final RectangleHitbox _hitbox;

  HazardWasp({
    required this.sprites,
    required double targetY,
  })  : baseY = targetY,
        super(
          position: Vector2(GameConstants.defaultWorldWidth - 14, targetY),
          size: Vector2(16, 12),
          anchor: Anchor.center,
          priority: 4,
        );

  @override
  Future<void> onLoad() async {
    x = game.worldWidth - 14;
    _warning = SpriteComponent(
      sprite: sprites.warningIcon,
      size: Vector2(10, 10),
      position: Vector2(3, 1),
      paint: PixelSpriteBuilder.pixelPaint(),
    );
    add(_warning);

    _wasp = SpriteAnimationComponent(
      animation: SpriteAnimation.spriteList(
        sprites.hazardWaspFrames,
        stepTime: 0.08,
      ),
      size: size,
      paint: PixelSpriteBuilder.pixelPaint(),
    );

    _hitbox = RectangleHitbox(
      position: Vector2(2, 2),
      size: Vector2(12, 8),
      collisionType: CollisionType.passive,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.state != GameState.playing) return;

    if (!_active) {
      _warningTimer -= dt;
      x = game.worldWidth - 14;
      _warning.position.y = 1 + sin(_warningTimer * 24) * 1.5;
      if (_warningTimer <= 0) {
        _active = true;
        _warning.removeFromParent();
        x = game.worldWidth + 16;
        add(_wasp);
        add(_hitbox);
      }
      return;
    }

    _bobTime += dt * 6.0;
    x -= GameConstants.scrollSpeed * 1.35 * dt;
    y = baseY + sin(_bobTime) * 6.0;

    if (x + width < -16) {
      removeFromParent();
    }
  }
}
